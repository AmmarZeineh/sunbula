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
| `sources/qul/mushaf-layout-v1.db`  | QUL "KFGQPC V1 layout (1405H print)", **Download sqlite**: https://qul.tarteel.ai/resources/mushaf-layout/15 (login required)                                                                                       | yes      |
| `sources/qul/words-text.db`        | QUL "KFGQPC Hafs script - Word by word", **Download sqlite**: https://qul.tarteel.ai/resources/quran-script/312 (login required)                                                                                    | yes      |
| `sources/qul/words-glyph-v1.db`    | QUL "QPC V1 Glyphs - Word by Word", **Download sqlite**: https://qul.tarteel.ai/resources/quran-script/57 (login required). Only if the glyph licence allows it (see `LICENSES.md`); without it `glyph` is omitted  | no       |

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

| Column                          | Use                                                                                                         |
| ------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| `page_number`                   | `words[].page`, `pages[].page`                                                                              |
| `line_number`                   | `words[].line`; distinct line numbers per page → `pages[].lineCount`                                        |
| `line_type`                     | `ayah` lines place words; `surah_name` and `basmallah` lines hold no words; any other value fails the build |
| `first_word_id`, `last_word_id` | inclusive range of word ids (`words.word_index`) on an `ayah` line                                          |
| `surah_number`, `is_centered`   | not used                                                                                                    |

### QUL word-by-word script databases, table `words`

| Column          | Use                                                                                         |
| --------------- | ------------------------------------------------------------------------------------------- |
| `word_index`    | global word id, joined with the layout's word ranges and between the text and glyph scripts |
| `surah`, `ayah` | `words[].surah`, `words[].ayah`                                                             |
| `word_key`      | `surah:ayah:position`; the position must equal the word's order inside its ayah             |
| `text`          | `words[].text` (text script) or `words[].glyph` (glyph script)                              |

The last QUL word of every ayah is its ayah-end marker (Arabic-Indic digits equal to the ayah
number). Markers are checked and then dropped; the remaining words are numbered
`wordIndex = 1..n` per ayah, and `ayahs[].wordCount = n`.

This mapping follows QUL's published documentation
(https://qul.tarteel.ai/resources/mushaf-layout/15/docs). The adapters check every documented
column and fail with a clear message if the downloaded files differ.

## Checks (`validate`)

`SURAH_COUNT`, `AYAH_COUNT_MISMATCH` (against `CANONICAL_AYAH_COUNTS`, the Kufan count),
`GLOBAL_INDEX_SEQUENCE`, `PAGE_SEQUENCE` (1..604 contiguous, each with ≥ 1 word), `PAGE_START`
(Tanzil page starts), `WORD_ORDER` (mushaf text order and page/line order agree),
`WORD_INDEX_SEQUENCE` (1..wordCount per ayah), `TEXT_MISMATCH` (the letter skeleton of the QUL
words of each ayah equals the skeleton of the Tanzil ayah, see `normalize.ts`), `JUZ_START`.

`normalize` is only for comparing sources. It is never applied to stored or displayed text.
Note that `ayahs[].textUthmani` (Tanzil encoding) and `words[].text` (KFGQPC Hafs encoding) use
different Unicode conventions for the same Uthmani script, so render each with a matching font.
