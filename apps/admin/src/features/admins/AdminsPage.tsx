import { useQuery, useQueryClient } from '@tanstack/react-query';
import type { AdminResponse, IssuedInviteResponse } from 'contracts';
import { useState } from 'react';
import { errorMessage } from '../../core/api/errors';
import { Button } from '../../core/design/Button';
import { Card } from '../../core/design/Card';
import { CodeSheet } from '../../core/design/CodeSheet';
import { ConfirmSheet } from '../../core/design/ConfirmSheet';
import designStyles from '../../core/design/design.module.css';
import { FailureView } from '../../core/design/FailureView';
import { Pill } from '../../core/design/Pill';
import { Shimmer } from '../../core/design/Shimmer';
import { useSnackbar } from '../../core/design/Snackbar';
import { formatPhone } from '../../core/format/phone';
import { ar } from '../../core/i18n/ar';
import { MainHeader, PageBody } from '../../core/layout/PageHeader';
import { useMe } from '../../core/session/auth';
import { AddAdminSheet } from './AddAdminSheet';
import styles from './admins.module.css';
import { inviteAdmin, listAdmins, revokeAdmin } from './api';

const adminsKey = ['admins'] as const;

type Open =
  | { kind: 'add' }
  | { kind: 'newCode' | 'remove'; admin: AdminResponse }
  | { kind: 'code'; admin: AdminResponse; invite: IssuedInviteResponse };

const nameOf = (a: AdminResponse) => a.fullName ?? formatPhone(a.phone);

function AdminCard({
  admin,
  self,
  onNewCode,
  onRemove,
}: {
  admin: AdminResponse;
  self: boolean;
  onNewCode: () => void;
  onRemove: () => void;
}) {
  const name = nameOf(admin);
  const protectedAdmin = admin.isOwner || self;
  return (
    <Card role="article" aria-label={name}>
      <h3 className={styles.name}>{name}</h3>
      {admin.fullName && <p className={styles.meta}>{formatPhone(admin.phone)}</p>}
      <div className={styles.pills}>
        {admin.isOwner && <Pill tone="ok">{ar.admins.owner}</Pill>}
        {self && <Pill tone="ok">{ar.admins.you}</Pill>}
        {!admin.hasPassword && <Pill tone="wait">{ar.admins.waiting}</Pill>}
      </div>
      {!protectedAdmin && (
        <div className={designStyles.row}>
          <Button tone="outline" onClick={onNewCode}>
            {ar.admins.newCode}
          </Button>
          <Button tone="danger" onClick={onRemove}>
            {ar.admins.remove}
          </Button>
        </div>
      )}
    </Card>
  );
}

/** Spec §3.7: the platform's admins. The owner admin and you are never removable here. */
export function AdminsPage() {
  const me = useMe();
  const client = useQueryClient();
  const snackbar = useSnackbar();
  const admins = useQuery({ queryKey: adminsKey, queryFn: listAdmins });
  const [open, setOpen] = useState<Open | null>(null);
  const close = () => setOpen(null);
  const setList = (update: (list: AdminResponse[]) => AdminResponse[]) =>
    client.setQueryData<AdminResponse[]>(adminsKey, (list = []) => update(list));

  return (
    <>
      <MainHeader title={ar.admins.title} hint={ar.admins.hint} />
      <PageBody>
        <div className={styles.toolbar}>
          <h2>{ar.admins.all}</h2>
          <Button tone="night" onClick={() => setOpen({ kind: 'add' })}>
            {ar.admins.add}
          </Button>
        </div>
        {admins.isPending && <Shimmer rows={3} label={ar.feedback.loading} />}
        {admins.isError && (
          <FailureView message={errorMessage(admins.error)} onRetry={() => void admins.refetch()} />
        )}
        {admins.data?.length === 0 && <p className={styles.empty}>{ar.admins.empty}</p>}
        <div className={styles.cards}>
          {admins.data?.map((admin) => (
            <AdminCard
              key={admin.accountId}
              admin={admin}
              self={admin.accountId === me.accountId}
              onNewCode={() => setOpen({ kind: 'newCode', admin })}
              onRemove={() => setOpen({ kind: 'remove', admin })}
            />
          ))}
        </div>
      </PageBody>

      {open?.kind === 'add' && (
        <AddAdminSheet
          onClose={close}
          onAdded={(added) =>
            setList((list) => [...list.filter((a) => a.accountId !== added.accountId), added])
          }
        />
      )}
      {open?.kind === 'newCode' && (
        <ConfirmSheet
          title={ar.accounts.confirmTitle(nameOf(open.admin))}
          body={ar.accounts.confirmBody}
          confirmLabel={ar.accounts.newCode}
          tone="night"
          onClose={close}
          onConfirm={async () =>
            setOpen({
              kind: 'code',
              admin: open.admin,
              invite: await inviteAdmin(open.admin.accountId),
            })
          }
        />
      )}
      {open?.kind === 'remove' && (
        <ConfirmSheet
          title={ar.admins.removeTitle(nameOf(open.admin))}
          body={ar.admins.removeBody}
          confirmLabel={ar.admins.remove}
          tone="danger"
          onClose={close}
          onConfirm={async () => {
            await revokeAdmin(open.admin.accountId);
            setList((list) => list.filter((a) => a.accountId !== open.admin.accountId));
            snackbar(ar.admins.removed(nameOf(open.admin)));
            close();
          }}
        />
      )}
      {open?.kind === 'code' && (
        <CodeSheet
          invite={open.invite}
          title={ar.accounts.codeTitle(nameOf(open.admin))}
          to={{ name: open.admin.fullName, phone: open.admin.phone }}
          reissueHint={ar.admins.reissueHint}
          onClose={close}
        />
      )}
    </>
  );
}
