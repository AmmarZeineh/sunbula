import { useQueryClient } from '@tanstack/react-query';
import type { AdminMosqueStudentResponse, TransferCodeResponse } from 'contracts';
import { useRef, useState } from 'react';
import { ApiError, errorMessage } from '../../core/api/errors';
import { Card } from '../../core/design/Card';
import { FailureView } from '../../core/design/FailureView';
import { Shimmer } from '../../core/design/Shimmer';
import { useSnackbar } from '../../core/design/Snackbar';
import { ar } from '../../core/i18n/ar';
import { issueTransferCode } from './api';
import styles from './mosques.module.css';
import { mosquesKey, useMosqueStudents } from './queries';
import { TransferCodeSheet } from './TransferCodeSheet';

/**
 * Spec §3.5: a deactivated mosque has no manager to issue transfer codes, so the admin does,
 * one student at a time. Render only for a deactivated mosque.
 */
export function DeactivatedStudents({ mosqueId }: { mosqueId: string }) {
  const students = useMosqueStudents(mosqueId);
  const client = useQueryClient();
  const snackbar = useSnackbar();
  const issuing = useRef<string | null>(null);
  const [busyId, setBusyId] = useState<string | null>(null);
  const [shown, setShown] = useState<{ name: string; transfer: TransferCodeResponse }>();

  async function issue(student: AdminMosqueStudentResponse) {
    if (issuing.current) return;
    issuing.current = student.id;
    setBusyId(student.id);
    try {
      setShown({ name: student.fullName, transfer: await issueTransferCode(student.id) });
    } catch (error) {
      snackbar(errorMessage(error), 'failure');
      // Reactivated meanwhile: its manager issues codes now; show the mosque as it is.
      if (error instanceof ApiError && error.code === 'MOSQUE_ACTIVE') {
        await client.invalidateQueries({ queryKey: mosquesKey, exact: true });
      }
    } finally {
      issuing.current = null;
      setBusyId(null);
    }
  }

  return (
    <Card className={styles.actions}>
      <h3 className={styles.studentsTitle}>{ar.transfer.students}</h3>
      {students.isPending && <Shimmer rows={2} label={ar.feedback.loading} />}
      {students.isError && (
        <FailureView
          message={errorMessage(students.error)}
          onRetry={() => void students.refetch()}
        />
      )}
      {students.data?.length === 0 && <p className={styles.meta}>{ar.transfer.none}</p>}
      {students.data?.map((student) => (
        <div key={student.id} className={styles.studentRow}>
          <span>
            {student.fullName}
            {student.status === 'INACTIVE' && (
              <span className={styles.muted}> · {ar.transfer.inactive}</span>
            )}
          </span>
          <button
            type="button"
            className={styles.textButton}
            aria-label={ar.transfer.issueFor(student.fullName)}
            disabled={busyId !== null}
            aria-busy={busyId === student.id}
            onClick={() => void issue(student)}
          >
            {ar.transfer.issue}
          </button>
        </div>
      ))}
      <p className={styles.note}>{ar.transfer.note}</p>
      {shown && (
        <TransferCodeSheet
          studentName={shown.name}
          transfer={shown.transfer}
          onClose={() => setShown(undefined)}
        />
      )}
    </Card>
  );
}
