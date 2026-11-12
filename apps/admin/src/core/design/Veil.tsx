import styles from './design.module.css';

/** An action is running (the app's rule: a veil for actions). */
export function Veil({ label }: { label: string }) {
  return (
    <div role="status" aria-live="polite" className={styles.veil}>
      <span className={styles.veilArch} aria-hidden="true" />
      <span>{label}</span>
    </div>
  );
}
