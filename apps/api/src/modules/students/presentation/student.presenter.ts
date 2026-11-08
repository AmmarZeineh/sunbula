import type { IssuedInvite, WithheldInvite } from '../../identity';
import type { CreatedStudent } from '../application/create-student.use-case';
import type { InviteOutcome } from '../application/guardian-invite';
import type { StudentDetail, StudentView } from '../application/get-student.use-case';
import type { Student } from '../domain/student';
import type { IssuedInviteDto } from '../../../shared/presentation/invite.dto';
import type {
  AddGuardianResponseDto,
  CreatedStudentResponseDto,
  ReissuedGuardianInviteDto,
  ReplayedStudentResponseDto,
  StudentDetailDto,
  StudentDto,
  StudentHistoryViewDto,
} from './students.dto';

export function presentStudent(student: Student): StudentDto {
  return {
    id: student.id,
    fullName: student.fullName,
    gender: student.gender,
    status: student.status,
    currentCircleId: student.currentCircleId,
    currentMosqueId: student.currentMosqueId,
    createdAt: student.createdAt.toISOString(),
  };
}

/** The history view carries no placement and no guardians (see studentHistoryViewSchema). */
export function presentStudentView(view: StudentView): StudentDetailDto | StudentHistoryViewDto {
  if (view.scope === 'history') {
    return {
      view: 'history',
      id: view.student.id,
      fullName: view.student.fullName,
      status: view.student.status,
    };
  }
  return presentStudentDetail(view);
}

export function presentStudentDetail(detail: StudentDetail): StudentDetailDto {
  return {
    ...presentStudent(detail.student),
    view: 'current',
    guardians: detail.guardians.map((g) => ({
      accountId: g.accountId,
      phone: g.phone,
      name: g.fullName,
      addedAt: g.addedAt.toISOString(),
    })),
  };
}

export function presentInvite(invite: IssuedInvite): IssuedInviteDto {
  return {
    code: invite.code,
    expiresAt: invite.expiresAt.toISOString(),
    whatsappUrl: invite.whatsappUrl,
    message: invite.message,
  };
}

/**
 * A new student (`replayed: false`; `invite` is omitted entirely, not null, when no invite was
 * issued), or a replay (`replayed: true`) listing only the guardian numbers.
 */
export function presentCreatedStudent(
  result: CreatedStudent,
): CreatedStudentResponseDto | ReplayedStudentResponseDto {
  const student = presentStudent(result.student);
  if (!result.created) {
    return {
      replayed: true,
      student,
      invites: result.guardianPhones.map((phone) => ({ phone })),
    };
  }
  return {
    replayed: false,
    student,
    invites: result.invites.map((g) => ({ phone: g.phone, ...presentOutcome(g) })),
  };
}

export function presentAddedGuardian(result: InviteOutcome): AddGuardianResponseDto {
  return presentOutcome(result);
}

/** Explicit reissue: the invite, or `{ inviteWithheld: true }`. */
export function presentReissuedInvite(
  result: IssuedInvite | WithheldInvite,
): ReissuedGuardianInviteDto {
  return 'inviteWithheld' in result ? { inviteWithheld: true } : presentInvite(result);
}

/** `invite` / `inviteWithheld` are omitted entirely (not null) when not set. */
function presentOutcome(result: InviteOutcome): AddGuardianResponseDto {
  if (result.invite) return { invite: presentInvite(result.invite) };
  if (result.inviteWithheld) return { inviteWithheld: true };
  return {};
}
