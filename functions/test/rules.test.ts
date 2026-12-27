// Security rules tests. Run: npm run test:rules
import { readFileSync } from "node:fs";
import { afterAll, beforeAll, beforeEach, describe, it } from "vitest";
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from "@firebase/rules-unit-testing";
import { doc, getDoc, setDoc, updateDoc, serverTimestamp, collection, addDoc } from "firebase/firestore";
import { ref, uploadBytes, getBytes } from "firebase/storage";

let env: RulesTestEnvironment;

beforeAll(async () => {
  env = await initializeTestEnvironment({
    projectId: "demo-tabibak",
    firestore: { rules: readFileSync("../firestore.rules", "utf8") },
    storage: { rules: readFileSync("../storage.rules", "utf8") },
  });
});

afterAll(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, "users/patient1"), { role: "patient", status: "active", displayName: "P1", email: "p1@x.test" });
    await setDoc(doc(db, "users/patient2"), { role: "patient", status: "active", displayName: "P2", email: "p2@x.test" });
    await setDoc(doc(db, "users/doctor1"), { role: "doctor", status: "active", displayName: "D1", email: "d1@x.test" });
    await setDoc(doc(db, "users/doctor2"), { role: "doctor", status: "active", displayName: "D2", email: "d2@x.test" });
    await setDoc(doc(db, "users/pendingDoc"), { role: "doctor", status: "pending_verification", displayName: "D3", email: "d3@x.test" });
    await setDoc(doc(db, "users/admin1"), { role: "admin", status: "active", displayName: "A1", email: "a1@x.test" });
    await setDoc(doc(db, "doctorProfiles/doctor1"), { name: "D1", clinicId: "c1", status: "active" });
    await setDoc(doc(db, "clinics/c1"), { name: "Clinic", clinicType: "clinic", adminUid: "admin1" });
    await setDoc(doc(db, "consultations/k1"), { patientId: "patient1", doctorId: "doctor1", status: "submitted", title: "t" });
    await setDoc(doc(db, "consultations/kPending"), { patientId: "patient1", doctorId: "pendingDoc", status: "submitted", title: "t" });
    await setDoc(doc(db, "appointments/a1"), { patientId: "patient1", doctorId: "doctor1", clinicId: "c1", status: "pending" });
    await setDoc(doc(db, "timeSlots/s1"), { doctorId: "doctor1", available: true, active: true });
  });
});

const as = (uid: string) => env.authenticatedContext(uid).firestore();

function newConsultation(patientId: string, extra: Record<string, unknown> = {}) {
  return {
    patientId,
    patientName: "P",
    doctorId: "doctor1",
    doctorName: "D1",
    title: "صداع",
    symptoms: "صداع منذ يومين",
    duration: "يومان",
    notes: "",
    status: "submitted",
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    ...extra,
  };
}

describe("users", () => {
  it("allows a new user to create own profile as an active patient", async () => {
    await assertSucceeds(
      setDoc(doc(as("newUser"), "users/newUser"), {
        role: "patient",
        status: "active",
        displayName: "N",
        email: "n@x.test",
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      }),
    );
  });

  it("denies creating an account with the admin or doctor role", async () => {
    await assertFails(
      setDoc(doc(as("newUser"), "users/newUser"), {
        role: "admin",
        status: "active",
        displayName: "N",
        email: "n@x.test",
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      }),
    );
  });

  it("denies a user changing own role or status", async () => {
    await assertFails(updateDoc(doc(as("patient1"), "users/patient1"), { role: "admin" }));
    await assertFails(updateDoc(doc(as("pendingDoc"), "users/pendingDoc"), { status: "active" }));
  });

  it("allows changing own display name", async () => {
    await assertSucceeds(updateDoc(doc(as("patient1"), "users/patient1"), { displayName: "New", updatedAt: serverTimestamp() }));
  });

  it("denies reading another user's profile", async () => {
    await assertFails(getDoc(doc(as("patient2"), "users/patient1")));
  });

  it("denies unauthenticated reads", async () => {
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), "users/patient1")));
  });
});

describe("consultations", () => {
  it("allows a patient to create own submitted consultation", async () => {
    await assertSucceeds(setDoc(doc(as("patient1"), "consultations/new1"), newConsultation("patient1")));
  });

  it("denies creating a consultation for another patient", async () => {
    await assertFails(setDoc(doc(as("patient2"), "consultations/new2"), newConsultation("patient1")));
  });

  it("denies creating a consultation with a status other than submitted", async () => {
    await assertFails(setDoc(doc(as("patient1"), "consultations/new3"), newConsultation("patient1", { status: "answered" })));
  });

  it("denies a doctor creating a consultation", async () => {
    await assertFails(setDoc(doc(as("doctor1"), "consultations/new4"), newConsultation("doctor1")));
  });

  it("allows the patient and the assigned verified doctor to read it", async () => {
    await assertSucceeds(getDoc(doc(as("patient1"), "consultations/k1")));
    await assertSucceeds(getDoc(doc(as("doctor1"), "consultations/k1")));
  });

  it("denies other patients and other doctors", async () => {
    await assertFails(getDoc(doc(as("patient2"), "consultations/k1")));
    await assertFails(getDoc(doc(as("doctor2"), "consultations/k1")));
  });

  it("denies a doctor who is not verified yet", async () => {
    await assertFails(getDoc(doc(as("pendingDoc"), "consultations/kPending")));
  });

  it("denies changing the status from the app", async () => {
    await assertFails(updateDoc(doc(as("patient1"), "consultations/k1"), { status: "closed" }));
    await assertFails(updateDoc(doc(as("doctor1"), "consultations/k1"), { status: "answered" }));
  });

  it("allows the patient to add a message, denies a stranger", async () => {
    const msg = (sender: string, role: string) => ({
      senderId: sender,
      senderRole: role,
      kind: "message",
      text: "مرحبا",
      createdAt: serverTimestamp(),
    });
    await assertSucceeds(addDoc(collection(as("patient1"), "consultations/k1/messages"), msg("patient1", "patient")));
    await assertSucceeds(addDoc(collection(as("doctor1"), "consultations/k1/messages"), msg("doctor1", "doctor")));
    await assertFails(addDoc(collection(as("patient2"), "consultations/k1/messages"), msg("patient2", "patient")));
    await assertFails(addDoc(collection(as("patient1"), "consultations/k1/messages"), { ...msg("patient1", "patient"), kind: "recommendation" }));
  });
});

describe("appointments and slots", () => {
  it("denies creating an appointment from the app (booking runs in a Cloud Function)", async () => {
    await assertFails(setDoc(doc(as("patient1"), "appointments/x"), { patientId: "patient1", status: "confirmed" }));
  });

  it("allows the patient, the doctor and the admin to read the appointment", async () => {
    await assertSucceeds(getDoc(doc(as("patient1"), "appointments/a1")));
    await assertSucceeds(getDoc(doc(as("doctor1"), "appointments/a1")));
    await assertSucceeds(getDoc(doc(as("admin1"), "appointments/a1")));
  });

  it("denies another patient reading it", async () => {
    await assertFails(getDoc(doc(as("patient2"), "appointments/a1")));
  });

  it("denies any client write to time slots", async () => {
    await assertFails(updateDoc(doc(as("patient1"), "timeSlots/s1"), { available: false }));
    await assertFails(updateDoc(doc(as("admin1"), "timeSlots/s1"), { available: false }));
  });
});

describe("clinics", () => {
  it("allows the clinic admin to update clinic info", async () => {
    await assertSucceeds(
      updateDoc(doc(as("admin1"), "clinics/c1"), { name: "عيادة", clinicType: "field_medical_point", infoUpdatedAt: serverTimestamp() }),
    );
  });

  it("denies a patient updating clinic info", async () => {
    await assertFails(updateDoc(doc(as("patient1"), "clinics/c1"), { name: "x", infoUpdatedAt: serverTimestamp() }));
  });

  it("denies the admin changing the clinic owner", async () => {
    await assertFails(updateDoc(doc(as("admin1"), "clinics/c1"), { adminUid: "patient1", infoUpdatedAt: serverTimestamp() }));
  });
});

describe("storage", () => {
  const pdf = new Uint8Array([37, 80, 68, 70]);

  it("allows a patient to upload a PDF to own private folder", async () => {
    const storage = env.authenticatedContext("patient1").storage();
    await assertSucceeds(uploadBytes(ref(storage, "medical/patient1/k1/a.pdf"), pdf, { contentType: "application/pdf" }));
  });

  it("denies other file types", async () => {
    const storage = env.authenticatedContext("patient1").storage();
    await assertFails(uploadBytes(ref(storage, "medical/patient1/k1/a.exe"), pdf, { contentType: "application/x-msdownload" }));
  });

  it("denies files over 10 MB", async () => {
    const storage = env.authenticatedContext("patient1").storage();
    const big = new Uint8Array(10 * 1024 * 1024 + 1);
    await assertFails(uploadBytes(ref(storage, "medical/patient1/k1/big.pdf"), big, { contentType: "application/pdf" }));
  });

  it("denies uploading into another patient's folder", async () => {
    const storage = env.authenticatedContext("patient2").storage();
    await assertFails(uploadBytes(ref(storage, "medical/patient1/k1/a.pdf"), pdf, { contentType: "application/pdf" }));
  });

  it("denies another patient reading the file", async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await uploadBytes(ref(ctx.storage(), "medical/patient1/k1/r.pdf"), pdf, { contentType: "application/pdf" });
    });
    await assertFails(getBytes(ref(env.authenticatedContext("patient2").storage(), "medical/patient1/k1/r.pdf")));
  });
});
