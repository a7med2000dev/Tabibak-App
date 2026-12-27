import { FieldValue } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";

import { answer, ClinicInfo, DoctorInfo } from "./assistant_rules";
import { REGION, dayKey, db, requireUser } from "./common";

const DAILY_LIMIT = 100;

// "مساعد طبيبك": free rule-based assistant. No external AI service is called,
// so no patient text leaves the project. Chats are not stored.
export const aiAssistant = onCall({ region: REGION }, async (req) => {
  const user = await requireUser(req, ["patient"]);

  const raw = Array.isArray(req.data?.messages) ? req.data.messages : [];
  const last = raw[raw.length - 1];
  if (!last || last.role !== "user" || typeof last.text !== "string" || !last.text.trim()) {
    throw new HttpsError("invalid-argument", "message-required");
  }
  const text = String(last.text).slice(0, 2000);

  // Limit per patient per day (protects the free quota).
  const usageRef = db.doc(`aiUsage/${user.uid}_${dayKey(new Date())}`);
  const allowed = await db.runTransaction(async (tx) => {
    const count = ((await tx.get(usageRef)).data()?.count ?? 0) as number;
    if (count >= DAILY_LIMIT) return false;
    tx.set(usageRef, { count: count + 1, updatedAt: FieldValue.serverTimestamp() }, { merge: true });
    return true;
  });
  if (!allowed) throw new HttpsError("resource-exhausted", "daily-limit");

  const [clinicsSnap, doctorsSnap, todaySnap] = await Promise.all([
    db.collection("clinics").get(),
    db.collection("doctorProfiles").where("status", "==", "active").get(),
    db
      .collection("timeSlots")
      .where("date", "==", dayKey(new Date()))
      .where("available", "==", true)
      .where("active", "==", true)
      .get(),
  ]);

  const clinics: ClinicInfo[] = clinicsSnap.docs.map((d) => ({
    id: d.id,
    name: d.data().name ?? "",
    area: d.data().area ?? "",
    isFieldPoint: d.data().clinicType === "field_medical_point",
    workingHours: d.data().workingHours ?? "",
  }));
  const doctors: DoctorInfo[] = doctorsSnap.docs.map((d) => ({
    id: d.id,
    name: d.data().name ?? "",
    specialty: d.data().specialty ?? "",
    clinicId: d.data().clinicId ?? "",
    clinicName: d.data().clinicName ?? "",
  }));
  const now = Date.now();
  const freeSlots = todaySnap.docs.map((d) => d.data()).filter((s) => s.start.toMillis() > now);
  const freeToday = new Set(freeSlots.map((s) => s.doctorId as string));
  const clinicsToday = new Set(freeSlots.map((s) => s.clinicId as string));

  return answer(text, clinics, doctors, freeToday, clinicsToday);
});
