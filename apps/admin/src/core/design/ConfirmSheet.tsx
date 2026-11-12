import { useRef, useState, type ReactNode } from 'react';
import { errorMessage } from '../api/errors';
import { Button, type ButtonTone } from './Button';
import styles from './design.module.css';
import { Sheet } from './Sheet';
import { useSnackbar } from './Snackbar';

export interface ConfirmSheetProps {
  title: string;
  body: ReactNode;
  confirmLabel: string;
  tone: Extract<ButtonTone, 'night' | 'danger'>;
  /** Runs once per press; the sheet stays open and busy until it settles. */
  onConfirm: () => Promise<void>;
  onClose: () => void;
  /** An error this action explains in the sheet itself; null leaves it to the snackbar. */
  explain?: (error: unknown) => ReactNode | null;
}

/** Every action that changes something asks here first (spec anti-goal: no unconfirmed change). */
export function ConfirmSheet({
  title,
  body,
  confirmLabel,
  tone,
  onConfirm,
  onClose,
  explain,
}: ConfirmSheetProps) {
  const snackbar = useSnackbar();
  const running = useRef(false);
  const [busy, setBusy] = useState(false);
  const [explained, setExplained] = useState<ReactNode>(null);

  async function confirm() {
    if (running.current) return;
    running.current = true;
    setBusy(true);
    setExplained(null);
    try {
      await onConfirm();
    } catch (error) {
      const inSheet = explain?.(error) ?? null;
      if (inSheet) setExplained(inSheet);
      else snackbar(errorMessage(error), 'failure');
    } finally {
      running.current = false;
      setBusy(false);
    }
  }

  return (
    <Sheet open title={title} onClose={onClose}>
      <div className={styles.sheetSub}>{body}</div>
      <Button tone={tone} wide busy={busy} onClick={() => void confirm()}>
        {confirmLabel}
      </Button>
      {explained && (
        <div role="alert" className={styles.sheetError}>
          {explained}
        </div>
      )}
    </Sheet>
  );
}
