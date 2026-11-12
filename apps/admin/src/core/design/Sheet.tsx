import { useEffect, useId, useRef, useState, type ReactNode } from 'react';
import { ar } from '../i18n/ar';
import { Button } from './Button';
import styles from './design.module.css';

export interface SheetProps {
  open: boolean;
  onClose: () => void;
  title: string;
  children: ReactNode;
  /**
   * Closing asks first (Escape or the backdrop): for a code shown once, so it is not lost by a
   * stray key.
   */
  guardClose?: boolean;
}

/** A centred sheet over the page (forms, codes, confirmations). */
export function Sheet({ open, onClose, title, children, guardClose = false }: SheetProps) {
  const titleId = useId();
  const panel = useRef<HTMLDivElement>(null);
  const [asking, setAsking] = useState(false);

  useEffect(() => {
    if (open) panel.current?.focus();
    else setAsking(false);
  }, [open]);

  useEffect(() => {
    if (!open) return;
    const onKey = (event: KeyboardEvent) => {
      if (event.key !== 'Escape') return;
      if (guardClose) setAsking(true);
      else onClose();
    };
    document.addEventListener('keydown', onKey);
    return () => document.removeEventListener('keydown', onKey);
  }, [open, guardClose, onClose]);

  if (!open) return null;
  const requestClose = () => (guardClose ? setAsking(true) : onClose());
  return (
    <div
      className={styles.scrim}
      onMouseDown={(e) => e.target === e.currentTarget && requestClose()}
    >
      <div
        ref={panel}
        role="dialog"
        aria-modal="true"
        aria-labelledby={titleId}
        tabIndex={-1}
        className={styles.sheet}
      >
        <h2 id={titleId} className={styles.sheetTitle}>
          {title}
        </h2>
        {children}
        {!asking && (
          <Button tone="outline" wide className={styles.sheetClose} onClick={requestClose}>
            {ar.sheet.close}
          </Button>
        )}
        {asking && (
          <div role="alert" className={styles.guard}>
            <p>{ar.sheet.guardTitle}</p>
            <div className={styles.row}>
              <Button tone="outline" onClick={() => setAsking(false)}>
                {ar.sheet.guardBack}
              </Button>
              <Button tone="danger" onClick={onClose}>
                {ar.sheet.guardClose}
              </Button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
