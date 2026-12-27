import { getAuth } from "firebase-admin/auth";
import { FieldValue, Timestamp } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";

import { REGION, adminClinicId, audit, dayKey, db, notify, requireUser, str } from "./common";

// Adds a time slot for a doctor of the admin's clinic. Overlapping slots are refused.
export const createSlot = onCall({ region: REGION }, async (req) => {
  const admin = await requireUser(req, ["admin"]);
  const clinicId = await adminClinicId(admin.uid);
  const doctorId = str(req.data?.doctorId, "doctor", 128);
  const startMs = Number(req.data?.start);
  const minutes = Number(req.data?.minutes);
  if (!Number.isFinite(startMs) || startMs < Date.now()) throw new HttpsError("invalid-argument", "start-in-past");
  if (!Number.isInteger(minutes) || minutes < 10 || minutes > 120) throw new HttpsError("invalid-argument", "bad-length");

  const start = new Date(startMs);
  const end = new Date(startMs + minutes * 60 * 1000);
  const date = dayKey(start);

  const slotId = await db.runTransaction(async (tx) => {
    const doctor = (await tx.get(db.doc(`doctorProfiles/${doctorId}`))).data();
    if (!doctor || doctor.clinicId !== clinicId) throw new HttpsError("permission-denied", "doctor-not-in-clinic");

    const sameDay = await tx.get(db.collection("timeSlots").where("doctorId", "==", doctorId).where("date", "==", date));
    for (const s of sameDay.docs) {
      const d = s.data();
      if (!d.active) continue;
      const sStart = (d.start as Timestamp).toMillis();
      const sEnd = (d.end as Timestamp).toMillis();
      if (startMs < sEnd && end.getTime() > sStart) throw new HttpsError("already-exists", "slot-overlap");
    }

    const ref = db.collection("timeSlots").doc();
    tx.set(ref, {
      doctorId,
      clinicId,
      date,
      start: Timestamp.fromDate(start),
      end: Timestamp.fromDate(end),
      available: true,
      active: true,
      appointmentId: null,
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    });
    return ref.id;
  });

  await audit(admin.uid, "slot_created", slotId);
  return { slotId };
});

// Turns a free slot on or off.
export const setSlotActive = onCall({ region: REGION }, async (req) => {
  const admin = await requireUser(req, ["admin"]);
  const clinicId = await adminClinicId(admin.uid);
  const slotId = str(req.data?.slotId, "slot", 128);
  const active = req.data?.active === true;

  await db.runTransaction(async (tx) => {
    const ref = db.doc(`timeSlots/${slotId}`);
    const s = (await tx.get(ref)).data();
    if (!s || s.clinicId !== clinicId) throw new HttpsError("not-found", "slot-not-found");
    if (s.appointmentId) throw new HttpsError("failed-precondition", "slot-booked");
    tx.update(ref, { active, updatedAt: FieldValue.serverTimestamp() });
  });
  return { ok: true };
});

// Adds a doctor by email. The account starts as pending_verification.
// The doctor sets a password with "forgot password" on the login screen.
export const inviteDoctor = onCall({ region: REGION }, async (req) => {
  const admin = await requireUser(req, ["admin"]);
  const clinicId = await adminClinicId(admin.uid);
  const email = str(req.data?.email, "email", 200).toLowerCase();
  const name = str(req.data?.name, "name", 100);
  const specialty = str(req.data?.specialty, "specialty", 100);
  const license = typeof req.data?.license === "string" ? req.data.license.trim().slice(0, 50) : "";
  if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) throw new HttpsError("invalid-argument", "bad-email");

  const auth = getAuth();
  const exists = await auth.getUserByEmail(email).then(() => true).catch(() => false);
  if (exists) throw new HttpsError("already-exists", "email-in-use");

  const password = crypto.randomUUID() + "Aa1!";
  const user = await auth.createUser({ email, displayName: name, password });
  const clinic = (await db.doc(`clinics/${clinicId}`).get()).data();

  const batch = db.batch();
  batch.set(db.doc(`users/${user.uid}`), {
    role: "doctor",
    status: "pending_verification",
    displayName: name,
    email,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });
  batch.set(db.doc(`doctorProfiles/${user.uid}`), {
    name,
    specialty,
    license,
    clinicId,
    clinicName: clinic?.name ?? "",
    bio: "",
    experience: 0,
    status: "pending_verification",
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });
  await batch.commit();

  await audit(admin.uid, "doctor_invited", user.uid);
  return { uid: user.uid };
});

// Activates or suspends a doctor of the admin's clinic, or a patient.
export const setUserStatus = onCall({ region: REGION }, async (req) => {
  const admin = await requireUser(req, ["admin"]);
  const clinicId = await adminClinicId(admin.uid);
  const uid = str(req.data?.uid, "uid", 128);
  const status = req.data?.status;
  if (status !== "active" && status !== "suspended") throw new HttpsError("invalid-argument", "bad-status");
  if (uid === admin.uid) throw new HttpsError("failed-precondition", "cannot-change-self");

  const userRef = db.doc(`users/${uid}`);
  const user = (await userRef.get()).data();
  if (!user || user.role === "admin") throw new HttpsError("not-found", "user-not-found");

  const batch = db.batch();
  batch.update(userRef, { status, updatedAt: FieldValue.serverTimestamp() });

  if (user.role === "doctor") {
    const profileRef = db.doc(`doctorProfiles/${uid}`);
    const profile = (await profileRef.get()).data();
    if (profile?.clinicId !== clinicId) throw new HttpsError("permission-denied", "doctor-not-in-clinic");
    batch.update(profileRef, { status, verifiedAt: FieldValue.serverTimestamp(), updatedAt: FieldValue.serverTimestamp() });
  }
  await batch.commit();
  await getAuth().updateUser(uid, { disabled: status === "suspended" });

  await audit(admin.uid, `user_${status}`, uid);
  if (status === "active") await notify(uid, "account_active", "تم تفعيل حسابك", "أصبح حسابك مفعّلًا ويمكنك استخدام التطبيق.");
  return { ok: true };
});
