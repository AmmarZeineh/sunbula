import { createContext, useCallback, useContext, useState, type ReactNode } from 'react';
import styles from './design.module.css';

type Tone = 'success' | 'failure';
interface Snack {
  id: number;
  text: string;
  tone: Tone;
}

const SnackbarContext = createContext<(text: string, tone?: Tone) => void>(() => undefined);

/** Server failures and confirmations of finished actions (the app's snackbar rule). */
export function SnackbarProvider({ children }: { children: ReactNode }) {
  const [snack, setSnack] = useState<Snack | null>(null);
  const show = useCallback((text: string, tone: Tone = 'success') => {
    const id = Date.now();
    setSnack({ id, text, tone });
    window.setTimeout(() => setSnack((s) => (s?.id === id ? null : s)), 5000);
  }, []);
  return (
    <SnackbarContext.Provider value={show}>
      {children}
      <div aria-live="polite" className={styles.snackbarSlot}>
        {snack && (
          <div
            role={snack.tone === 'failure' ? 'alert' : 'status'}
            className={`${styles.snackbar} ${styles[`snack_${snack.tone}`]}`}
          >
            {snack.text}
          </div>
        )}
      </div>
    </SnackbarContext.Provider>
  );
}

export function useSnackbar(): (text: string, tone?: Tone) => void {
  return useContext(SnackbarContext);
}
