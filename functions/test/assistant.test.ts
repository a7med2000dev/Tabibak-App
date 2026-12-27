// Unit tests for the free rule-based assistant. Run: npx vitest run test/assistant.test.ts
import { describe, expect, it } from "vitest";

import { answer, detectSpecialty, isEmergency, normalize } from "../src/assistant_rules";

const clinics = [
  { id: "shifa", name: "عيادة الشفاء", area: "الرمال – غزة", isFieldPoint: false, workingHours: "8 – 2" },
  { id: "mawasi", name: "نقطة المواصي", area: "المواصي – خان يونس", isFieldPoint: true, workingHours: "9 – 1" },
];
const doctors = [
  { id: "d1", name: "د. محمد", specialty: "طب عام", clinicId: "shifa", clinicName: "عيادة الشفاء" },
  { id: "d2", name: "د. ريم", specialty: "طب أطفال", clinicId: "mawasi", clinicName: "نقطة المواصي" },
];
const today = new Set(["d2"]);
const clinicsToday = new Set(["mawasi"]);

describe("assistant rules", () => {
  it("normalizes Arabic letters", () => {
    expect(normalize("أطفال")).toBe(normalize("اطفال"));
    expect(normalize("حامِل")).toBe("حامل");
  });

  it("detects emergencies first", () => {
    expect(isEmergency("عندي ألم شديد في الصدر")).toBe(true);
    const r = answer("ابني لا يتنفس جيدًا", clinics, doctors, today, clinicsToday);
    expect(r.emergency).toBe(true);
    expect(r.text).toContain("101");
    expect(r.doctorIds).toEqual([]);
  });

  it("suggests a specialty from words", () => {
    expect(detectSpecialty("عندي ألم في الضرس")).toBe("طب أسنان");
    expect(detectSpecialty("ابني عنده حرارة")).toBe("طب أطفال");
    expect(detectSpecialty("كيف حالك")).toBeNull();
  });

  it("returns pediatric doctors available today", () => {
    const r = answer("أريد طبيب أطفال متاح اليوم", clinics, doctors, today, clinicsToday);
    expect(r.emergency).toBe(false);
    expect(r.doctorIds).toEqual(["d2"]);
  });

  it("falls back to general medicine when the specialty is missing", () => {
    const r = answer("عندي ألم في الضرس", clinics, doctors, today, clinicsToday);
    expect(r.doctorIds).toEqual(["d1"]);
    expect(r.text).toContain("طب عام");
  });

  it("lists field medical points by area", () => {
    const r = answer("نقاط طبية ميدانية في خان يونس", clinics, doctors, today, clinicsToday);
    expect(r.text).toContain("نقطة المواصي");
    expect(r.text).not.toContain("عيادة الشفاء");
  });

  it("gives writing help", () => {
    const r = answer("ساعدني أكتب استشارة", clinics, doctors, today, clinicsToday);
    expect(r.text).toContain("منذ متى");
  });

  it("never diagnoses", () => {
    const r = answer("عندي صداع", clinics, doctors, today, clinicsToday);
    expect(r.text).not.toMatch(/تشخيص[ك]? هو|مصاب ب/);
  });
});
