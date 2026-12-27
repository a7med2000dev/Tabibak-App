import { FieldValue, Timestamp } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";

import { REGION, adminClinicId, audit, db, notify, requireUser } from "./common";

// Books a slot inside a Firestore transaction: re-check the slot, create the
// appointment, mark the slot as taken. Two patients can never get the same slot.
export const bookAppointment = onCall({ region: REGION }, async (req) => {
  const user = await requireUser(req, ["patient"]);
  const slotId = req.data?.slotId;
  const reason = typeof req.data?.reason === "string" ? req.data.reason.trim().slice(0, 500) : "";
  const consultationId = typeof req.data?.consultationId === "string" ? req.data.consultationId : null;
  if (typeof slotId !== "string" || !slotId) throw new HttpsError("invalid-argument", "slot-required");

  const result = await db.runTransaction(async (tx) => {
    const slotRef = db.doc(`timeSlots/${slotId}`);
    const slotSnap = await tx.get(slotRef);
    if (!slotSnap.exists) throw new HttpsError("not-found", "slot-not-found");
    const slot = slotSnap.data()!;

    if (!slot.available || !slot.active) throw new HttpsError("failed-precondition", "slot-taken");
    if ((slot.start as Timestamp).toMillis() < Date.now()) throw new HttpsError("failed-precondition", "slot-past");

    const doctorSnap = await tx.get(db.doc(`doctorProfiles/${slot.doctorId}`));
    const clinicSnap = await tx.get(db.doc(`clinics/${slot.clinicId}`));
    if (doctorSnap.data()?.status !== "active") throw new HttpsError("failed-precondition", "doctor-not-active");

    const apptRef = db.collection("appointments").doc();
    tx.set(apptRef, {
      patientId: user.uid,
      patientName: user.name,
      doctorId: slot.doctorId,
      doctorName: doctorSnap.data()?.name ?? "",
      clinicId: slot.clinicId,
      clinicName: clinicSnap.data()?.name ?? "",
      slotId,
      start: slot.start,
      end: slot.end,
      reason,
      consultationId,
      status: "pending",
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    });
    tx.update(slotRef, { available: false, appointmentId: apptRef.id, updatedAt: FieldValue.serverTimestamp() });

    return { appointmentId: apptRef.id, doctorId: slot.doctorId as string };
  });

  await notify(result.doctorId, "appointment_new", "حجز جديد", "لديك طلب حجز جديد في جدولك.");
  return { appointmentId: result.appointmentId };
});

// The patient cancels own appointment (at least 2 hours before it starts).
export const cancelAppointment = onCall({ region: REGION }, async (req) => {
  const user = await requireUser(req, ["patient"]);
  const id = req.data?.appointmentId;
  if (typeof id !== "string" || !id) throw new HttpsError("invalid-argument", "appointment-required");

  const doctorId = await db.runTransaction(async (tx) => {
    const ref = db.doc(`appointments/${id}`);
    const snap = await tx.get(ref);
    const a = snap.data();
    if (!a || a.patientId !== user.uid) throw new HttpsError("not-found", "appointment-not-found");
    if (!["pending", "confirmed"].includes(a.status)) throw new HttpsError("failed-precondition", "cannot-cancel");
    if ((a.start as Timestamp).toMillis() - Date.now() < 2 * 60 * 60 * 1000) {
      throw new HttpsError("failed-precondition", "too-late-to-cancel");
    }
    tx.update(ref, { status: "cancelled", cancelledBy: "patient", updatedAt: FieldValue.serverTimestamp() });
    tx.update(db.doc(`timeSlots/${a.slotId}`), { available: true, appointmentId: null, updatedAt: FieldValue.serverTimestamp() });
    return a.doctorId as string;
  });

  await notify(doctorId, "appointment_cancelled", "إلغاء موعد", "ألغى مريض أحد مواعيدك.");
  return { ok: true };
});

const TRANSITIONS: Record<string, string[]> = {
  pending: ["confirmed", "cancelled"],
  confirmed: ["completed", "no_show", "cancelled"],
};

// The clinic admin confirms, cancels or closes a booking.
export const setAppointmentStatus = onCall({ region: REGION }, async (req) => {
  const admin = await requireUser(req, ["admin"]);
  const clinicId = await adminClinicId(admin.uid);
  const id = req.data?.appointmentId;
  const status = req.data?.status;
  if (typeof id !== "string" || typeof status !== "string") throw new HttpsError("invalid-argument", "bad-input");

  const patientId = await db.runTransaction(async (tx) => {
    const ref = db.doc(`appointments/${id}`);
    const a = (await tx.get(ref)).data();
    if (!a || a.clinicId !== clinicId) throw new HttpsError("not-found", "appointment-not-found");
    if (!(TRANSITIONS[a.status] ?? []).includes(status)) throw new HttpsError("failed-precondition", "bad-transition");
    tx.update(ref, { status, updatedAt: FieldValue.serverTimestamp() });
    if (status === "cancelled") {
      tx.update(db.doc(`timeSlots/${a.slotId}`), { available: true, appointmentId: null, updatedAt: FieldValue.serverTimestamp() });
    }
    return a.patientId as string;
  });

  await audit(admin.uid, `appointment_${status}`, id);
  if (status === "confirmed") await notify(patientId, "appointment_confirmed", "تم تأكيد موعدك", "أصبح موعدك القادم مؤكدًا.");
  if (status === "cancelled") await notify(patientId, "appointment_cancelled", "أُلغي موعد", "أُلغي أحد مواعيدك من قبل العيادة.");
  return { ok: true };
});
