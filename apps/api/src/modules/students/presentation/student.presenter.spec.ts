import {
  createdStudentResponseSchema,
  replayedStudentResponseSchema,
  studentDetailSchema,
  studentHistoryViewSchema,
} from 'contracts';
import { FixedClock } from '../../../../test/support/fixed-clock';
import { Student } from '../domain/student';
import { presentCreatedStudent, presentStudentView } from './student.presenter';

const clock = new FixedClock(new Date('2026-11-04T10:00:00Z'));
const circle = { id: '019a4f00-0000-7000-8000-000000000001', mosqueId: 'm-1', isActive: true };

describe('presentStudentView', () => {
  const student = Student.create({ fullName: 'Omar', gender: 'FEMALE', circle }, clock);

  it("marks the full detail as view 'current'", () => {
    const body = presentStudentView({
      scope: 'current',
      student,
      guardians: [
        { accountId: 'a-1', phone: '+963944000001', fullName: null, addedAt: clock.now() },
      ],
    });
    expect(body).toMatchObject({
      view: 'current',
      id: student.id,
      gender: 'FEMALE',
      guardians: [{ name: null }],
    });
    expect(studentDetailSchema.parse(body)).toEqual(body);
  });

  it("marks the history view as view 'history', without placement or guardians", () => {
    const body = presentStudentView({ scope: 'history', student });
    expect(body).toEqual({ view: 'history', id: student.id, fullName: 'Omar', status: 'ACTIVE' });
    expect(studentHistoryViewSchema.parse(body)).toEqual(body);
  });
});

describe('presentCreatedStudent', () => {
  const student = Student.create({ fullName: 'Omar', gender: 'FEMALE', circle }, clock);

  it("marks a new student 'replayed: false' with each guardian's outcome", () => {
    const body = presentCreatedStudent({
      created: true,
      student,
      invites: [{ phone: '+963944000001' }, { phone: '+963944000002', inviteWithheld: true }],
    });
    expect(body).toMatchObject({
      replayed: false,
      invites: [{ phone: '+963944000001' }, { phone: '+963944000002', inviteWithheld: true }],
    });
    expect(createdStudentResponseSchema.parse(body)).toEqual(body);
  });

  it("marks a replay 'replayed: true' and lists only the guardian numbers", () => {
    const body = presentCreatedStudent({
      created: false,
      student,
      guardianPhones: ['+963944000001', '+963944000002'],
    });
    expect(body).toEqual({
      replayed: true,
      student: expect.objectContaining({ id: student.id }),
      invites: [{ phone: '+963944000001' }, { phone: '+963944000002' }],
    });
    expect(replayedStudentResponseSchema.parse(body)).toEqual(body);
  });
});
