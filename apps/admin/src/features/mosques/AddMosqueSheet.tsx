import {
  mosqueNameSchema,
  personNameSchema,
  phoneSchema,
  type IssuedInviteResponse,
  type MosqueResponse,
} from 'contracts';
import { useState } from 'react';
import { Button } from '../../core/design/Button';
import { CodeSheet } from '../../core/design/CodeSheet';
import styles from '../../core/design/design.module.css';
import { Field } from '../../core/design/Field';
import { Sheet } from '../../core/design/Sheet';
import { useSnackbar } from '../../core/design/Snackbar';
import { check, useSubmit } from '../../core/forms/useSubmit';
import { normalizePhone } from '../../core/format/phone';
import { ar } from '../../core/i18n/ar';
import { createMosque } from './api';
import { useStoreMosque } from './queries';

type F = 'name' | 'managerName' | 'managerPhone';
const fieldOf = {
  INVALID_MOSQUE_NAME: 'name',
  INVALID_NAME: 'managerName',
  INVALID_PHONE: 'managerPhone',
} as const;

/** Spec §3.3: the mosque and its manager; the code follows at once in the same place. */
export function AddMosqueSheet({ onClose }: { onClose: () => void }) {
  const snackbar = useSnackbar();
  const store = useStoreMosque();
  const form = useSubmit<F>(fieldOf);
  const [name, setName] = useState('');
  const [managerName, setManagerName] = useState('');
  const [managerPhone, setManagerPhone] = useState('');
  const [issued, setIssued] = useState<{ mosque: MosqueResponse; invite: IssuedInviteResponse }>();

  if (issued) {
    return (
      <CodeSheet
        invite={issued.invite}
        title={ar.mosques.added(issued.mosque.name)}
        to={{ name: issued.mosque.managerName, phone: issued.mosque.managerPhone }}
        reissueHint={ar.mosques.reissueHint}
        onClose={onClose}
      />
    );
  }

  const submit = () =>
    form.submit(
      () => ({
        name: check(mosqueNameSchema.safeParse(name).success, ar.errors.INVALID_MOSQUE_NAME),
        managerName: check(personNameSchema.safeParse(managerName).success, ar.errors.INVALID_NAME),
        managerPhone: check(
          phoneSchema.safeParse(normalizePhone(managerPhone)).success,
          ar.errors.INVALID_PHONE,
        ),
      }),
      async () => {
        const result = await createMosque({
          name: name.trim(),
          managerName: managerName.trim(),
          managerPhone: normalizePhone(managerPhone),
        });
        store(result.mosque);
        if (result.invite) {
          setIssued({ mosque: result.mosque, invite: result.invite });
        } else {
          snackbar(ar.mosques.addedNoCode(result.mosque.name));
          onClose();
        }
      },
    );

  return (
    <Sheet open title={ar.mosques.addTitle} onClose={onClose}>
      <p className={styles.sheetSub}>{ar.mosques.addSub}</p>
      <form
        noValidate
        onSubmit={(e) => {
          e.preventDefault();
          void submit();
        }}
      >
        <Field
          label={ar.mosques.name}
          value={name}
          onChange={(e) => setName(e.target.value)}
          error={form.errors.name}
          maxLength={120}
        />
        <Field
          label={ar.mosques.managerName}
          value={managerName}
          onChange={(e) => setManagerName(e.target.value)}
          error={form.errors.managerName}
          maxLength={120}
        />
        <Field
          label={ar.mosques.managerPhone}
          type="tel"
          dir="ltr"
          inputMode="tel"
          value={managerPhone}
          onChange={(e) => setManagerPhone(e.target.value)}
          error={form.errors.managerPhone}
        />
        <Button type="submit" tone="night" wide busy={form.busy}>
          {ar.mosques.addButton}
        </Button>
      </form>
    </Sheet>
  );
}
