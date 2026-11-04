# quran-data

Builds and verifies `dist/mushaf-v1.json`, the Madani (Hafs, 604 pages) dataset used by the API
and the apps. The Quran text is never edited by hand: it is taken verbatim from the sources below,
cross-checked between two independent sources, and the build refuses to write anything if any
check fails.

```
pnpm --filter quran-data build   # sources/ → dist/mushaf-v1.json + .sha256 + TANZIL-NOTICE.txt
pnpm --filter quran-data test    # fixture tests; real-data tests run when dist/mushaf-v1.json exists
```

The build prints `OK 114 surahs, 6236 ayahs, 604 pages` on success. On failure it prints every
issue (`CODE message`) and exits with code 1. The output is deterministic: rebuilding from the same
sources gives a byte-identical file and the same sha256 (`shasum -a 256 -c mushaf-v1.json.sha256`
inside `dist/`).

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
| `surah_number`, `is_centered`   | not used                                                                                                    |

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
`WORD_INDEX_SEQUENCE` (1..wordCount per ayah), `TEXT_MISMATCH` (the letter skeleton of the QUL
words of each ayah equals the skeleton of the Tanzil ayah, see `normalize.ts`), `JUZ_START`.

`normalize` is only for comparing sources. Besides stripping marks, it folds a combining hamza
(U+0654/U+0655) into a letter (ya/alef maqsura → ئ, waw → ؤ, after another letter → ء, on tatweel
→ dropped), because QPC writes ئ as ya + kasra + hamza below in 15 ayahs and Tanzil writes one ء
as a hamza mark in 2:72. With that rule, all 6236 ayahs match. It is never applied to stored or displayed text.
Note that `ayahs[].textUthmani` (Tanzil encoding) and `words[].text` (KFGQPC Hafs encoding) use
different Unicode conventions for the same Uthmani script, so render each with a matching font.
