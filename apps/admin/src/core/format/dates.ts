const dateFormat = new Intl.DateTimeFormat('ar-SY', {
  timeZone: 'Asia/Damascus',
  day: 'numeric',
  month: 'long',
  year: 'numeric',
});

/** An API timestamp as a Damascus calendar date in Arabic ("٢٠ تشرين الثاني ٢٠٢٦"). */
export function formatDate(iso: string): string {
  return dateFormat.format(new Date(iso));
}
