export type Grade = 'EXCELLENT' | 'VERY_GOOD' | 'GOOD' | 'REPEAT';
export type MistakeType =
  'FORGOT' | 'DIACRITICS' | 'PRONUNCIATION' | 'HESITATION' | 'TAJWEED' | 'PROMPTED';
export type AttendanceStatus = 'PRESENT' | 'ABSENT' | 'LATE' | 'EXCUSED';

export const GRADE_LABEL_AR: Record<Grade, string> = {
  EXCELLENT: 'ممتاز',
  VERY_GOOD: 'جيد جداً',
  GOOD: 'جيد',
  REPEAT: 'يُعاد',
};

export const MISTAKE_LABEL_AR: Record<MistakeType, string> = {
  FORGOT: 'نسيان',
  DIACRITICS: 'تشكيل',
  PRONUNCIATION: 'لفظ',
  HESITATION: 'تردّد',
  TAJWEED: 'تجويد',
  PROMPTED: 'تلقين',
};
