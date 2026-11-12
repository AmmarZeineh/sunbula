import styles from './design.module.css';

/** ok: مفعّل (leaf), wait: بانتظار المدير (gold), off: موقوف (rose). */
export function Pill({ tone, children }: { tone: 'ok' | 'wait' | 'off'; children: string }) {
  return <span className={`${styles.pill} ${styles[`pill_${tone}`]}`}>{children}</span>;
}
