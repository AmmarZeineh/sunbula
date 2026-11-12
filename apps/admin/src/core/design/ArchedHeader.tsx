import type { ReactNode } from 'react';
import { ar } from '../i18n/ar';
import styles from './design.module.css';

export interface HeaderTab {
  label: string;
  active: boolean;
  onSelect: () => void;
}

export interface ArchedHeaderProps {
  title: string;
  hint?: ReactNode;
  tabs?: HeaderTab[];
  onBack?: () => void;
  backLabel?: string;
  /** Shown at the header's far end (sign out). */
  end?: ReactNode;
}

/** The night-green arched header of the approved style (A). */
export function ArchedHeader({ title, hint, tabs, onBack, backLabel, end }: ArchedHeaderProps) {
  return (
    <header className={styles.header}>
      <div className={styles.headerTop}>
        <span className={styles.brand}>{ar.brand}</span>
        {end}
      </div>
      {tabs && (
        <nav className={styles.tabs}>
          {tabs.map((tab) => (
            <button
              key={tab.label}
              type="button"
              className={tab.active ? `${styles.tab} ${styles.tabOn}` : styles.tab}
              aria-current={tab.active ? 'page' : undefined}
              onClick={tab.onSelect}
            >
              {tab.label}
            </button>
          ))}
        </nav>
      )}
      <div className={styles.titleRow}>
        {onBack && (
          <button type="button" className={styles.back} onClick={onBack} aria-label={backLabel}>
            ›
          </button>
        )}
        <h1 className={styles.title}>{title}</h1>
      </div>
      {hint && <div className={styles.hint}>{hint}</div>}
    </header>
  );
}
