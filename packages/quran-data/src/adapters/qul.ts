/**
 * QUL adapter: mushaf layout database (`pages` table) + word-by-word script databases
 * (`words` table), as documented at https://qul.tarteel.ai/resources/mushaf-layout/15/docs.
 * Column mapping is documented in the package README.
 */
import { DatabaseSync } from 'node:sqlite';
import type { MushafPage, MushafWord } from '../model';

export interface QulLayoutLine {
  pageNumber: number;
  lineNumber: number;
  lineType: string;
  firstWordId: number | null;
  lastWordId: number | null;
  surahNumber: number | null;
}

export interface QulWord {
  /** Global word id; referenced by `first_word_id`/`last_word_id` of the layout. */
  wordIndex: number;
  wordKey: string;
  surah: number;
  ayah: number;
  text: string;
}

export interface QulMapped {
  words: MushafWord[];
  pages: MushafPage[];
}

const LINE_TYPES = new Set(['ayah', 'surah_name', 'basmallah']);

type Row = Record<string, unknown>;

function readTable(path: string, table: string, columns: string[], orderBy: string): Row[] {
  const db = new DatabaseSync(path, { readOnly: true });
  try {
    const present = new Set(
      (db.prepare(`PRAGMA table_info(${table})`).all() as Row[]).map((c) => String(c.name)),
    );
    const missing = columns.filter((c) => !present.has(c));
    if (missing.length > 0) {
      throw new Error(`${path}: table "${table}" lacks column(s) ${missing.join(', ')}`);
    }
    return db.prepare(`SELECT ${columns.join(', ')} FROM ${table} ORDER BY ${orderBy}`).all();
  } finally {
    db.close();
  }
}

function int(row: Row, column: string): number {
  const v = row[column];
  const n = typeof v === 'bigint' ? Number(v) : v;
  if (typeof n !== 'number' || !Number.isInteger(n)) {
    throw new Error(`Expected an integer in column ${column}, got ${String(v)}`);
  }
  return n;
}

function intOrNull(row: Row, column: string): number | null {
  return row[column] === null ? null : int(row, column);
}

function str(row: Row, column: string): string {
  const v = row[column];
  if (typeof v !== 'string') throw new Error(`Expected text in column ${column}, got ${String(v)}`);
  return v;
}

export function readQulLayout(path: string): QulLayoutLine[] {
  const columns = [
    'page_number',
    'line_number',
    'line_type',
    'first_word_id',
    'last_word_id',
    'surah_number',
  ];
  return readTable(path, 'pages', columns, 'page_number, line_number').map((r) => ({
    pageNumber: int(r, 'page_number'),
    lineNumber: int(r, 'line_number'),
    lineType: str(r, 'line_type'),
    firstWordId: intOrNull(r, 'first_word_id'),
    lastWordId: intOrNull(r, 'last_word_id'),
    surahNumber: intOrNull(r, 'surah_number'),
  }));
}

export function readQulWords(path: string): QulWord[] {
  const columns = ['word_index', 'word_key', 'surah', 'ayah', 'text'];
  return readTable(path, 'words', columns, 'word_index').map((r) => ({
    wordIndex: int(r, 'word_index'),
    wordKey: str(r, 'word_key'),
    surah: int(r, 'surah'),
    ayah: int(r, 'ayah'),
    text: str(r, 'text'),
  }));
}

/** Ayah number written by an ayah-end marker word (Arabic-Indic digits), or null for a real word. */
function markerNumber(text: string): number | null {
  const digits = [...text.trim()];
  if (digits.length === 0) return null;
  let n = 0;
  for (const ch of digits) {
    const d = (ch.codePointAt(0) ?? 0) - 0x0660;
    if (d < 0 || d > 9) return null;
    n = n * 10 + d;
  }
  return n;
}

const loc = (w: QulWord) => `${w.surah}:${w.ayah} (word id ${w.wordIndex})`;

/**
 * Places every QUL word on its page and line, numbers words 1..n inside each ayah, and drops
 * ayah-end markers. Throws on any inconsistency rather than guessing.
 */
export function mapQulWords(
  layout: QulLayoutLine[],
  textWords: QulWord[],
  glyphWords?: QulWord[],
): QulMapped {
  const byId = new Map(textWords.map((w) => [w.wordIndex, w]));
  const glyphById = glyphWords && new Map(glyphWords.map((w) => [w.wordIndex, w]));
  const placement = new Map<number, { page: number; line: number }>();
  const linesPerPage = new Map<number, Set<number>>();

  for (const l of layout) {
    if (!LINE_TYPES.has(l.lineType)) {
      throw new Error(`Unknown line type "${l.lineType}" on page ${l.pageNumber}`);
    }
    const lines = linesPerPage.get(l.pageNumber) ?? new Set<number>();
    lines.add(l.lineNumber);
    linesPerPage.set(l.pageNumber, lines);
    if (l.lineType !== 'ayah') continue;
    if (l.firstWordId === null || l.lastWordId === null || l.firstWordId > l.lastWordId) {
      throw new Error(`Ayah line ${l.pageNumber}/${l.lineNumber} has an invalid word range`);
    }
    for (let id = l.firstWordId; id <= l.lastWordId; id++) {
      if (!byId.has(id)) {
        throw new Error(`Line ${l.pageNumber}/${l.lineNumber} references unknown word id ${id}`);
      }
      if (placement.has(id)) throw new Error(`Word id ${id} is placed twice`);
      placement.set(id, { page: l.pageNumber, line: l.lineNumber });
    }
  }

  const sorted = [...textWords].sort((a, b) => a.wordIndex - b.wordIndex);
  const words: MushafWord[] = [];
  let position = 0;
  for (const [i, w] of sorted.entries()) {
    const where = placement.get(w.wordIndex);
    if (!where) throw new Error(`Word ${loc(w)} is not placed on any line`);
    const next = sorted[i + 1];
    const lastOfAyah = !next || next.surah !== w.surah || next.ayah !== w.ayah;
    position++;
    const keyParts = w.wordKey.split(':').map(Number);
    if (
      keyParts[0] !== w.surah ||
      keyParts[1] !== w.ayah ||
      (keyParts.length === 3 && keyParts[2] !== position)
    ) {
      throw new Error(`Word ${loc(w)} has word key ${w.wordKey}, expected position ${position}`);
    }
    const marker = markerNumber(w.text);
    if (lastOfAyah) {
      if (marker !== w.ayah) {
        throw new Error(`Ayah ${w.surah}:${w.ayah} does not end with its ayah-end marker`);
      }
      position = 0;
      continue;
    }
    if (marker !== null) throw new Error(`Unexpected ayah-end marker inside ${loc(w)}`);
    const word: MushafWord = {
      surah: w.surah,
      ayah: w.ayah,
      wordIndex: position,
      page: where.page,
      line: where.line,
      text: w.text,
    };
    if (glyphById) {
      const g = glyphById.get(w.wordIndex);
      if (!g || g.surah !== w.surah || g.ayah !== w.ayah) {
        throw new Error(`The glyph source disagrees on the location of word ${loc(w)}`);
      }
      word.glyph = g.text;
    }
    words.push(word);
  }

  const pages = [...linesPerPage.entries()]
    .sort(([a], [b]) => a - b)
    .map(([page, lines]) => ({ page, lineCount: lines.size }));
  return { words, pages };
}
