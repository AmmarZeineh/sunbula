# Mushaf renderer check (input for the hafiz review)

This is NOT a sign-off. It lists what was checked by machine and by eye, and
what a hafiz still has to compare against a printed Madani mushaf.

## What was checked, and how

- Unit and widget tests (`test/features/mushaf/presentation/`): each page has
  15 line slots (pages 1 and 2 are centered); the words on every drawn line
  equal the data's line, in reading order from the right, in both renderers;
  justified lines span the page width; word taps report their `WordRef`;
  marked words show their mistake color; the header shows the first surah of
  the page and the page number; basmallah lines appear only where the data
  has them (page 582 yes; page 1 and At-Tawbah, page 187, no).
- Goldens (recorded on Linux in Docker, `tool/update_goldens.sh`), pages 1 and
  582, both renderers, text scale 1.0 and 1.3, 320 wide, 560 high. Page 582
  carries two marks: a forgotten word (line 4, second word) and a diacritics
  word (line 7, first word).
- Visual review of the 1.0 goldens by the builder (below).

## Golden files for page 582

- Glyph-exact (QPC page font): `apps/mobile/test/goldens/mushaf_p582_glyph_1.0.png` (and `_1.3`)
- Fallback (Uthmanic HAFS): `apps/mobile/test/goldens/mushaf_p582_fallback_1.0.png` (and `_1.3`)

## Page 582: lines to compare with the printed page

First and last word are in reading order (first = rightmost). Compare each
line break with a printed Madani mushaf, page 582.

| Line | Type | First word | Last word |
|---|---|---|---|
| 1 | surah name | - | - |
| 2 | basmallah | - | - |
| 3 | ayah | عَمَّ | مُخۡتَلِفُونَ |
| 4 | ayah | كـَلَّا | مِهَٰدٗا |
| 5 | ayah | وَٱلۡجِبَالَ | سُبَاتٗا |
| 6 | ayah | وَجَعَلۡنَا | وَبَنَيۡنَا |
| 7 | ayah | فَوۡقَكُمۡ | وَأَنزَلۡنَا |
| 8 | ayah | مِنَ | وَجَنَّٰتٍ |
| 9 | ayah | أَلۡفَافًا | ٱلصُّورِ |
| 10 | ayah | فَتَأۡتُونَ | وَسُيِّرَتِ |
| 11 | ayah | ٱلۡجِبَالُ | لِّلطَّٰغِينَ |
| 12 | ayah | مَـَٔابٗا | شَرَابًا |
| 13 | ayah | إِلَّا | كَانُواْ |
| 14 | ayah | لَا | شَيۡءٍ |
| 15 | ayah | أَحۡصَيۡنَٰهُ | عَذَابًا |

## Visual observations (builder, 1.0 goldens)

- Glyph page 582: the words are connected and shaped, no tofu boxes, no
  overflow stripes; the 13 ayah lines are justified edge to edge; the ayah
  ends are gold ornament circles with the number inside, readable. The
  surah-name pill and the basmallah sit in lines 1 and 2. The forgot mark
  (red tint and underline) and the diacritics mark (amber) show on their words.
- Glyph page 1: the 7 ayah lines are centered, as on the printed page, with
  the surah-name pill above and the block vertically centered in the frame.
- Fallback page 1: ayah ends show the digit inside the ornament circle for
  ayahs 1 to 7, readable.
- Fallback page 582: the ayah ends show an ornament circle, but the number
  inside is very small and hard to read at the golden's resolution
  (320 x 560 px), including the multi-digit numbers (10 to 30); it could not
  be confirmed by eye that every number is correct. The fallback lines break
  at the same words as the glyph page, but spacing is looser than the glyph
  page since HAFS words are narrower.
- Not checked by eye: the 1.3 text scale goldens beyond the layout tests (the
  mushaf text ignores the text scale; only the header grows).

## Open items

- Hafiz comparison against the printed page 582 (and the other pages) is
  pending.
- Font licence is pending before any release; the mushaf fonts are test-only
  (see `assets/mushaf/fonts/`).
- The juz number is not shown in the page header yet. The repository has
  the juz data now (from the Tanzil-validated dataset).
- Juz boundaries for the hafiz to confirm: in the dataset, juz 4 starts at
  3:93, juz 7 at 5:82, juz 11 at 9:93 and juz 26 at 46:1, each part way down
  its page (62, 121, 201, 502). Some printed Madani copies start juz 4 at
  3:92 instead. The student record's juz arches count each of those pages
  toward the juz starting on it, which gives the printed start pages.
- The fallback ayah-end numbers on multi-digit ayahs are small (see above).
