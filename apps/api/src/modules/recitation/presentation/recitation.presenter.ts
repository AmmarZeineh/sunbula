import type { RecitationPage } from '../application/list-recitations.use-case';
import type { RecitationView } from '../application/recitation-view';
import type { RecitationContentInput } from '../domain/recitation';
import type { RecitationDto, RecitationPageDto } from './recitations.dto';

export function presentRecitation({ recitation, pages }: RecitationView): RecitationDto {
  const props = recitation.toProps();
  return {
    id: props.id,
    studentId: props.studentId,
    circleId: props.circleId,
    mosqueId: props.mosqueId,
    sessionId: props.sessionId,
    from: props.range.from,
    to: props.range.to,
    grade: props.grade,
    note: props.note,
    mistakes: props.mistakes,
    pages,
    recordedBy: props.recordedBy,
    recordedAt: props.recordedAt.toISOString(),
    updatedAt: props.updatedAt.toISOString(),
  };
}

export function presentRecitationPage(page: RecitationPage): RecitationPageDto {
  return { items: page.items.map(presentRecitation), nextCursor: page.nextCursor };
}

/** The request body's content fields as the domain takes them. */
export function contentOf(body: {
  from: { surah: number; ayah: number };
  to: { surah: number; ayah: number };
  grade: RecitationContentInput['grade'];
  note?: string | undefined;
  mistakes: RecitationContentInput['mistakes'];
}): RecitationContentInput {
  return {
    range: { from: body.from, to: body.to },
    grade: body.grade,
    note: body.note ?? null,
    mistakes: body.mistakes,
  };
}
