import { useState } from 'react';
import { Link } from 'react-router';
import { errorMessage } from '../../core/api/errors';
import { Button } from '../../core/design/Button';
import { Card } from '../../core/design/Card';
import { FailureView } from '../../core/design/FailureView';
import { Field } from '../../core/design/Field';
import { Pill } from '../../core/design/Pill';
import { Shimmer } from '../../core/design/Shimmer';
import { arabicNumber, countMosques } from '../../core/format/count';
import { formatPhone } from '../../core/format/phone';
import { ar } from '../../core/i18n/ar';
import { MainHeader, PageBody } from '../../core/layout/PageHeader';
import type { MosqueResponse } from 'contracts';
import { AddMosqueSheet } from './AddMosqueSheet';
import styles from './mosques.module.css';
import { useMosques } from './queries';
import { searchMosques } from './search';
import { mosqueStatus } from './status';

function managerLine(m: MosqueResponse): string {
  const parts = [m.managerName, formatPhone(m.managerPhone)];
  if (m.status === 'ACTIVE' && !m.managerJoined) parts.push(ar.mosques.notJoined);
  return ar.mosques.manager(parts.filter(Boolean).join(' · '));
}

function MosqueCard({ mosque }: { mosque: MosqueResponse }) {
  const status = mosqueStatus(mosque);
  return (
    <Link to={`/mosques/${mosque.id}`} className={styles.cardLink}>
      <Card className={styles.card}>
        <h3 className={styles.name}>{mosque.name}</h3>
        <p className={styles.meta}>{managerLine(mosque)}</p>
        <Pill tone={status.tone}>{status.label}</Pill>
      </Card>
    </Link>
  );
}

export function MosquesPage() {
  const mosques = useMosques();
  const [query, setQuery] = useState('');
  const [adding, setAdding] = useState(false);
  const list = mosques.data ?? [];
  const shown = searchMosques(list, query);
  const active = list.filter((m) => m.status === 'ACTIVE').length;

  return (
    <>
      <MainHeader
        title={ar.mosques.title}
        hint={
          mosques.data && list.length > 0
            ? ar.mosques.hint(countMosques(list.length), arabicNumber(active))
            : undefined
        }
      />
      <PageBody>
        <div className={styles.toolbar}>
          <h2>{ar.mosques.all}</h2>
          <Button tone="night" onClick={() => setAdding(true)}>
            {ar.mosques.add}
          </Button>
        </div>
        {mosques.isPending && <Shimmer rows={4} label={ar.feedback.loading} />}
        {mosques.isError && (
          <FailureView
            message={errorMessage(mosques.error)}
            onRetry={() => void mosques.refetch()}
          />
        )}
        {mosques.data && list.length === 0 && <p className={styles.empty}>{ar.mosques.empty}</p>}
        {mosques.data && list.length > 0 && (
          <>
            <Field
              label={ar.mosques.search}
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
            />
            {shown.length === 0 ? (
              <p className={styles.empty}>{ar.mosques.noResults}</p>
            ) : (
              <div className={styles.cards}>
                {shown.map((m) => (
                  <MosqueCard key={m.id} mosque={m} />
                ))}
              </div>
            )}
          </>
        )}
      </PageBody>
      {adding && <AddMosqueSheet onClose={() => setAdding(false)} />}
    </>
  );
}
