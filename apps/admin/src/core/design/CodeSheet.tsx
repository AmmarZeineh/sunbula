import type { IssuedInviteResponse } from 'contracts';
import { formatDate } from '../format/dates';
import { validDays } from '../format/count';
import { formatPhone } from '../format/phone';
import { ar } from '../i18n/ar';
import { Button, ButtonLink } from './Button';
import styles from './design.module.css';
import { Sheet } from './Sheet';
import { useSnackbar } from './Snackbar';

const DAY_MS = 24 * 60 * 60 * 1000;

/** "K7M42Q" → "K7M-42Q": easier to read aloud; the message carries the code as issued. */
function groupCode(code: string): string {
  return code.length === 6 ? `${code.slice(0, 3)}-${code.slice(3)}` : code;
}

export interface CodeSheetProps {
  invite: IssuedInviteResponse;
  title: string;
  to: { name: string | null; phone: string };
  /** Where a new code can be issued if this one is lost. */
  reissueHint: string;
  onClose: () => void;
}

/** An invite code shown once, with WhatsApp and copy. Closing it asks first. */
export function CodeSheet({ invite, title, to, reissueHint, onClose }: CodeSheetProps) {
  const snackbar = useSnackbar();
  const phone = formatPhone(to.phone);
  const days = Math.max(1, Math.round((Date.parse(invite.expiresAt) - Date.now()) / DAY_MS));

  async function copy() {
    try {
      await navigator.clipboard.writeText(invite.message);
      snackbar(ar.invite.copied);
    } catch {
      snackbar(ar.invite.copyFailed, 'failure');
    }
  }

  return (
    <Sheet open title={title} onClose={onClose} guardClose>
      <p className={styles.sheetSub}>
        {to.name ? ar.invite.sendTo(to.name, phone) : ar.invite.sendToPhone(phone)}
      </p>
      <p className={styles.code} dir="ltr">
        {groupCode(invite.code)}
      </p>
      <p className={styles.small}>
        {validDays(days)}، {ar.invite.until(formatDate(invite.expiresAt))}
      </p>
      <div className={styles.stack}>
        <ButtonLink
          tone="whatsapp"
          wide
          href={invite.whatsappUrl}
          target="_blank"
          rel="noopener noreferrer"
        >
          {ar.invite.whatsapp}
        </ButtonLink>
        <Button tone="outline" wide onClick={() => void copy()}>
          {ar.invite.copy}
        </Button>
      </div>
      <p className={styles.small}>
        {ar.invite.once} {reissueHint}
      </p>
    </Sheet>
  );
}
