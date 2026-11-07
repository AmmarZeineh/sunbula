import type { IssuedInvite } from '../../identity';
import type { CreatedStudent } from '../application/create-student.use-case';
import type { StudentView } from '../application/get-student.use-case';
import type { Student } from '../domain/student';
import type {
  AddGuardianResponseDto,
  CreateStudentResponseDto,
  GuardianInviteDto,
  StudentDetailDto,
  StudentDto,
  StudentHistoryViewDto,
} from './students.dto';

export function presentStudent(student: Student): StudentDto {
  return {
    id: student.id,
    fullName: student.fullName,
    status: student.status,
    currentCircleId: student.currentCircleId,
    currentMosqueId: student.currentMosqueId,
    createdAt: student.createdAt.toISOString(),
  };
}

/** The history view carries no placement and no guardians (see studentHistoryViewSchema). */
export function presentStudentView(view: StudentView): StudentDetailDto | StudentHistoryViewDto {
  if (view.scope === 'history') {
    return { id: view.student.id, fullName: view.student.fullName, status: view.student.status };
  }
  return {
    ...presentStudent(view.student),
    guardians: view.guardians.map((g) => ({
      accountId: g.accountId,
      phone: g.phone,
      addedAt: g.addedAt.toISOString(),
    })),
  };
}

export function presentInvite(invite: IssuedInvite): GuardianInviteDto {
  return {
    code: invite.code,
    expiresAt: invite.expiresAt.toISOString(),
    whatsappUrl: invite.whatsappUrl,
    message: invite.message,
  };
}

/** `invite` is omitted entirely (not null) when no invite was issued. */
export function presentCreatedStudent(result: CreatedStudent): CreateStudentResponseDto {
  return {
    student: presentStudent(result.student),
    invites: result.invites.map((g) =>
      g.invite ? { phone: g.phone, invite: presentInvite(g.invite) } : { phone: g.phone },
    ),
  };
}

export function presentAddedGuardian(result: { invite?: IssuedInvite }): AddGuardianResponseDto {
  return result.invite ? { invite: presentInvite(result.invite) } : {};
}
