import { GRADE_LABEL_AR, type Grade } from '../../../shared/domain/labels.ar';
import type { StudentGender } from '../../../shared/domain/student-gender';

/** The visible text of a guardian's push notification (Arabic, verbatim from the spec). */
export interface NotificationText {
  readonly title: string;
  readonly body: string;
}

interface StudentDay {
  studentName: string;
  /** Null for a student added before genders were recorded: neutral wording. */
  gender: StudentGender | null;
  /** The session's local date, YYYY-MM-DD (Asia/Damascus). */
  date: string;
  /** Today's local date when the notification is sent, YYYY-MM-DD (Asia/Damascus). */
  today: string;
}

/** An ayah by surah number (1–114, compared) and surah name (shown). */
export interface NamedAyah {
  surah: number;
  surahName: string;
  ayah: number;
}

export interface RecitationTextInput extends StudentDay {
  from: NamedAyah;
  to: NamedAyah;
  grade: Grade;
}

export interface AbsenceTextInput extends StudentDay {
  circleName: string;
}

const RECITED: Record<StudentGender, string> = { MALE: 'سمّع', FEMALE: 'سمّعت' };
const WAS_ABSENT: Record<StudentGender, string> = { MALE: 'غاب', FEMALE: 'غابت' };

const MONTHS_AR = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
] as const;

const EASTERN_DIGITS = '٠١٢٣٤٥٦٧٨٩';

/** The number in Eastern Arabic digits (١٠ for 10). */
function arabicDigits(n: number): string {
  return String(n).replace(/\d/g, (d) => EASTERN_DIGITS[Number(d)] ?? d);
}

/** "اليوم" for today, else "يوم ١٠ نوفمبر" (day and Arabic month name, no year). */
function dayPhrase(date: string, today: string): string {
  if (date === today) return 'اليوم';
  const [, month, day] = date.split('-').map(Number);
  return `يوم ${arabicDigits(day ?? 0)} ${MONTHS_AR[(month ?? 1) - 1] ?? ''}`;
}

/** "النبإ ١ إلى ٤٠" within one surah, "الفاتحة ٧ إلى البقرة ٥" across surahs. */
function rangeText(input: RecitationTextInput): string {
  const { from, to } = input;
  const start = `${from.surahName} ${arabicDigits(from.ayah)}`;
  const end =
    from.surah === to.surah ? arabicDigits(to.ayah) : `${to.surahName} ${arabicDigits(to.ayah)}`;
  return `${start} إلى ${end}`;
}

export function recitationRecordedText(input: RecitationTextInput): NotificationText {
  const summary = `${rangeText(input)}، التقدير: ${GRADE_LABEL_AR[input.grade]}`;
  if (input.gender === null) {
    return { title: `تسميع جديد لـ ${input.studentName}`, body: summary };
  }
  const when = dayPhrase(input.date, input.today);
  return {
    title: input.studentName,
    body: `${RECITED[input.gender]} ${input.studentName} ${when} ${summary}`,
  };
}

export function absenceRecordedText(input: AbsenceTextInput): NotificationText {
  if (input.gender === null) {
    return {
      title: input.studentName,
      body: `سُجّل غياب ${input.studentName} عن ${input.circleName}`,
    };
  }
  const when = dayPhrase(input.date, input.today);
  return {
    title: input.studentName,
    body: `${WAS_ABSENT[input.gender]} ${input.studentName} ${when} عن ${input.circleName}`,
  };
}
