import { FixedClock } from '../../../../test/support/fixed-clock';
import { InMemoryDashboardRead } from '../../../../test/support/dashboard-fakes';
import { sharedMushafIndex } from '../../../../test/support/mushaf';
import type { AccessPolicy } from '../../../shared/application/access-policy';
import { DomainError } from '../../../shared/domain/domain-error';
import type { AyahRange } from '../../quran';
import { MosqueOverviewQuery } from './mosque-overview.query';
import { NeedsAttentionQuery } from './needs-attention.query';

const MOSQUE = 'mosque-1';
const OTHER_MOSQUE = 'mosque-2';
const MANAGER = { accountId: 'manager' };
const NABA: AyahRange = { from: { surah: 78, ayah: 1 }, to: { surah: 78, ayah: 40 } };
const FATIHA: AyahRange = { from: { surah: 1, ayah: 1 }, to: { surah: 1, ayah: 7 } };
const LONG_AGO = new Date('2026-01-01T08:00:00Z');

function setup(now = '2026-11-20T09:00:00Z') {
  const mushaf = sharedMushafIndex();
  const read = new InMemoryDashboardRead();
  const clock = new FixedClock(new Date(now));
  const access = {
    assertManagerOf: jest.fn(async (actor: { accountId: string }, mosqueId: string) => {
      if (actor.accountId !== MANAGER.accountId || mosqueId !== MOSQUE) {
        throw new DomainError('NOT_ALLOWED', 'Not allowed', 'forbidden');
      }
    }),
  } as unknown as AccessPolicy;
  read.circles.push({
    id: 'circle-a',
    mosqueId: MOSQUE,
    name: 'حلقة أ',
    teacherPhone: '+963944000001',
    teacherName: 'بلال حداد',
    scheduleDays: [],
    createdAt: LONG_AGO,
  });
  const student = (
    id: string,
    fullName: string,
    startedAt = LONG_AGO,
    earlier: { mosqueId: string; startedAt: Date; endedAt: Date }[] = [],
  ) =>
    read.students.push({
      id,
      fullName,
      mosqueId: MOSQUE,
      circleId: 'circle-a',
      circleName: 'حلقة أ',
      enrollments: [...earlier, { mosqueId: MOSQUE, startedAt, endedAt: null }],
    });
  const recite = (
    studentId: string,
    recordedAt: string,
    range: AyahRange = NABA,
    grade: 'GOOD' | 'REPEAT' = 'GOOD',
    mosqueId = MOSQUE,
  ) =>
    read.recitations.push({
      mosqueId,
      circleId: 'circle-a',
      studentId,
      range,
      grade,
      recordedAt: new Date(recordedAt),
    });
  return {
    mushaf,
    read,
    clock,
    student,
    recite,
    overview: new MosqueOverviewQuery(access, read, mushaf, clock),
    attention: new NeedsAttentionQuery(access, read, clock),
  };
}

describe('MosqueOverviewQuery', () => {
  it('refuses anyone but the manager of the mosque', async () => {
    const { overview } = setup();
    await expect(overview.execute({ accountId: 'teacher' }, MOSQUE)).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
    });
  });

  it('attendanceRate is null when there are no records', async () => {
    const { overview } = setup();
    const result = await overview.execute(MANAGER, MOSQUE);
    expect(result).toEqual({
      month: '2026-11',
      circles: [
        {
          circleId: 'circle-a',
          name: 'حلقة أ',
          teacherName: 'بلال حداد',
          teacherPhone: '+963944000001',
          studentCount: 0,
          attendanceRate: null,
          pagesRecited: 0,
        },
      ],
    });
  });

  it('defaults to the current Damascus month', async () => {
    // 2026-11-30T22:00Z is 2026-12-01 01:00 in Damascus.
    const { overview } = setup('2026-11-30T22:00:00Z');
    expect((await overview.execute(MANAGER, MOSQUE)).month).toBe('2026-12');
  });

  it('attendanceRate is (PRESENT + LATE) / all records of the month', async () => {
    const { overview, read } = setup();
    const record = (date: string, status: 'PRESENT' | 'ABSENT' | 'LATE' | 'EXCUSED') =>
      read.attendance.push({
        mosqueId: MOSQUE,
        circleId: 'circle-a',
        studentId: 's',
        date,
        status,
      });
    record('2026-11-01', 'PRESENT');
    record('2026-11-02', 'LATE');
    record('2026-11-03', 'ABSENT');
    record('2026-11-30', 'EXCUSED');
    record('2026-10-31', 'ABSENT');
    record('2026-12-01', 'ABSENT');
    const [circle] = (await overview.execute(MANAGER, MOSQUE, '2026-11')).circles;
    expect(circle?.attendanceRate).toBe(0.5);
  });

  it('month boundary uses Damascus time: recitation at 2026-10-31T22:30Z counts for November', async () => {
    const { overview, recite, mushaf } = setup();
    recite('s1', '2026-10-31T22:30:00Z');
    recite('s2', '2026-10-31T20:30:00Z'); // 23:30 on Oct 31 in Damascus
    const [november] = (await overview.execute(MANAGER, MOSQUE, '2026-11')).circles;
    const [october] = (await overview.execute(MANAGER, MOSQUE, '2026-10')).circles;
    expect(november?.pagesRecited).toBe(mushaf.pagesOf(NABA).length);
    expect(october?.pagesRecited).toBe(mushaf.pagesOf(NABA).length);
  });

  it('pagesRecited counts distinct (student, page) pairs of passing recitations', async () => {
    const { overview, recite, student, mushaf } = setup();
    student('s1', 'أحمد');
    student('s2', 'بلال');
    recite('s1', '2026-11-05T08:00:00Z', NABA);
    recite('s1', '2026-11-06T08:00:00Z', NABA);
    recite('s2', '2026-11-06T08:00:00Z', NABA);
    recite('s2', '2026-11-07T08:00:00Z', FATIHA, 'REPEAT');
    recite('s2', '2026-11-07T08:00:00Z', FATIHA, 'GOOD', OTHER_MOSQUE);
    const [circle] = (await overview.execute(MANAGER, MOSQUE, '2026-11')).circles;
    expect(circle?.pagesRecited).toBe(2 * mushaf.pagesOf(NABA).length);
    expect(circle?.studentCount).toBe(2);
  });

  it('rejects a malformed month', async () => {
    const { overview } = setup();
    await expect(overview.execute(MANAGER, MOSQUE, '2026-13')).rejects.toMatchObject({
      code: 'INVALID_DATE',
    });
  });
});

describe('NeedsAttentionQuery', () => {
  it('student enrolled 5 days ago with no recitation is not flagged', async () => {
    const { attention, student } = setup();
    student('s1', 'أحمد', new Date('2026-11-15T08:00:00Z'));
    expect((await attention.execute(MANAGER, MOSQUE)).studentsWithoutRecitation).toEqual([]);
  });

  it('a move between circles 5 days ago does not restart the 14 days', async () => {
    const { attention, student } = setup();
    const moved = new Date('2026-11-15T08:00:00Z');
    student('s1', 'أحمد', moved, [{ mosqueId: MOSQUE, startedAt: LONG_AGO, endedAt: moved }]);
    // A transfer in 5 days ago does restart it: the student is new to this mosque.
    student('s2', 'بلال', moved, [{ mosqueId: OTHER_MOSQUE, startedAt: LONG_AGO, endedAt: moved }]);
    const flagged = (await attention.execute(MANAGER, MOSQUE)).studentsWithoutRecitation;
    expect(flagged.map((s) => s.studentId)).toEqual(['s1']);
  });

  it('student whose last recitation was 15 days ago is flagged', async () => {
    const { attention, student, recite } = setup();
    student('s1', 'أحمد');
    recite('s1', '2026-11-05T08:00:00Z');
    expect((await attention.execute(MANAGER, MOSQUE)).studentsWithoutRecitation).toEqual([
      {
        studentId: 's1',
        name: 'أحمد',
        circleName: 'حلقة أ',
        lastRecitationAt: new Date('2026-11-05T08:00:00Z'),
      },
    ]);
  });

  it('counts only recitations made in this mosque, any grade', async () => {
    const { attention, student, recite } = setup();
    student('s1', 'أحمد');
    student('s2', 'بلال');
    recite('s1', '2026-11-19T08:00:00Z', NABA, 'GOOD', OTHER_MOSQUE);
    recite('s2', '2026-11-19T08:00:00Z', NABA, 'REPEAT');
    const flagged = (await attention.execute(MANAGER, MOSQUE)).studentsWithoutRecitation;
    expect(flagged.map((s) => s.studentId)).toEqual(['s1']);
  });

  it('sorts students without recitation by last recitation (never first), then name', async () => {
    const { attention, student, recite } = setup();
    student('s1', 'جميل');
    student('s2', 'باسل');
    student('s3', 'أحمد');
    student('s4', 'تامر');
    recite('s1', '2026-10-01T08:00:00Z');
    recite('s4', '2026-09-01T08:00:00Z');
    const flagged = (await attention.execute(MANAGER, MOSQUE)).studentsWithoutRecitation;
    expect(flagged.map((s) => s.studentId)).toEqual(['s3', 's2', 's4', 's1']);
  });

  it('3 absences in 30 days flagged, 2 not', async () => {
    const { attention, student, read } = setup();
    student('s1', 'أحمد');
    student('s2', 'بلال');
    student('s3', 'تامر');
    const absent = (studentId: string, date: string, mosqueId = MOSQUE) =>
      read.attendance.push({ mosqueId, circleId: 'circle-a', studentId, date, status: 'ABSENT' });
    for (const date of ['2026-10-22', '2026-11-01', '2026-11-20']) absent('s1', date);
    for (const date of ['2026-10-21', '2026-11-01', '2026-11-20']) absent('s2', date);
    for (const date of ['2026-11-01', '2026-11-02']) absent('s3', date);
    absent('s3', '2026-11-03', OTHER_MOSQUE);
    for (const date of ['2026-11-04', '2026-11-05', '2026-11-06', '2026-11-07']) absent('s2', date);
    const result = await attention.execute(MANAGER, MOSQUE);
    expect(result.frequentAbsences).toEqual([
      { studentId: 's2', name: 'بلال', circleName: 'حلقة أ', absences: 6 },
      { studentId: 's1', name: 'أحمد', circleName: 'حلقة أ', absences: 3 },
    ]);
  });

  it('circle scheduled yesterday with no session is flagged; today is not', async () => {
    const { attention, read } = setup();
    // Today 2026-11-20 is a Friday (5); yesterday a Thursday (4).
    read.circles.push({
      id: 'circle-b',
      mosqueId: MOSQUE,
      name: 'حلقة ب',
      teacherPhone: '+963944000002',
      teacherName: null,
      scheduleDays: [4, 5],
      createdAt: new Date('2026-11-14T08:00:00Z'),
    });
    read.circles.push({
      id: 'circle-c',
      mosqueId: MOSQUE,
      name: 'حلقة ج',
      teacherPhone: '+963944000003',
      teacherName: null,
      scheduleDays: [4],
      createdAt: LONG_AGO,
    });
    read.sessions.push({ circleId: 'circle-b', date: '2026-11-18' });
    expect((await attention.execute(MANAGER, MOSQUE)).missedSessions).toEqual([
      { circleId: 'circle-b', name: 'حلقة ب', date: '2026-11-19' },
      { circleId: 'circle-c', name: 'حلقة ج', date: '2026-11-19' },
    ]);
    read.sessions.push({ circleId: 'circle-b', date: '2026-11-19' });
    read.sessions.push({ circleId: 'circle-c', date: '2026-11-19' });
    expect((await attention.execute(MANAGER, MOSQUE)).missedSessions).toEqual([]);
  });

  it('refuses anyone but the manager of the mosque', async () => {
    const { attention } = setup();
    await expect(attention.execute(MANAGER, OTHER_MOSQUE)).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
    });
  });
});
