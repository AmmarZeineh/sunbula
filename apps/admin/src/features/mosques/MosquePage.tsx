import type { IssuedInviteResponse, MosqueResponse } from 'contracts';
import { useState } from 'react';
import { Link, useParams } from 'react-router';
import { ApiError, errorMessage } from '../../core/api/errors';
import { Card } from '../../core/design/Card';
import { CodeSheet } from '../../core/design/CodeSheet';
import { ConfirmSheet } from '../../core/design/ConfirmSheet';
import { FailureView } from '../../core/design/FailureView';
import { Pill } from '../../core/design/Pill';
import { Shimmer } from '../../core/design/Shimmer';
import { useSnackbar } from '../../core/design/Snackbar';
import { formatDate } from '../../core/format/dates';
import { formatPhone } from '../../core/format/phone';
import { ar } from '../../core/i18n/ar';
import { DetailHeader, PageBody } from '../../core/layout/PageHeader';
import { deactivateMosque, inviteManager, reactivateMosque } from './api';
import { DeactivatedStudents } from './DeactivatedStudents';
import { ChangeManagerSheet, RenameSheet } from './ManagerSheets';
import styles from './mosques.module.css';
import { useMosques, useStoreMosque } from './queries';
import { mosqueStatus } from './status';

type Open =
  | 'rename'
  | 'newCode'
  | 'changeManager'
  | 'deactivate'
  | 'reactivate'
  | { title: string; invite: IssuedInviteResponse; to: { name: string | null; phone: string } };

function headerHint(m: MosqueResponse) {
  if (m.status === 'DEACTIVATED' && m.deactivatedAt) {
    return (
      <>
        <span className={styles.headerPill}>
          <Pill tone="off">{ar.mosques.deactivated}</Pill>
        </span>
        <span>{ar.mosques.since(formatDate(m.deactivatedAt))}</span>
      </>
    );
  }
  return ar.mosques.addedOn(formatDate(m.createdAt));
}

function ActionRow({
  label,
  onClick,
  danger = false,
}: {
  label: string;
  onClick: () => void;
  danger?: boolean;
}) {
  return (
    <button
      type="button"
      className={danger ? `${styles.action} ${styles.danger}` : styles.action}
      onClick={onClick}
    >
      <span>{label}</span>
      <span className={styles.go} aria-hidden>
        ‹
      </span>
    </button>
  );
}

/** Spec §3.4: one mosque, its manager, and what the admin can do to it. */
export function MosquePage() {
  const { id } = useParams();
  const mosques = useMosques();
  const store = useStoreMosque();
  const snackbar = useSnackbar();
  const [open, setOpen] = useState<Open | null>(null);
  const close = () => setOpen(null);
  const mosque = mosques.data?.find((m) => m.id === id);

  if (!mosque) {
    return (
      <>
        <DetailHeader title={ar.mosques.title} backTo="/mosques" />
        <PageBody>
          {mosques.isPending && <Shimmer rows={2} label={ar.feedback.loading} />}
          {mosques.isError && (
            <FailureView
              message={errorMessage(mosques.error)}
              onRetry={() => void mosques.refetch()}
            />
          )}
          {mosques.data && <p className={styles.empty}>{ar.errors.MOSQUE_NOT_FOUND}</p>}
        </PageBody>
      </>
    );
  }

  const status = mosqueStatus(mosque);
  const active = mosque.status === 'ACTIVE';
  const accountsLink = `/accounts?${new URLSearchParams({ phone: mosque.managerPhone })}`;

  return (
    <>
      <DetailHeader title={mosque.name} hint={headerHint(mosque)} backTo="/mosques" />
      <PageBody>
        <Card>
          <h3 className={styles.name}>
            {ar.mosques.manager(mosque.managerName ?? formatPhone(mosque.managerPhone))}
          </h3>
          {mosque.managerName && <p className={styles.meta}>{formatPhone(mosque.managerPhone)}</p>}
          {active && <Pill tone={status.tone}>{status.label}</Pill>}
        </Card>
        <Card className={styles.actions}>
          <ActionRow label={ar.mosques.rename} onClick={() => setOpen('rename')} />
          <ActionRow label={ar.mosques.newCode} onClick={() => setOpen('newCode')} />
          <ActionRow label={ar.mosques.changeManager} onClick={() => setOpen('changeManager')} />
          {active ? (
            <ActionRow label={ar.mosques.deactivate} danger onClick={() => setOpen('deactivate')} />
          ) : (
            <ActionRow label={ar.mosques.reactivate} onClick={() => setOpen('reactivate')} />
          )}
        </Card>
        <p className={styles.note}>{ar.mosques.deactivateNote}</p>
        {!active && <DeactivatedStudents mosqueId={mosque.id} />}
      </PageBody>

      {open === 'rename' && (
        <RenameSheet
          mosque={mosque}
          onClose={close}
          onDone={(renamed) => {
            store(renamed);
            close();
          }}
        />
      )}
      {open === 'newCode' && (
        <ConfirmSheet
          title={ar.mosques.newCodeTitle}
          body={ar.mosques.newCodeBody}
          confirmLabel={ar.mosques.newCodeConfirm}
          tone="night"
          onClose={close}
          onConfirm={async () => {
            const invite = await inviteManager(mosque.id);
            setOpen({
              title: ar.mosques.newCodeShown(mosque.name),
              invite,
              to: { name: mosque.managerName, phone: mosque.managerPhone },
            });
          }}
          explain={(error) =>
            error instanceof ApiError && error.code === 'ACCOUNT_ALREADY_ACTIVE' ? (
              <>
                <p>{errorMessage(error)}</p>
                <Link to={accountsLink}>{ar.mosques.openAccounts}</Link>
              </>
            ) : null
          }
        />
      )}
      {open === 'changeManager' && (
        <ChangeManagerSheet
          mosque={mosque}
          onClose={close}
          onDone={(result) => {
            store(result.mosque);
            if (result.invite) {
              setOpen({
                title: ar.mosques.managerChanged(mosque.name),
                invite: result.invite,
                to: { name: result.mosque.managerName, phone: result.mosque.managerPhone },
              });
            } else {
              snackbar(ar.mosques.managerChangedNoCode);
              close();
            }
          }}
        />
      )}
      {open === 'deactivate' && (
        <ConfirmSheet
          title={ar.mosques.deactivateTitle(mosque.name)}
          body={ar.mosques.deactivateNote}
          confirmLabel={ar.mosques.deactivate}
          tone="danger"
          onClose={close}
          onConfirm={async () => {
            store(await deactivateMosque(mosque.id));
            close();
          }}
        />
      )}
      {open === 'reactivate' && (
        <ConfirmSheet
          title={ar.mosques.reactivateTitle(mosque.name)}
          body={ar.mosques.reactivateBody}
          confirmLabel={ar.mosques.reactivateConfirm}
          tone="night"
          onClose={close}
          onConfirm={async () => {
            store(await reactivateMosque(mosque.id));
            close();
          }}
        />
      )}
      {typeof open === 'object' && open !== null && (
        <CodeSheet
          invite={open.invite}
          title={open.title}
          to={open.to}
          reissueHint={ar.mosques.reissueHint}
          onClose={close}
        />
      )}
    </>
  );
}
