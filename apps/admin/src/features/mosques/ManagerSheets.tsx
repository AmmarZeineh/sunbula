import {
  mosqueNameSchema,
  personNameSchema,
  phoneSchema,
  type MosqueResponse,
  type MosqueWithInviteResponse,
} from 'contracts';
import { useState } from 'react';
import { Button } from '../../core/design/Button';
import styles from '../../core/design/design.module.css';
import { Field } from '../../core/design/Field';
import { Sheet } from '../../core/design/Sheet';
import { check, useSubmit } from '../../core/forms/useSubmit';
import { normalizePhone } from '../../core/format/phone';
import { ar } from '../../core/i18n/ar';
import { assignManager, renameMosque } from './api';

/** Renaming: the save button is the confirmation. */
export function RenameSheet({
  mosque,
  onDone,
  onClose,
}: {
  mosque: MosqueResponse;
  onDone: (mosque: MosqueResponse) => void;
  onClose: () => void;
}) {
  const form = useSubmit<'name'>({ INVALID_MOSQUE_NAME: 'name' });
  const [name, setName] = useState(mosque.name);
  const submit = () =>
    form.submit(
      () => ({
        name: check(mosqueNameSchema.safeParse(name).success, ar.errors.INVALID_MOSQUE_NAME),
      }),
      async () => onDone(await renameMosque(mosque.id, name.trim())),
    );
  return (
    <Sheet open title={ar.mosques.rename} onClose={onClose}>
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
        <Button type="submit" tone="night" wide busy={form.busy}>
          {ar.mosques.save}
        </Button>
      </form>
    </Sheet>
  );
}

type ManagerField = 'managerName' | 'managerPhone';

/** Spec §3.4: a new manager by name and phone; the API returns a code if they need one. */
export function ChangeManagerSheet({
  mosque,
  onDone,
  onClose,
}: {
  mosque: MosqueResponse;
  onDone: (result: MosqueWithInviteResponse) => void;
  onClose: () => void;
}) {
  const form = useSubmit<ManagerField>({
    INVALID_NAME: 'managerName',
    INVALID_PHONE: 'managerPhone',
  });
  const [managerName, setManagerName] = useState('');
  const [managerPhone, setManagerPhone] = useState('');
  const submit = () =>
    form.submit(
      () => ({
        managerName: check(personNameSchema.safeParse(managerName).success, ar.errors.INVALID_NAME),
        managerPhone: check(
          phoneSchema.safeParse(normalizePhone(managerPhone)).success,
          ar.errors.INVALID_PHONE,
        ),
      }),
      async () =>
        onDone(
          await assignManager(mosque.id, {
            managerName: managerName.trim(),
            managerPhone: normalizePhone(managerPhone),
          }),
        ),
    );
  return (
    <Sheet open title={ar.mosques.changeManager} onClose={onClose}>
      <p className={styles.sheetSub}>{ar.mosques.changeManagerBody}</p>
      <form
        noValidate
        onSubmit={(e) => {
          e.preventDefault();
          void submit();
        }}
      >
        <Field
          label={ar.mosques.newManagerName}
          value={managerName}
          onChange={(e) => setManagerName(e.target.value)}
          error={form.errors.managerName}
          maxLength={120}
        />
        <Field
          label={ar.mosques.newManagerPhone}
          type="tel"
          dir="ltr"
          inputMode="tel"
          value={managerPhone}
          onChange={(e) => setManagerPhone(e.target.value)}
          error={form.errors.managerPhone}
        />
        <Button type="submit" tone="night" wide busy={form.busy}>
          {ar.mosques.changeManager}
        </Button>
      </form>
    </Sheet>
  );
}
