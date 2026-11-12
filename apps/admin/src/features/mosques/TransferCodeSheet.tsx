import type { TransferCodeResponse } from 'contracts';
import { Button } from '../../core/design/Button';
import styles from '../../core/design/design.module.css';
import { Sheet } from '../../core/design/Sheet';
import { useSnackbar } from '../../core/design/Snackbar';
import { groupCode } from '../../core/format/code';
import { formatDate } from '../../core/format/dates';
import { ar } from '../../core/i18n/ar';

/** The phone app's transfer screen: the code once, with copy. Closing it asks first. */
export function TransferCodeSheet({
  studentName,
  transfer,
  onClose,
}: {
  studentName: string;
  transfer: TransferCodeResponse;
  onClose: () => void;
}) {
  const snackbar = useSnackbar();

  async function copy() {
    try {
      await navigator.clipboard.writeText(transfer.code);
      snackbar(ar.transfer.copied);
    } catch {
      snackbar(ar.invite.copyFailed, 'failure');
    }
  }

  return (
    <Sheet open title={ar.transfer.title} onClose={onClose} guardClose>
      <p className={styles.sheetSub}>{ar.transfer.for(studentName)}</p>
      <p className={styles.code} dir="ltr">
        {groupCode(transfer.code)}
      </p>
      <p className={styles.small}>{ar.transfer.validUntil(formatDate(transfer.expiresAt))}</p>
      <p className={styles.small}>{ar.transfer.hint}</p>
      <div className={styles.stack}>
        <Button tone="night" wide onClick={() => void copy()}>
          {ar.transfer.copy}
        </Button>
      </div>
      <p className={styles.small}>{ar.transfer.once}</p>
    </Sheet>
  );
}
