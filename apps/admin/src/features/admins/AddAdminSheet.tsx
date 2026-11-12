import {
  personNameSchema,
  phoneSchema,
  type AdminResponse,
  type IssuedInviteResponse,
} from 'contracts';
import { useState } from 'react';
import { Button } from '../../core/design/Button';
import { CodeSheet } from '../../core/design/CodeSheet';
import styles from '../../core/design/design.module.css';
import { Field } from '../../core/design/Field';
import { Sheet } from '../../core/design/Sheet';
import { useSnackbar } from '../../core/design/Snackbar';
import { check, useSubmit } from '../../core/forms/useSubmit';
import { formatPhone, normalizePhone } from '../../core/format/phone';
import { ar } from '../../core/i18n/ar';
import { addAdmin } from './api';

type F = 'fullName' | 'phone';
const fieldOf = {
  INVALID_NAME: 'fullName',
  INVALID_PHONE: 'phone',
  ALREADY_ADMIN: 'phone',
} as const;

/** Spec §3.7: an admin is added like a mosque's manager, by name and phone, then the code. */
export function AddAdminSheet({
  onAdded,
  onClose,
}: {
  onAdded: (admin: AdminResponse) => void;
  onClose: () => void;
}) {
  const snackbar = useSnackbar();
  const form = useSubmit<F>(fieldOf);
  const [fullName, setFullName] = useState('');
  const [phone, setPhone] = useState('');
  const [issued, setIssued] = useState<{ admin: AdminResponse; invite: IssuedInviteResponse }>();

  if (issued) {
    const who = issued.admin.fullName ?? formatPhone(issued.admin.phone);
    return (
      <CodeSheet
        invite={issued.invite}
        title={ar.admins.added(who)}
        to={{ name: issued.admin.fullName, phone: issued.admin.phone }}
        reissueHint={ar.admins.reissueHint}
        onClose={onClose}
      />
    );
  }

  const submit = () =>
    form.submit(
      () => ({
        fullName: check(personNameSchema.safeParse(fullName).success, ar.errors.INVALID_NAME),
        phone: check(phoneSchema.safeParse(normalizePhone(phone)).success, ar.errors.INVALID_PHONE),
      }),
      async () => {
        const result = await addAdmin({ fullName: fullName.trim(), phone: normalizePhone(phone) });
        onAdded(result.admin);
        if (result.invite) {
          setIssued({ admin: result.admin, invite: result.invite });
        } else {
          snackbar(ar.admins.addedNoCode(result.admin.fullName ?? formatPhone(result.admin.phone)));
          onClose();
        }
      },
    );

  return (
    <Sheet open title={ar.admins.addTitle} onClose={onClose}>
      <p className={styles.sheetSub}>{ar.admins.addSub}</p>
      <form
        noValidate
        onSubmit={(e) => {
          e.preventDefault();
          void submit();
        }}
      >
        <Field
          label={ar.admins.name}
          value={fullName}
          onChange={(e) => setFullName(e.target.value)}
          error={form.errors.fullName}
          maxLength={120}
        />
        <Field
          label={ar.admins.phone}
          type="tel"
          dir="ltr"
          inputMode="tel"
          value={phone}
          onChange={(e) => setPhone(e.target.value)}
          error={form.errors.phone}
        />
        <Button type="submit" tone="night" wide busy={form.busy}>
          {ar.admins.addButton}
        </Button>
      </form>
    </Sheet>
  );
}
