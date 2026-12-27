import { initializeApp, getApps } from "firebase-admin/app";
import { getFirestore, FieldValue } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { HttpsError, CallableRequest } from "firebase-functions/v2/https";

if (getApps().length === 0) initializeApp();

export const db = getFirestore();
export const REGION = "europe-west1";
export const TIME_ZONE = "Asia/Gaza";

export type Role = "patient" | "doctor" | "admin";

export interface CurrentUser {
  uid: string;
  role: Role;
  name: string;
}

// Checks that the caller is signed in, active, and has one of the roles.
export async function requireUser(req: CallableRequest, roles: Role[]): Promise<CurrentUser> {
  const uid = req.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "sign-in-required");
  const snap = await db.doc(`users/${uid}`).get();
  const data = snap.data();
  if (!data) throw new HttpsError("permission-denied", "no-profile");
  if (data.status !== "active") throw new HttpsError("permission-denied", "account-not-active");
  if (!roles.includes(data.role)) throw new HttpsError("permission-denied", "wrong-role");
  return { uid, role: data.role, name: data.displayName ?? "" };
}

// The clinic managed by an admin.
export async function adminClinicId(adminUid: string): Promise<string> {
  const q = await db.collection("clinics").where("adminUid", "==", adminUid).limit(1).get();
  if (q.empty) throw new HttpsError("failed-precondition", "no-clinic");
  return q.docs[0].id;
}

export function str(value: unknown, field: string, max = 2000): string {
  if (typeof value !== "string" || value.trim().length === 0) {
    throw new HttpsError("invalid-argument", `${field}-required`);
  }
  if (value.length > max) throw new HttpsError("invalid-argument", `${field}-too-long`);
  return value.trim();
}

// "2026-12-05" in Gaza time.
export function dayKey(date: Date): string {
  return new Intl.DateTimeFormat("en-CA", {
    timeZone: TIME_ZONE,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(date);
}

// Notifications never contain medical details (BR, NFR privacy).
export async function notify(userId: string, type: string, title: string, body: string): Promise<void> {
  await db.collection("notifications").add({
    userId,
    type,
    title,
    body,
    read: false,
    createdAt: FieldValue.serverTimestamp(),
  });

  if (process.env.FUNCTIONS_EMULATOR === "true") return;
  const user = await db.doc(`users/${userId}`).get();
  const token = user.data()?.fcmToken;
  if (!token) return;
  try {
    await getMessaging().send({ token, notification: { title, body } });
  } catch {
    // A stale token must not break the main action.
  }
}

export async function audit(actorId: string, action: string, targetId: string): Promise<void> {
  await db.collection("auditLogs").add({
    actorId,
    action,
    targetId,
    createdAt: FieldValue.serverTimestamp(),
  });
}
