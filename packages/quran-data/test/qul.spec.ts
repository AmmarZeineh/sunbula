import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { DatabaseSync } from 'node:sqlite';
import {
  mapQulWords,
  parseQulWordsJson,
  readQulLayout,
  readQulWords,
  type QulLayoutLine,
  type QulWord,
} from '../src/adapters/qul';

const textWords: QulWord[] = [
  { wordIndex: 1, wordKey: '1:1:1', surah: 1, ayah: 1, text: 'قَالَ' },
  { wordIndex: 2, wordKey: '1:1:2', surah: 1, ayah: 1, text: 'ٱلۡمُعَلِّمُ' },
  { wordIndex: 3, wordKey: '1:1:3', surah: 1, ayah: 1, text: '١' },
  { wordIndex: 4, wordKey: '1:2:1', surah: 1, ayah: 2, text: 'كَتَبَ' },
  { wordIndex: 5, wordKey: '1:2:2', surah: 1, ayah: 2, text: 'ٱلطَّالِبُ' },
  { wordIndex: 6, wordKey: '1:2:3', surah: 1, ayah: 2, text: '٢' },
];

const glyphWords: QulWord[] = textWords.map((w) => ({
  ...w,
  text: String.fromCodePoint(0xfb51 + w.wordIndex),
}));

const line = (
  pageNumber: number,
  lineNumber: number,
  lineType: string,
  firstWordId: number | null,
  lastWordId: number | null,
  surahNumber: number | null = null,
  isCentered = false,
): QulLayoutLine => ({
  pageNumber,
  lineNumber,
  lineType,
  isCentered,
  firstWordId,
  lastWordId,
  surahNumber,
});

const layout: QulLayoutLine[] = [
  line(1, 1, 'surah_name', null, null, 1),
  line(1, 2, 'basmallah', null, null),
  line(1, 3, 'ayah', 1, 4),
  line(2, 1, 'ayah', 5, 6),
];

describe('mapQulWords', () => {
  it('assigns page and line, numbers words per ayah and drops ayah-end markers', () => {
    const { words } = mapQulWords(layout, textWords);
    expect(words).toEqual([
      { surah: 1, ayah: 1, wordIndex: 1, page: 1, line: 3, text: 'قَالَ' },
      { surah: 1, ayah: 1, wordIndex: 2, page: 1, line: 3, text: 'ٱلۡمُعَلِّمُ' },
      { surah: 1, ayah: 2, wordIndex: 1, page: 1, line: 3, text: 'كَتَبَ' },
      { surah: 1, ayah: 2, wordIndex: 2, page: 2, line: 1, text: 'ٱلطَّالِبُ' },
    ]);
  });

  it('counts every layout line of a page', () => {
    expect(mapQulWords(layout, textWords).pages).toEqual([
      { page: 1, lineCount: 3 },
      { page: 2, lineCount: 1 },
    ]);
  });

  it('attaches the glyph of the same word id', () => {
    const { words } = mapQulWords(layout, textWords, glyphWords);
    expect(words[0]).toMatchObject({ text: 'قَالَ', glyph: String.fromCodePoint(0xfb52) });
  });

  it('rejects a word not covered by any line', () => {
    const partial = layout.slice(0, 3);
    expect(() => mapQulWords(partial, textWords)).toThrow(/not placed/);
  });

  it('keeps each ayah-end marker apart, where it is printed, with its glyph', () => {
    expect(mapQulWords(layout, textWords, glyphWords).ayahEnds).toEqual([
      { surah: 1, ayah: 1, page: 1, line: 3, glyph: String.fromCodePoint(0xfb54) },
      { surah: 1, ayah: 2, page: 2, line: 1, glyph: String.fromCodePoint(0xfb57) },
    ]);
    expect(mapQulWords(layout, textWords).ayahEnds[0]).not.toHaveProperty('glyph');
  });

  it('rejects a glyph source that disagrees on an ayah-end marker', () => {
    const wrong = glyphWords.map((w) => (w.wordIndex === 3 ? { ...w, wordKey: '1:1:9' } : w));
    expect(() => mapQulWords(layout, textWords, wrong)).toThrow(/ayah-end marker of 1:1/);
  });

  it('rejects a word covered by two lines', () => {
    const overlapping = [...layout.slice(0, 3), line(2, 1, 'ayah', 4, 6)];
    expect(() => mapQulWords(overlapping, textWords)).toThrow(/twice/);
  });

  it('rejects a line pointing at an unknown word', () => {
    expect(() => mapQulWords([...layout, line(2, 2, 'ayah', 7, 7)], textWords)).toThrow(
      /unknown word/,
    );
  });

  it('rejects an ayah-end marker whose number differs from the ayah', () => {
    const wrong = textWords.map((w) => (w.wordIndex === 6 ? { ...w, text: '٣' } : w));
    expect(() => mapQulWords(layout, wrong)).toThrow(/marker/);
  });

  it('rejects an ayah without an ayah-end marker', () => {
    const noMarker = textWords.filter((w) => w.wordIndex !== 3);
    const lines = [line(1, 3, 'ayah', 1, 2), line(2, 1, 'ayah', 4, 6)];
    expect(() => mapQulWords(lines, noMarker)).toThrow(/marker/);
  });

  it('rejects a word key whose position disagrees with its order', () => {
    const wrong = textWords.map((w) => (w.wordIndex === 2 ? { ...w, wordKey: '1:1:5' } : w));
    expect(() => mapQulWords(layout, wrong)).toThrow(/word key/);
  });

  it('rejects an unknown line type', () => {
    expect(() => mapQulWords([line(1, 1, 'footer', null, null), ...layout], textWords)).toThrow(
      /line type/,
    );
  });

  it('rejects a glyph source that disagrees on the word position', () => {
    const shifted = glyphWords.map((w) => (w.wordIndex === 4 ? { ...w, wordKey: '1:2:2' } : w));
    expect(() => mapQulWords(layout, textWords, shifted)).toThrow(/glyph/);
  });

  it('rejects a glyph source that disagrees on the word location', () => {
    const shifted = glyphWords.map((w) => (w.wordIndex === 4 ? { ...w, ayah: 1 } : w));
    expect(() => mapQulWords(layout, textWords, shifted)).toThrow(/glyph/);
  });
});

describe('QUL sqlite readers (schema of the real exports)', () => {
  let dir: string;
  beforeAll(() => {
    dir = mkdtempSync(join(tmpdir(), 'qul-'));
    const layoutDb = new DatabaseSync(join(dir, 'layout.db'));
    layoutDb.exec(`CREATE TABLE pages (page_number INTEGER, line_number INTEGER, line_type TEXT,
      is_centered INTEGER, first_word_id INTEGER, last_word_id INTEGER, surah_number INTEGER)`);
    const insertLine = layoutDb.prepare('INSERT INTO pages VALUES (?, ?, ?, ?, ?, ?, ?)');
    insertLine.run(1, 2, 'ayah', 0, 1, 3, '');
    insertLine.run(1, 1, 'surah_name', 1, '', '', 1);
    layoutDb.close();
    const wordsDb = new DatabaseSync(join(dir, 'words.db'));
    wordsDb.exec(
      'CREATE TABLE words (id INTEGER, location TEXT, surah INTEGER, ayah INTEGER, word INTEGER, text TEXT)',
    );
    const insertWord = wordsDb.prepare('INSERT INTO words VALUES (?, ?, ?, ?, ?, ?)');
    insertWord.run(2, '1:1:2', 1, 1, 2, 'ٱلۡمُعَلِّمُ');
    insertWord.run(1, '1:1:1', 1, 1, 1, 'قَالَ');
    wordsDb.close();
  });
  afterAll(() => rmSync(dir, { recursive: true, force: true }));

  it('reads layout lines ordered by page and line, treating empty cells as null', () => {
    expect(readQulLayout(join(dir, 'layout.db'))).toEqual([
      line(1, 1, 'surah_name', null, null, 1, true),
      line(1, 2, 'ayah', 1, 3),
    ]);
  });

  it('rejects an is_centered value other than 0 or 1', () => {
    const odd = new DatabaseSync(join(dir, 'odd.db'));
    odd.exec(`CREATE TABLE pages (page_number INTEGER, line_number INTEGER, line_type TEXT,
      is_centered INTEGER, first_word_id INTEGER, last_word_id INTEGER, surah_number INTEGER)`);
    odd.prepare('INSERT INTO pages VALUES (?, ?, ?, ?, ?, ?, ?)').run(1, 1, 'ayah', 2, 1, 3, '');
    odd.close();
    expect(() => readQulLayout(join(dir, 'odd.db'))).toThrow(/is_centered/);
  });

  it('reads words ordered by word index', () => {
    expect(readQulWords(join(dir, 'words.db'))).toEqual([
      { wordIndex: 1, wordKey: '1:1:1', surah: 1, ayah: 1, text: 'قَالَ' },
      { wordIndex: 2, wordKey: '1:1:2', surah: 1, ayah: 1, text: 'ٱلۡمُعَلِّمُ' },
    ]);
  });

  it('fails clearly when a documented column is missing', () => {
    const bad = new DatabaseSync(join(dir, 'bad.db'));
    bad.exec('CREATE TABLE words (id INTEGER, text TEXT)');
    bad.close();
    expect(() => readQulWords(join(dir, 'bad.db'))).toThrow(/location/);
  });
});

describe('parseQulWordsJson', () => {
  const entry = (id: number, location: string, text: string) => {
    const [surah, ayah, word] = location.split(':');
    return { id, surah, ayah, word, location, text };
  };

  it('reads words keyed by location, ordered by id', () => {
    const json = JSON.stringify({
      '1:1:2': entry(2, '1:1:2', 'ﭒ'),
      '1:1:1': entry(1, '1:1:1', 'ﭑ'),
    });
    expect(parseQulWordsJson(json)).toEqual([
      { wordIndex: 1, wordKey: '1:1:1', surah: 1, ayah: 1, text: 'ﭑ' },
      { wordIndex: 2, wordKey: '1:1:2', surah: 1, ayah: 1, text: 'ﭒ' },
    ]);
  });

  it('rejects an entry whose key and location differ', () => {
    const json = JSON.stringify({ '1:1:2': entry(1, '1:1:1', 'ﭑ') });
    expect(() => parseQulWordsJson(json)).toThrow(/location/);
  });

  it('rejects an entry whose columns disagree with its location', () => {
    const json = JSON.stringify({ '1:1:1': { ...entry(1, '1:1:1', 'ﭑ'), ayah: '2' } });
    expect(() => parseQulWordsJson(json)).toThrow(/columns/);
  });
});
