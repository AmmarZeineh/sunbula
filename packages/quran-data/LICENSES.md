# Sources and licences

> **Release status:** release of the dataset is blocked until a hafiz has signed off
> `HAFIZ-REVIEW.md` (2 pinned Tanzil/QPC differences, 277 words under the hamza-alef convention),
> and until KFGQPC permission for the QUL layout, text and glyphs is confirmed (see below).

This file records what each source page says, as read on the download date. Nothing here is a
legal interpretation. Where a source states no licence, that is written down as **unclear**.

## Tanzil Quran text (Uthmani) — `sources/tanzil/quran-uthmani.xml`

- URL: `https://tanzil.net/pub/download/index.php?quranType=uthmani&outType=xml&agree=true`
  (download page https://tanzil.net/download/; licence page https://tanzil.net/docs/text_license)
- Downloaded: 2026-11-04. sha256 `203f0f1bf3158b1e5be4ab9f8f6870e570aab6d9a626fe6192a70b75d4afe0fd`
- Notice in the file (verbatim, also copied by the build to `dist/TANZIL-NOTICE.txt`):

```
# PLEASE DO NOT REMOVE OR CHANGE THIS COPYRIGHT BLOCK
#====================================================================
#
#  Tanzil Quran Text (Uthmani, Version 1.1)
#  Copyright (C) 2007-2026 Tanzil Project
#  License: Creative Commons Attribution 3.0
#
#  This copy of the Quran text is carefully produced, highly
#  verified and continuously monitored by a group of specialists
#  at Tanzil Project.
#
#  TERMS OF USE:
#
#  - Permission is granted to copy and distribute verbatim copies
#    of this text, but CHANGING IT IS NOT ALLOWED.
#
#  - This Quran text can be used in any website or application,
#    provided that its source (Tanzil Project) is clearly indicated,
#    and a link is made to tanzil.net to enable users to keep
#    track of changes.
#
#  - This copyright notice shall be included in all verbatim copies
#    of the text, and shall be reproduced appropriately in all files
#    derived from or containing substantial portion of this text.
#
#  Please check updates at: http://tanzil.net/updates/
#
#====================================================================
```

- Obligations for this project, as stated above: use the text verbatim (the build never changes
  it), credit Tanzil Project with a link to tanzil.net in the apps, and ship the notice with
  derived files (`dist/TANZIL-NOTICE.txt` sits next to `dist/mushaf-v1.json`).

## Tanzil metadata — `sources/tanzil/quran-data.xml`

- URL: https://tanzil.net/res/text/metadata/quran-data.xml
- Downloaded: 2026-11-04. sha256 `8867c1d88191472adec9db694b3cd9f135b1a2ef580574d32cf888dcb22c5c7a`
- The root element states `copyright="(C) 2008-2009 Tanzil.info" license="cc-by"`. No licence
  version is given in the file.

## QUL data (Tarteel) — `sources/qul/`

- KFGQPC V1 layout (1405H print): https://qul.tarteel.ai/resources/mushaf-layout/15
- KFGQPC Hafs script - Word by word: https://qul.tarteel.ai/resources/quran-script/312
- QPC V1 Glyphs - Word by Word: https://qul.tarteel.ai/resources/quran-script/57
- Downloaded by the project owner (QUL login required) on 2026-11-04:
  - `mushaf-layout-v1.db` (original name `qpc-v1-15-lines.db`), sha256
    `54e5cf604da95f9e65db3fb9dce0c75c17d197e41543ba846ed49264f9c0442a`
  - `words-text.db` (original name `qpc-hafs-word-by-word.db`), sha256
    `e1cf266ed47a56e58100c08f69499f635f84c97233318cc53daf17200fb9048e`
  - `words-glyph-v1.json` (original name `qpc-v1-glyph-codes-wbw.json`), sha256
    `b303f4107d2145acd04942c082a2286d14f3f7a962795347414e5e13ebcaab67`
- The "Licence" tab of each of these three resources says, verbatim: "We don’t have copyright
  information for this resource."
- QUL FAQ (https://qul.tarteel.ai/faq), verbatim: "Yes, you can use QUL data in commercial
  projects. However, please review the licensing terms for each resource. Some data may have
  restrictions or require attribution, while others are freely available for commercial use." and
  "The resources available on QUL vary in their copyright status. Some are in the public domain,
  while others may be subject to specific licenses. We recommend reviewing the licensing
  information provided by each resource’s author before use."
- Licence status: **unclear**. No licence is stated for these resources.

## KFGQPC fonts (QPC V1 page fonts, used to render `glyph`)

- QUL font page: https://qul.tarteel.ai/resources/font/238 (fonts served from
  `static-cdn.tarteel.ai/qul/fonts/quran_fonts/v1-optimized/`)
- The "Licence" tab says, verbatim: "We don’t have copyright information for this resource."
- Licence status: **unclear**. QUL lists no copyright information for the layout, the word
  scripts, the glyph codes or the font.
- Project decision (owner, 2026-11-04): `glyph` is included (glyph-exact rendering).
  **Permission from the King Fahd Glorious Quran Printing Complex (KFGQPC) should be confirmed
  before public launch.** To drop `glyph`, remove `sources/qul/words-glyph-v1.json` and rebuild.
