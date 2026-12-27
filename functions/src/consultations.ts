import { FieldValue } from "firebase-admin/firestore";
import { onDocumentCreated } from "firebase-functions/v2/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";

import { REGION, db, notify, requireUser } from "./common";

// Allowed status changes for each doctor action.
const ACTIONS: Record<string, { from: string[]; to: string; kind?: string; needsText: boolean }> = {
  start_review: { from: ["submitted"], to: "under_review", needsText: false },
  reply: { from: ["submitted", "under_review", "waiting_for_patient", "answered"], to: "answered", kind: "message", needsText: true },
  request_info: { from: ["submitted", "under_review", "answered"], to: "waiting_for_patient", kind: "info_request", needsText: true },
  recommend_visit: { from: ["submitted", "under_review", "waiting_for_patient", "answered"], to: "appointment_recommended", kind: "recommendation", needsText: true },
  close: { from: ["submitted", "under_review", "waiting_for_patient", "answered", "appointment_recommended"], to: "closed", needsText: false },
};

const PATIENT_MESSAGES: Record<string, [string, string]> = {
  answered: ["رد جديد على استشارتك", "لديك رد جديد من طبيبك. افتح التطبيق لقراءته."],
  waiting_for_patient: ["مطلوب معلومات إضافية", "طلب طبيبك معلومات إضافية لاستكمال المراجعة."],
  appointment_recommended: ["توصية بزيارة العيادة", "يوصي طبيبك بزيارة العيادة. يمكنك الحجز من التطبيق."],
  closed: ["أُغلقت الاستشارة", "أغلق الطبيب إحدى استشاراتك."],
};

export const consultationAction = onCall({ region: REGION }, async (req) => {
  const doctor = await requireUser(req, ["doctor"]);
  const id = req.data?.consultationId;
  const action = ACTIONS[req.data?.action];
  const text = typeof req.data?.text === "string" ? req.data.text.trim() : "";
  if (typeof id !== "string" || !action) throw new HttpsError("invalid-argument", "bad-input");
  if (action.needsText && (text.length === 0 || text.length > 4000)) throw new HttpsError("invalid-argument", "text-required");

  const patientId = await db.runTransaction(async (tx) => {
    const ref = db.doc(`consultations/${id}`);
    const c = (await tx.get(ref)).data();
    if (!c || c.doctorId !== doctor.uid) throw new HttpsError("not-found", "consultation-not-found");
    if (!action.from.includes(c.status)) throw new HttpsError("failed-precondition", "bad-transition");

    tx.update(ref, { status: action.to, updatedAt: FieldValue.serverTimestamp() });
    if (action.kind) {
      tx.set(ref.collection("messages").doc(), {
        senderId: doctor.uid,
        senderRole: "doctor",
        text,
        kind: action.kind,
        createdAt: FieldValue.serverTimestamp(),
      });
    }
    return c.patientId as string;
  });

  const msg = PATIENT_MESSAGES[action.to];
  if (msg) await notify(patientId, `consultation_${action.to}`, msg[0], msg[1]);
  return { ok: true };
});

// New consultation -> tell the doctor. Patient reply to an info request -> back to review.
export const onConsultationCreated = onDocumentCreated({ region: REGION, document: "consultations/{id}" }, async (event) => {
  const c = event.data?.data();
  if (!c) return;
  await notify(c.doctorId, "consultation_new", "استشارة جديدة", "وصلتك استشارة جديدة للمراجعة.");
  if (c.fromDraft === true) {
    await notify(c.patientId, "draft_sent", "أُرسلت المسودة", "أُرسلت استشارتك المحفوظة تلقائيًا بعد عودة الاتصال.");
  }
});

export const onMessageCreated = onDocumentCreated({ region: REGION, document: "consultations/{id}/messages/{msgId}" }, async (event) => {
  const m = event.data?.data();
  if (!m || m.senderRole !== "patient") return;
  const ref = db.doc(`consultations/${event.params.id}`);
  const c = (await ref.get()).data();
  if (!c) return;
  if (c.status === "waiting_for_patient") {
    await ref.update({ status: "under_review", updatedAt: FieldValue.serverTimestamp() });
  }
  await notify(c.doctorId, "consultation_message", "رسالة جديدة", "أرسل مريض رسالة جديدة في إحدى الاستشارات.");
});
