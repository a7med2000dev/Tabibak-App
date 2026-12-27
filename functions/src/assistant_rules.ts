// Free rule-based assistant: no external AI service, nothing leaves the project.
// It suggests a specialty from known Arabic words, finds available doctors and
// clinics, and detects emergency signs. It never diagnoses.

export interface ClinicInfo {
  id: string;
  name: string;
  area: string;
  isFieldPoint: boolean;
  workingHours: string;
}

export interface DoctorInfo {
  id: string;
  name: string;
  specialty: string;
  clinicId: string;
  clinicName: string;
}

export interface AssistantReply {
  text: string;
  emergency: boolean;
  doctorIds: string[];
}

// Removes diacritics and unifies letters so "أطفال" and "اطفال" match.
export function normalize(text: string): string {
  return text
    .replace(/[ً-ْـ]/g, "")
    .replace(/[أإآ]/g, "ا")
    .replace(/ى/g, "ي")
    .replace(/ة/g, "ه")
    .replace(/ؤ/g, "و")
    .replace(/ئ/g, "ي")
    .toLowerCase();
}

const has = (text: string, words: string[]) => words.some((w) => text.includes(normalize(w)));

export const RED_FLAGS = [
  "الم شديد في الصدر", "الم في الصدر", "وجع في الصدر", "ضيق تنفس", "ضيق في التنفس", "مش قادر اتنفس",
  "لا استطيع التنفس", "صعوبه في التنفس", "نزيف شديد", "نزيف قوي", "فقدان الوعي", "فقد الوعي", "اغمي",
  "اغماء", "تشنج", "شلل", "انتحار", "اوذي نفسي", "اقتل نفسي", "لا يتنفس", "ازرق", "حادث", "اصابه بليغه",
  "حرق شديد", "تسمم", "نزيف مع حمل",
];

export const EMERGENCY_TEXT =
  "ما تصفه قد يكون حالة طارئة. اتصل بالإسعاف 101 الآن أو توجّه لأقرب مستشفى أو نقطة طبية فورًا. هذا التطبيق ليس للطوارئ.";

// Specialty -> words that point to it.
export const SPECIALTIES: { specialty: string; words: string[] }[] = [
  { specialty: "طب أطفال", words: ["طفل", "اطفال", "ابني", "بنتي", "رضيع", "مولود", "ولدي"] },
  { specialty: "طب نساء", words: ["حامل", "حمل", "الدوره", "دوره شهريه", "ولاده", "نسائيه", "رحم"] },
  { specialty: "طب أسنان", words: ["سن", "اسنان", "ضرس", "لثه", "فك"] },
  { specialty: "باطنية", words: ["سكري", "السكر", "ضغط الدم", "الضغط", "معده", "قولون", "كبد", "اسهال", "امساك", "حموضه", "غثيان", "استفراغ"] },
  { specialty: "جلدية", words: ["جلد", "طفح", "حكه", "حبوب", "اكزيما", "حساسيه جلد", "قشره"] },
  { specialty: "عيون", words: ["عين", "عيون", "نظر", "رمد"] },
  { specialty: "عظام", words: ["ظهر", "ركبه", "كسر", "مفاصل", "عظم", "رقبه", "التواء"] },
  { specialty: "أنف وأذن وحنجرة", words: ["اذن", "حلق", "لوز", "جيوب", "انف", "سمع"] },
  { specialty: "طب عام", words: ["صداع", "حراره", "سخونه", "سعال", "كحه", "زكام", "رشح", "تعب", "دوخه", "ارهاق"] },
];

const TODAY_WORDS = ["اليوم", "الان", "هلا", "متاح", "فاضي", "حالا"];
const FIELD_WORDS = ["نقطه", "ميدانيه", "خيمه", "مؤقته"];
const WRITE_WORDS = ["اكتب", "اوصف", "وصف", "ساعدني", "استشاره", "اعراضي"];
const GREETING_WORDS = ["مرحبا", "السلام", "اهلا", "هاي"];

export function detectSpecialty(text: string): string | null {
  const t = normalize(text);
  for (const s of SPECIALTIES) if (has(t, s.words)) return s.specialty;
  return null;
}

export function detectArea(text: string, clinics: ClinicInfo[]): string | null {
  const t = normalize(text);
  for (const c of clinics) {
    for (const part of c.area.split(/[–\-،,]/).map((p) => p.trim()).filter((p) => p.length > 2)) {
      if (t.includes(normalize(part))) return part;
    }
  }
  return null;
}

export function isEmergency(text: string): boolean {
  return has(normalize(text), RED_FLAGS);
}

const WRITE_HELP = [
  "لنكتب استشارة واضحة للطبيب، جهّز إجابات هذه الأسئلة:",
  "• أين مكان العَرَض بالضبط؟",
  "• منذ متى بدأ؟ وهل يزيد أو يخف؟",
  "• ما شدته من 1 إلى 10؟",
  "• هل توجد أعراض مرافقة (حرارة، دوخة، غثيان…)؟",
  "• هل لديك أمراض مزمنة أو تتناول أدوية؟",
  "ثم افتح «استشارة جديدة» واختر الطبيب، وأرفق صور التحاليل إن وُجدت.",
].join("\n");

const HELP = [
  "أنا مساعد طبيبك. يمكنني مساعدتك في:",
  "• إيجاد طبيب مناسب، مثل: «أريد طبيب أطفال متاحًا اليوم».",
  "• إيجاد عيادة أو نقطة طبية في منطقتك، مثل: «نقاط طبية في خان يونس».",
  "• ترتيب وصف أعراضك قبل الاستشارة: اكتب «ساعدني أكتب استشارة».",
  "لست طبيبًا ولا أقدّم تشخيصًا.",
].join("\n");

// The main function. Pure: easy to test.
export function answer(
  text: string,
  clinics: ClinicInfo[],
  doctors: DoctorInfo[],
  freeToday: Set<string>,
  clinicsToday: Set<string>,
): AssistantReply {
  const t = normalize(text);

  if (isEmergency(text)) return { text: EMERGENCY_TEXT, emergency: true, doctorIds: [] };

  const specialty = detectSpecialty(text);
  const area = detectArea(text, clinics);
  const wantsToday = has(t, TODAY_WORDS);
  const wantsField = has(t, FIELD_WORDS);
  const wantsWriteHelp = has(t, WRITE_WORDS) && !specialty && !area;

  if (wantsWriteHelp) return { text: WRITE_HELP, emergency: false, doctorIds: [] };

  // Clinics or field points, optionally by area.
  if (!specialty && (area || wantsField)) {
    let list = clinics;
    if (area) list = list.filter((c) => normalize(c.area).includes(normalize(area)));
    if (wantsField) list = list.filter((c) => c.isFieldPoint);
    if (wantsToday) list = list.filter((c) => clinicsToday.has(c.id));
    if (list.length === 0) {
      return {
        text: `لم أجد ${wantsField ? "نقاطًا طبية ميدانية" : "عيادات"}${area ? ` في ${area}` : ""}${wantsToday ? " متاحة اليوم" : ""}. جرّب منطقة أخرى أو افتح قائمة العيادات.`,
        emergency: false,
        doctorIds: [],
      };
    }
    const lines = list.slice(0, 5).map((c) => {
      const type = c.isFieldPoint ? "نقطة طبية ميدانية" : "عيادة";
      const today = clinicsToday.has(c.id) ? " · متاح اليوم" : "";
      return `• ${c.name} (${type}) – ${c.area}\n  ${c.workingHours}${today}`;
    });
    const ids = doctors.filter((d) => list.some((c) => c.id === d.clinicId)).map((d) => d.id);
    return {
      text: `هذه الأماكن المناسبة:\n${lines.join("\n")}`,
      emergency: false,
      doctorIds: sortByToday(ids, freeToday).slice(0, 3),
    };
  }

  // Doctors by specialty (falls back to general medicine).
  if (specialty || wantsToday) {
    let wanted = specialty;
    let list = specialty ? doctors.filter((d) => normalize(d.specialty).includes(normalize(specialty).replace("طب ", ""))) : doctors;
    let note = "";
    if (specialty && list.length === 0) {
      wanted = "طب عام";
      list = doctors.filter((d) => normalize(d.specialty).includes(normalize("عام")));
      note = `لا يوجد طبيب ${specialty} في التطبيق حاليًا، فهذا طبيب عام يمكنه توجيهك:\n`;
    }
    if (area) {
      const inArea = list.filter((d) => clinics.some((c) => c.id === d.clinicId && normalize(c.area).includes(normalize(area))));
      if (inArea.length > 0) list = inArea;
    }
    if (wantsToday) {
      const today = list.filter((d) => freeToday.has(d.id));
      if (today.length === 0) {
        return {
          text: `لا يوجد ${wanted ? `طبيب ${wanted}` : "طبيب"} لديه موعد متاح اليوم. هذه أقرب الخيارات في الأيام القادمة:`,
          emergency: false,
          doctorIds: list.slice(0, 3).map((d) => d.id),
        };
      }
      list = today;
    }
    if (list.length === 0) {
      return { text: "لم أجد طبيبًا مناسبًا الآن. جرّب قائمة العيادات أو أرسل استشارة لطبيب عام.", emergency: false, doctorIds: [] };
    }
    const intro = specialty ? `${note}قد يناسبك ${wanted}. هؤلاء الأطباء:` : "هؤلاء الأطباء المتاحون:";
    return {
      text: `${intro}\nاضغط على الطبيب لرؤية المواعيد والحجز.\nتذكير: هذا اقتراح للتخصص وليس تشخيصًا.`,
      emergency: false,
      doctorIds: sortByToday(list.map((d) => d.id), freeToday).slice(0, 3),
    };
  }

  if (has(t, GREETING_WORDS)) return { text: HELP, emergency: false, doctorIds: [] };

  return {
    text: `لم أفهم طلبك تمامًا.\n${HELP}`,
    emergency: false,
    doctorIds: [],
  };
}

function sortByToday(ids: string[], freeToday: Set<string>): string[] {
  return [...new Set(ids)].sort((a, b) => Number(freeToday.has(b)) - Number(freeToday.has(a)));
}
