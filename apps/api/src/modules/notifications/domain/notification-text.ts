import { GRADE_LABEL_AR, type Grade } from '../../../shared/domain/labels.ar';

/** The visible text of a guardian's push notification (Arabic, verbatim from the spec). */
export interface NotificationText {
  readonly title: string;
  readonly body: string;
}

export interface RecitationTextInput {
  studentName: string;
  from: { surahName: string; ayah: number };
  to: { surahName: string; ayah: number };
  grade: Grade;
}

export interface AbsenceTextInput {
  studentName: string;
  circleName: string;
  /** The session's local date, YYYY-MM-DD. */
  date: string;
}

export function recitationRecordedText(input: RecitationTextInput): NotificationText {
  const { from, to } = input;
  return {
    title: `تسميع جديد لـ ${input.studentName}`,
    body:
      `${from.surahName} ${from.ayah} إلى ${to.surahName} ${to.ayah}، ` +
      `التقييم: ${GRADE_LABEL_AR[input.grade]}`,
  };
}

export function absenceRecordedText(input: AbsenceTextInput): NotificationText {
  return {
    title: `غياب ${input.studentName}`,
    body: `سُجّل غياب ${input.studentName} عن حلقة ${input.circleName} بتاريخ ${input.date}`,
  };
}
