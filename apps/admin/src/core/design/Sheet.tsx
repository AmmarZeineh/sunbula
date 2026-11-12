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

/** The history entry a guarded sheet leaves behind when it closes, dropped on the next tick. */
let pendingDrop: { marker: string; timer: ReturnType<typeof setTimeout> } | null = null;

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

  // A guarded sheet (a code shown once) also survives browser Back, which asks first, and
  // closing or reloading the tab, which the browser confirms. Back pops an extra history entry
  // with the same URL, so the router sees no change.
  useEffect(() => {
    if (!open || !guardClose) return;
    const marker = `sheet-${titleId}`;
    const mark = () => window.history.pushState({ ...window.history.state, sheet: marker }, '');
    const onBack = () => {
      mark();
      setAsking(true);
    };
    const onLeave = (event: BeforeUnloadEvent) => event.preventDefault();
    // A remount (React's StrictMode in development) takes over the entry it left behind.
    if (pendingDrop?.marker === marker) {
      clearTimeout(pendingDrop.timer);
      pendingDrop = null;
    } else {
      mark();
    }
    window.addEventListener('popstate', onBack);
    window.addEventListener('beforeunload', onLeave);
    return () => {
      window.removeEventListener('popstate', onBack);
      window.removeEventListener('beforeunload', onLeave);
      // Drop our entry, unless something (a sign-out redirect) already replaced it.
      if ((window.history.state as { sheet?: string } | null)?.sheet === marker) {
        const timer = setTimeout(() => {
          pendingDrop = null;
          window.history.back();
        }, 0);
        pendingDrop = { marker, timer };
      }
    };
  }, [open, guardClose, titleId]);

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
