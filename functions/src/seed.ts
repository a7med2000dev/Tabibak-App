// Fills the local emulators with demo data. Never run against production.
// Run: npm run seed  (while the emulators are running)
//
// Test accounts (local emulator only):
//   admin@tabibak.test     / Test1234!   clinic admin (Al-Shifa clinic)
//   doctor@tabibak.test    / Test1234!   active doctor (general medicine)
//   doctor2@tabibak.test   / Test1234!   active doctor (pediatrics)
//   pending@tabibak.test   / Test1234!   doctor waiting for verification
//   patient@tabibak.test   / Test1234!   patient
import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { FieldValue, GeoPoint, Timestamp, getFirestore } from "firebase-admin/firestore";

if (!process.env.FIRESTORE_EMULATOR_HOST || !process.env.FIREBASE_AUTH_EMULATOR_HOST) {
  console.error("Emulators only: set FIRESTORE_EMULATOR_HOST and FIREBASE_AUTH_EMULATOR_HOST.");
  process.exit(1);
}

initializeApp({ projectId: "demo-tabibak" });
const auth = getAuth();
const db = getFirestore();
const PASSWORD = "Test1234!";

async function account(email: string, name: string, role: string, status: string): Promise<string> {
  const existing = await auth.getUserByEmail(email).catch(() => null);
  const user = existing ?? (await auth.createUser({ email, password: PASSWORD, displayName: name }));
  await db.doc(`users/${user.uid}`).set({
    role,
    status,
    displayName: name,
    email,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });
  return user.uid;
}

function gazaDay(offsetDays: number): string {
  const d = new Date(Date.now() + offsetDays * 86400000);
  return new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Gaza", year: "numeric", month: "2-digit", day: "2-digit" }).format(d);
}

// Gaza is UTC+2 in winter.
function at(day: string, hour: number, minute: number): Date {
  return new Date(`${day}T${String(hour).padStart(2, "0")}:${String(minute).padStart(2, "0")}:00+02:00`);
}

async function main() {
  const adminUid = await account("admin@tabibak.test", "إدارة عيادة الشفاء", "admin", "active");
  const doc1 = await account("doctor@tabibak.test", "د. محمد عودة", "doctor", "active");
  const doc2 = await account("doctor2@tabibak.test", "د. ريم الشوا", "doctor", "active");
  const pending = await account("pending@tabibak.test", "د. هبة النجار", "doctor", "pending_verification");
  const patient = await account("patient@tabibak.test", "سارة أحمد", "patient", "active");

  const clinics = [
    {
      id: "shifa",
      name: "عيادة الشفاء التخصصية",
      clinicType: "clinic",
      area: "الرمال – غزة",
      address: "شارع عمر المختار، قرب دوار الساحة",
      location: new GeoPoint(31.5204, 34.451),
      workingHours: "السبت – الخميس، 8:00 ص – 2:00 م",
      phone: "08-2861234",
      adminUid,
    },
    {
      id: "mawasi",
      name: "نقطة طبية – مواصي خان يونس",
      clinicType: "field_medical_point",
      area: "المواصي – خان يونس",
      address: "قرب مدرسة المواصي",
      location: new GeoPoint(31.3547, 34.2734),
      workingHours: "يوميًا، 9:00 ص – 1:00 م",
      phone: "059-0000000",
      adminUid: "none",
    },
    {
      id: "amal",
      name: "مركز الأمل الطبي",
      clinicType: "clinic",
      area: "دير البلح – الوسطى",
      address: "الشارع العام، دير البلح",
      location: new GeoPoint(31.4171, 34.3511),
      workingHours: "الأحد – الخميس، 10:00 ص – 4:00 م",
      phone: "08-2530000",
      adminUid: "none",
    },
  ];
  for (const c of clinics) {
    const { id, ...data } = c;
    await db.doc(`clinics/${id}`).set({ ...data, infoUpdatedAt: FieldValue.serverTimestamp() });
  }

  const doctors = [
    { uid: doc1, name: "د. محمد عودة", specialty: "طب عام", clinicId: "shifa", clinicName: clinics[0].name, experience: 12, status: "active",
      bio: "خبرة 12 عامًا في الطب العام ومتابعة الأمراض المزمنة.", license: "PS-GZ-10482" },
    { uid: doc2, name: "د. ريم الشوا", specialty: "طب أطفال", clinicId: "mawasi", clinicName: clinics[1].name, experience: 8, status: "active",
      bio: "طبيبة أطفال، تعمل في النقطة الطبية بالمواصي.", license: "PS-GZ-20931" },
    { uid: pending, name: "د. هبة النجار", specialty: "طب نساء وولادة", clinicId: "shifa", clinicName: clinics[0].name, experience: 6, status: "pending_verification",
      bio: "", license: "PS-GZ-30417" },
  ];
  for (const d of doctors) {
    const { uid, ...data } = d;
    await db.doc(`doctorProfiles/${uid}`).set({ ...data, createdAt: FieldValue.serverTimestamp(), updatedAt: FieldValue.serverTimestamp() });
  }

  // Slots for the next 7 days: 9:00 to 12:30 every 30 minutes.
  const old = await db.collection("timeSlots").get();
  for (const s of old.docs) await s.ref.delete();
  for (const d of [doctors[0], doctors[1]]) {
    for (let day = 0; day < 7; day++) {
      const key = gazaDay(day);
      for (let i = 0; i < 8; i++) {
        const start = at(key, 9 + Math.floor(i / 2), (i % 2) * 30);
        if (start.getTime() < Date.now()) continue;
        await db.collection("timeSlots").add({
          doctorId: d.uid,
          clinicId: d.clinicId,
          date: key,
          start: Timestamp.fromDate(start),
          end: Timestamp.fromDate(new Date(start.getTime() + 30 * 60000)),
          available: true,
          active: true,
          appointmentId: null,
          createdAt: FieldValue.serverTimestamp(),
          updatedAt: FieldValue.serverTimestamp(),
        });
      }
    }
  }

  // One sample consultation.
  const c = await db.collection("consultations").add({
    patientId: patient,
    patientName: "سارة أحمد",
    doctorId: doc1,
    doctorName: "د. محمد عودة",
    title: "صداع مستمر",
    symptoms: "صداع في مقدمة الرأس يزيد وقت الظهر، مع دوخة خفيفة.",
    duration: "3 أيام",
    notes: "",
    status: "submitted",
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });
  await c.collection("messages").add({
    senderId: patient,
    senderRole: "patient",
    text: "الصداع يزيد وقت الظهر، ومعه ضغط بالعينين.",
    kind: "message",
    createdAt: FieldValue.serverTimestamp(),
  });

  console.log("Seed done: 5 accounts, 3 clinics, 3 doctors, slots for 7 days, 1 consultation.");
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
