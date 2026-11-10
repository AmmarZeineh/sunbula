/**
 * QUL adapter: mushaf layout database (`pages` table), word-by-word text database (`words` table)
 * and word-by-word glyph JSON, matching the real QUL exports (see README).
 * Column mapping is documented in the package README.
 */
import { DatabaseSync } from 'node:sqlite';
import type { MushafPage, MushafWord } from '../model';

export interface QulLayoutLine {
  pageNumber: number;
  lineNumber: number;
  lineType: string;
  isCentered: boolean;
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

/**
 * An ayah-end marker (the ornament holding the ayah's number) where the print puts it: after the
 * ayah's last word, on the same line or opening the next one.
 */
export interface QulAyahEnd {
  surah: number;
  ayah: number;
  page: number;
  line: number;
  /** Its code point in the QPC V1 font of its page; only with a glyph source. */
  glyph?: string;
}

export interface QulMapped {
  words: MushafWord[];
  pages: MushafPage[];
  /** One per ayah, in mushaf order. */
  ayahEnds: QulAyahEnd[];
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

/** Empty cells are stored as NULL or as '' (the real V1 layout uses '' on non-ayah lines). */
function intOrNull(row: Row, column: string): number | null {
  const v = row[column];
  return v === null || v === '' ? null : int(row, column);
}

function bool(row: Row, column: string): boolean {
  const n = int(row, column);
  if (n !== 0 && n !== 1) throw new Error(`Expected 0 or 1 in column ${column}, got ${n}`);
  return n === 1;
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
    'is_centered',
    'first_word_id',
    'last_word_id',
    'surah_number',
  ];
  return readTable(path, 'pages', columns, 'page_number, line_number').map((r) => ({
    pageNumber: int(r, 'page_number'),
    lineNumber: int(r, 'line_number'),
    lineType: str(r, 'line_type'),
    isCentered: bool(r, 'is_centered'),
    firstWordId: intOrNull(r, 'first_word_id'),
    lastWordId: intOrNull(r, 'last_word_id'),
    surahNumber: intOrNull(r, 'surah_number'),
  }));
}

/** Checks that `location` is `surah:ayah:word` and agrees with the separate columns. */
function toQulWord(
  id: number,
  location: string,
  surah: number,
  ayah: number,
  word: number,
  text: string,
): QulWord {
  if (location !== `${surah}:${ayah}:${word}`) {
    throw new Error(`Word id ${id} has location ${location} but columns ${surah}:${ayah}:${word}`);
  }
  return { wordIndex: id, wordKey: location, surah, ayah, text };
}

/** Word-by-word script as a QUL sqlite export: table `words(id, location, surah, ayah, word, text)`. */
export function readQulWords(path: string): QulWord[] {
  const columns = ['id', 'location', 'surah', 'ayah', 'word', 'text'];
  return readTable(path, 'words', columns, 'id').map((r) =>
    toQulWord(
      int(r, 'id'),
      str(r, 'location'),
      int(r, 'surah'),
      int(r, 'ayah'),
      int(r, 'word'),
      str(r, 'text'),
    ),
  );
}

/**
 * Word-by-word script as a QUL JSON export: an object keyed by location, each value
 * `{ id, surah, ayah, word, location, text }` (surah/ayah/word are numeric strings).
 */
export function parseQulWordsJson(json: string): QulWord[] {
  const data: unknown = JSON.parse(json);
  if (typeof data !== 'object' || data === null || Array.isArray(data)) {
    throw new Error('QUL word JSON must be an object keyed by location');
  }
  const words = Object.entries(data as Record<string, unknown>).map(([key, value]) => {
    const r = value as Row;
    const num = (column: string) => {
      const v = r[column];
      const n = typeof v === 'string' && /^\d+$/.test(v) ? Number(v) : v;
      if (typeof n !== 'number' || !Number.isInteger(n)) {
        throw new Error(`QUL word ${key}: expected an integer ${column}, got ${String(v)}`);
      }
      return n;
    };
    const location = str(r, 'location');
    if (location !== key) throw new Error(`QUL word ${key} has location ${location}`);
    return toQulWord(num('id'), location, num('surah'), num('ayah'), num('word'), str(r, 'text'));
  });
  return words.sort((a, b) => a.wordIndex - b.wordIndex);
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
 * Places every QUL word on its page and line, numbers words 1..n inside each ayah, and keeps
 * ayah-end markers apart from the words (see [QulAyahEnd]). Throws on any inconsistency rather
 * than guessing.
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
  const ayahEnds: QulAyahEnd[] = [];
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
      const end: QulAyahEnd = { surah: w.surah, ayah: w.ayah, page: where.page, line: where.line };
      if (glyphById) {
        const g = glyphById.get(w.wordIndex);
        if (!g || g.surah !== w.surah || g.ayah !== w.ayah || g.wordKey !== w.wordKey) {
          throw new Error(`The glyph source disagrees on the ayah-end marker of ${loc(w)}`);
        }
        end.glyph = g.text;
      }
      ayahEnds.push(end);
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
      if (!g || g.surah !== w.surah || g.ayah !== w.ayah || g.wordKey !== w.wordKey) {
        throw new Error(`The glyph source disagrees on the location of word ${loc(w)}`);
      }
      word.glyph = g.text;
    }
    words.push(word);
  }

  const pages = [...linesPerPage.entries()]
    .sort(([a], [b]) => a - b)
    .map(([page, lines]) => ({ page, lineCount: lines.size }));
  return { words, pages, ayahEnds };
}
