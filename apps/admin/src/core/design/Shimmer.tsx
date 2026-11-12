import styles from './design.module.css';

/** Page loading (the app's rule: shimmer for screens). */
export function Shimmer({ rows = 3, label }: { rows?: number; label: string }) {
  return (
    <div role="status" aria-label={label} className={styles.shimmerList}>
      {Array.from({ length: rows }, (_, i) => (
        <div key={i} className={styles.shimmer} />
      ))}
    </div>
  );
}
