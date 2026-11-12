import { useQuery } from '@tanstack/react-query';
import type { AdminAccountResponse, IssuedInviteResponse } from 'contracts';
import { useState } from 'react';
import { Link, useSearchParams } from 'react-router';
import { ApiError, errorMessage } from '../../core/api/errors';
import { Button } from '../../core/design/Button';
import { Card } from '../../core/design/Card';
import { CodeSheet } from '../../core/design/CodeSheet';
import { ConfirmSheet } from '../../core/design/ConfirmSheet';
import { FailureView } from '../../core/design/FailureView';
import { Field } from '../../core/design/Field';
import { Shimmer } from '../../core/design/Shimmer';
import { formatPhone, normalizePhone } from '../../core/format/phone';
import { ar } from '../../core/i18n/ar';
import { MainHeader, PageBody } from '../../core/layout/PageHeader';
import styles from './accounts.module.css';
import { findAccount, inviteAccount } from './api';
import { roleLine } from './roles';

const isCode = (error: unknown, code: string) => error instanceof ApiError && error.code === code;

function AccountCard({ account }: { account: AdminAccountResponse }) {
  const [step, setStep] = useState<'confirm' | IssuedInviteResponse | null>(null);
  const who = account.fullName ?? formatPhone(account.phone);
  const admin = account.roles.some((r) => r.role === 'ADMIN');

  return (
    <Card className={styles.result}>
      <h3 className={styles.name}>{who}</h3>
      {account.fullName && <p className={styles.note}>{formatPhone(account.phone)}</p>}
      {!account.hasPassword && <p className={styles.note}>{ar.accounts.notJoined}</p>}
      {account.roles.length === 0 ? (
        <p className={styles.note}>{ar.accounts.noRoles}</p>
      ) : (
        <ul className={styles.roles}>
          {account.roles.map((role, i) => (
            <li key={i}>{roleLine(role)}</li>
          ))}
        </ul>
      )}
      {admin ? (
        <p className={styles.note}>
          {ar.accounts.adminNote} <Link to="/admins">{ar.accounts.openAdmins}</Link>
        </p>
      ) : (
        <>
          <Button tone="night" onClick={() => setStep('confirm')}>
            {ar.accounts.newCode}
          </Button>
          <p className={styles.note}>{ar.accounts.newCodeNote}</p>
        </>
      )}
      {step === 'confirm' && (
        <ConfirmSheet
          title={ar.accounts.confirmTitle(who)}
          body={ar.accounts.confirmBody}
          confirmLabel={ar.accounts.newCode}
          tone="night"
          onClose={() => setStep(null)}
          onConfirm={async () => setStep(await inviteAccount(account.accountId))}
        />
      )}
      {step !== null && step !== 'confirm' && (
        <CodeSheet
          invite={step}
          title={ar.accounts.codeTitle(who)}
          to={{ name: account.fullName, phone: account.phone }}
          reissueHint={ar.accounts.reissueHint}
          onClose={() => setStep(null)}
        />
      )}
    </Card>
  );
}

/** Spec §3.6: whose number is this, and a new code to choose a new password. */
export function AccountsPage() {
  const [params, setParams] = useSearchParams();
  const phone = params.get('phone') ?? '';
  const [typed, setTyped] = useState(phone);
  const [empty, setEmpty] = useState(false);
  const account = useQuery({
    queryKey: ['account', phone],
    queryFn: () => findAccount(phone),
    enabled: phone !== '',
    staleTime: 0,
    gcTime: 0,
  });
  const invalidPhone = empty || isCode(account.error, 'INVALID_PHONE');

  return (
    <>
      <MainHeader title={ar.accounts.title} hint={ar.accounts.hint} />
      <PageBody>
        <form
          className={styles.search}
          noValidate
          onSubmit={(e) => {
            e.preventDefault();
            const normalized = normalizePhone(typed);
            setEmpty(normalized === '');
            if (normalized === '') return;
            if (normalized === phone) void account.refetch();
            else setParams({ phone: normalized });
          }}
        >
          <Field
            label={ar.accounts.phone}
            type="tel"
            dir="ltr"
            inputMode="tel"
            value={typed}
            onChange={(e) => setTyped(e.target.value)}
            error={invalidPhone ? ar.errors.INVALID_PHONE : null}
          />
          <Button type="submit" tone="night" busy={account.isFetching}>
            {ar.accounts.search}
          </Button>
        </form>
        {account.isFetching && !account.data && <Shimmer rows={1} label={ar.feedback.loading} />}
        {isCode(account.error, 'ACCOUNT_NOT_FOUND') && (
          <p className={styles.message}>{ar.errors.ACCOUNT_NOT_FOUND}</p>
        )}
        {account.isError &&
          !isCode(account.error, 'ACCOUNT_NOT_FOUND') &&
          !isCode(account.error, 'INVALID_PHONE') && (
            <FailureView
              message={errorMessage(account.error)}
              onRetry={() => void account.refetch()}
            />
          )}
        {account.data && !account.isError && (
          <AccountCard key={account.data.accountId} account={account.data} />
        )}
      </PageBody>
    </>
  );
}
