# quran-data

Builds and verifies `dist/mushaf-v1.json`, the Madani (Hafs, 604 pages) dataset used by the API
and the apps. The Quran text is never edited by hand: it is taken verbatim from the sources below,
cross-checked between two independent sources, and the build refuses to write anything if any
check fails.

```
pnpm --filter quran-data build   # sources/ → dist/mushaf-v1.json + .sha256 + TANZIL-NOTICE.txt + HAFIZ-REVIEW.md
pnpm --filter quran-data test    # fixture tests; real-data tests run when dist/mushaf-v1.json exists
```

The build prints `OK 114 surahs, 6236 ayahs, 604 pages` on success. On failure it prints every
issue (`CODE message`) and exits with code 1. The output is deterministic: rebuilding from the same
sources gives a byte-identical file and the same sha256 (`shasum -a 256 -c mushaf-v1.json.sha256`
inside `dist/`).

## Mobile export

```
pnpm --filter quran-data export:mobile   # dist/mushaf-v1.json + sources/qul/mushaf-layout-v1.db → dist/mushaf-pages-v1.json + .sha256
```

`src/export-mobile.ts` lays the verified dataset out page by page for the app
(`apps/mobile/tool/sync_mushaf.sh` copies it to `apps/mobile/assets/mushaf/`). It never re-derives
text: it checks `dist/mushaf-v1.json` against its sha256, runs `validate` on it again (with the
Tanzil juz and page starts), and copies each word's `text`, `glyph`, page and line verbatim. The
layout adds each line's `line_type`, `is_centered` and, on `surah_name` lines, `surah_number`. It
fails, writing nothing, unless there are 604 pages, 114 surahs, 6236 ayahs and 77432 words, every
page's lines are 1..n, every word is on an `ayah` line and every `ayah` line has words.

```
{"version", "surahs":[{number, nameAr, ayahCount, startPage}], "ayahs":[{surah, ayah, page}],
 "pages":[{page, lines:[{line, type, centered, surah?, words:[[surah, ayah, wordIndex, glyph, text]]}]}]}
```

`ayahs[].page` and `surahs[].startPage` are the page of the first word of the ayah (of ayah 1). In
this print the `surah_name` line of 21 surahs (e.g. 80) ends the page before that one.

## Obtaining the sources

`sources/` is gitignored. Place the files exactly at these paths:

| Path                               | Source                                                                                                                                                                                                              | Required |
| ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------- |
| `sources/tanzil/quran-uthmani.xml` | Tanzil "Uthmani" text, XML, default options (no pause marks, no sajdah/rub-el-hizb signs): `https://tanzil.net/pub/download/index.php?quranType=uthmani&outType=xml&agree=true` (from https://tanzil.net/download/) | yes      |
| `sources/tanzil/quran-data.xml`    | Tanzil metadata: `https://tanzil.net/res/text/metadata/quran-data.xml`                                                                                                                                              | yes      |
| `sources/qul/mushaf-layout-v1.db`  | QUL "KFGQPC V1 layout (1405H print)" (downloaded as `qpc-v1-15-lines.db`), **Download sqlite**: https://qul.tarteel.ai/resources/mushaf-layout/15 (login required)                                                  | yes      |
| `sources/qul/words-text.db`        | QUL "KFGQPC Hafs script - Word by word" (downloaded as `qpc-hafs-word-by-word.db`), **Download sqlite**: https://qul.tarteel.ai/resources/quran-script/312 (login required)                                         | yes      |
| `sources/qul/words-glyph-v1.json`  | QUL "QPC V1 Glyphs - Word by Word" (downloaded as `qpc-v1-glyph-codes-wbw.json`), **Download json**: https://qul.tarteel.ai/resources/quran-script/57 (login required). Without it `glyph` is omitted               | no       |

QUL downloads may arrive zipped or with other file names: unzip and rename to the paths above.

## Column mapping

### Tanzil `quran-uthmani.xml`

| XML                          | `MushafDataset`                                                  |
| ---------------------------- | ---------------------------------------------------------------- |
| `<sura index>`               | `ayahs[].surah`                                                  |
| `<aya index>`                | `ayahs[].ayah`                                                   |
| `<aya text>`                 | `ayahs[].textUthmani`, verbatim                                  |
| `<aya bismillah>`            | not used (the basmala before a surah is not part of ayah 1)      |
| order of `<aya>` in the file | `ayahs[].globalIndex` (1..6236)                                  |
| leading `<!-- ... -->` block | copied verbatim to `dist/TANZIL-NOTICE.txt` (required by Tanzil) |

### Tanzil `quran-data.xml`

| XML                             | `MushafDataset` / check                                                              |
| ------------------------------- | ------------------------------------------------------------------------------------ |
| `<suras><sura index name ayas>` | `surahs[].number`, `surahs[].nameAr`, `surahs[].ayahCount`                           |
| `<juzs><juz index sura aya>`    | `ayahs[].juz` (juz n covers ayahs from its start to the next one); `JUZ_START` check |
| `<pages><page index sura aya>`  | `PAGE_START` check: the first word of each QUL page must be word 1 of this ayah      |

### QUL layout database, table `pages` (one row per line of a page)

The file also has a table `info` (`Quran Complex V1 ( 1405 print )`, 604 pages, 15 lines per
page, font `v1`), which is not used. Empty cells are stored as `''` (not `NULL`) on
`surah_name` and `basmallah` lines; the reader treats both as null.

| Column                          | Use                                                                                                         |
| ------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| `page_number`                   | `words[].page`, `pages[].page`                                                                              |
| `line_number`                   | `words[].line`; distinct line numbers per page → `pages[].lineCount`                                        |
| `line_type`                     | `ayah` lines place words; `surah_name` and `basmallah` lines hold no words; any other value fails the build |
| `first_word_id`, `last_word_id` | inclusive range of word ids (`words.id`) on an `ayah` line                                                  |
| `surah_number`, `is_centered`   | not used by the build; the mobile export copies them to each line (`surah`, `centered`)                     |

### QUL word-by-word text database, table `words(id, location, surah, ayah, word, text)`

| Column          | Use                                                                                 |
| --------------- | ----------------------------------------------------------------------------------- |
| `id`            | global word id (1..83668), joined with the layout's word ranges and with the glyphs |
| `location`      | `surah:ayah:word`; must equal the three separate columns                            |
| `surah`, `ayah` | `words[].surah`, `words[].ayah`                                                     |
| `word`          | position in the ayah, counting the ayah-end marker; must equal the word's order     |
| `text`          | `words[].text`, verbatim                                                            |

### QUL glyph JSON (`words-glyph-v1.json`)

An object keyed by location (`"1:1:1"`), each value
`{ "id": 1, "surah": "1", "ayah": "1", "word": "1", "location": "1:1:1", "text": "ﭑ" }`
(`surah`/`ayah`/`word` are numeric strings). `text` → `words[].glyph` (a code point of the QPC V1
font of that word's page). The glyph entry must have the same `id`, surah and ayah as the text word.

### Ayah-end markers and other signs

The last QUL word of every ayah is its ayah-end marker (Arabic-Indic digits equal to the ayah
number). Markers are checked and then dropped; the remaining words are numbered
`wordIndex = 1..n` per ayah, and `ayahs[].wordCount = n`. Rub-el-hizb (`۞ `) and sajdah (` ۩`)
signs are not separate words in QUL: they are part of the text of the first/last word of the
ayah and are kept verbatim.

## Checks (`validate`)

`SURAH_COUNT`, `AYAH_COUNT_MISMATCH` (against `CANONICAL_AYAH_COUNTS`, the Kufan count),
`GLOBAL_INDEX_SEQUENCE`, `PAGE_SEQUENCE` (1..604 contiguous, each with ≥ 1 word), `PAGE_START`
(Tanzil page starts), `WORD_ORDER` (mushaf text order and page/line order agree),
`WORD_INDEX_SEQUENCE` (1..wordCount per ayah), `DIACRITIC_MISMATCH` (see below), `TEXT_MISMATCH` (the letter skeleton of the QUL
words of each ayah equals the skeleton of the Tanzil ayah, see `normalize.ts`), `JUZ_START`.

### `DIACRITIC_MISMATCH`: diacritics cross-checked between Tanzil and QPC

After the letter check passes, each ayah is compared again at the diacritic level
(`src/diacritics.ts`). Both texts are rewritten into one form, and then compared code point by
code point. The only rules are pairs that are two encodings of the same mark, plus signs that
only QPC carries. No vowel mark is ever dropped. Occurrences are counts in the real sources:

| Rule                                                                                                                          | Side   | Count                           |
| ----------------------------------------------------------------------------------------------------------------------------- | ------ | ------------------------------- |
| QPC sukun U+06E1 → U+0652 (Tanzil sukun)                                                                                      | QPC    | 37148                           |
| QPC round sukun U+0652 (silent letter) → U+06DF (Tanzil silent-letter zero)                                                   | QPC    | 3988                            |
| QPC open tanween U+0657 / U+065E / U+0656 (and Unicode U+08F0–U+08F2) → U+064B / U+064C / U+064D                              | QPC    | 2901 / 1807 / 1935              |
| ya / waw + hamza below U+0655 → ئ / ؤ                                                                                         | QPC    | 13 / 1                          |
| tatweel + hamza above + fatha + alef ≡ alef-hamza + madda (أٓ)                                                                | both   | 277 (Tanzil `ـَٔا` vs QPC `أٓ`) |
| hamza mark U+0654 on superscript alef → ء (2:72)                                                                              | Tanzil | 1                               |
| iqlab: tanween + small meem → vowel + small meem                                                                              | Tanzil | 338                             |
| ishmam sign U+06EB → U+06EC (12:11)                                                                                           | Tanzil | 1                               |
| removed: pause marks U+06D6–U+06DB, rub-el-hizb U+06DE, sajdah U+06E9, sajdah overline U+06E4, sakta U+06DC when not on a sad | QPC    | (not in Tanzil's default text)  |
| removed: spaces and tatweel; ى ≡ ي (dotless final ya)                                                                         | both   | 34 / 3682                       |

The `ـَٔا` ≡ `أٓ` rule is an **orthographic-convention rule** (accepted by controller ruling,
2026-11-04): the two sources spell the same hamza + long alef differently in 277 words (272
ayahs), and QPC's spelling is shipped.

**Pinned exceptions** (`src/diacritic-exceptions.ts`): QPC is authoritative (KFGQPC's own text of
the 1405H print, rendered glyph-for-glyph). Two words differ between the sources (17:7 word 12,
52:37 word 7) and ship QPC's text. Each entry pins the exact Tanzil and QPC code points. A
mismatch is suppressed only when both words equal the pins exactly and the rest of the ayah
matches; otherwise the build fails (`DIACRITIC_MISMATCH`, or `DIACRITIC_EXCEPTION_STALE` when a
pin no longer matches a source).

**Hafiz sign-off:** the build also writes `HAFIZ-REVIEW.md` (deterministic). It lists the pinned
exceptions and every word touched by the `ـَٔا` ≡ `أٓ` rule, with page and line. **Release of the
dataset is blocked until a hafiz has signed off that file against the printed mushaf.**

QPC-only details are **not** cross-checked by a second source: the open vs closed tanween shape,
the `أٓ` vs `ـَٔا` spelling, pause marks, and the sajdah overline.

`normalize` is only for comparing sources. Besides stripping marks, it folds a combining hamza
(U+0654/U+0655) into a letter (ya/alef maqsura → ئ, waw → ؤ, after another letter → ء, on tatweel
→ dropped), because QPC writes ئ as ya + kasra + hamza below in 15 ayahs and Tanzil writes one ء
as a hamza mark in 2:72. With that rule, all 6236 ayahs match. It is never applied to stored or displayed text.
Note that `ayahs[].textUthmani` (Tanzil encoding) and `words[].text` (KFGQPC Hafs encoding) use
different Unicode conventions for the same Uthmani script, so render each with a matching font.
