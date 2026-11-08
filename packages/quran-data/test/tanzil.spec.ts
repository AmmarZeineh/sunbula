import { parseTanzilMetadata, parseTanzilText } from '../src/adapters/tanzil';

const TEXT_XML = `<?xml version="1.0" encoding="utf-8" ?>
<!--
#  Sample Notice
#  License: test
-->
<quran>
	<sura index="1" name="الأولى">
		<aya index="1" text="قَالَ ٱلْمُعَلِّمُ" />
		<aya index="2" text="كَتَبَ &amp; قَرَأَ" />
	</sura>
	<sura index="2" name="الثانية">
		<aya index="1" text="سَمِعَ ٱلنَّاسُ" bismillah="بِسْمِ" />
	</sura>
</quran>`;

const META_XML = `<?xml version="1.0" encoding="utf-8" ?>
<quran type="metadata" version="1.0">
	<suras alias="chapters">
		<sura index="1" ayas="2" start="0" name="الأولى" tname="A" ename="A" type="Meccan" order="1" rukus="1" />
		<sura index="2" ayas="1" start="2" name="الثانية" tname="B" ename="B" type="Meccan" order="2" rukus="1" />
	</suras>
	<juzs alias="parts">
		<juz index="1" sura="1" aya="1" />
		<juz index="2" sura="2" aya="1" />
	</juzs>
	<pages>
		<page index="1" sura="1" aya="1" />
		<page index="2" sura="1" aya="2" />
	</pages>
</quran>`;

describe('parseTanzilText', () => {
  const parsed = parseTanzilText(TEXT_XML);

  it('reads every ayah verbatim, without the bismillah attribute', () => {
    expect(parsed.ayahs).toEqual([
      { surah: 1, ayah: 1, text: 'قَالَ ٱلْمُعَلِّمُ' },
      { surah: 1, ayah: 2, text: 'كَتَبَ & قَرَأَ' },
      { surah: 2, ayah: 1, text: 'سَمِعَ ٱلنَّاسُ' },
    ]);
  });

  it('extracts the copyright notice block verbatim', () => {
    expect(parsed.notice).toBe('#  Sample Notice\n#  License: test');
  });

  it('rejects unknown entities', () => {
    expect(() => parseTanzilText(TEXT_XML.replace('&amp;', '&nbsp;'))).toThrow(/entity/);
  });

  it('rejects an aya outside a sura', () => {
    expect(() => parseTanzilText('<quran><aya index="1" text="x" /></quran>')).toThrow(/outside/);
  });
});

describe('parseTanzilMetadata', () => {
  const meta = parseTanzilMetadata(META_XML);

  it('reads surah numbers, names and ayah counts', () => {
    expect(meta.suras).toEqual([
      { number: 1, nameAr: 'الأولى', ayahCount: 2 },
      { number: 2, nameAr: 'الثانية', ayahCount: 1 },
    ]);
  });

  it('reads juz and page starts', () => {
    expect(meta.juzStarts).toEqual([
      { juz: 1, surah: 1, ayah: 1 },
      { juz: 2, surah: 2, ayah: 1 },
    ]);
    expect(meta.pageStarts).toEqual([
      { page: 1, surah: 1, ayah: 1 },
      { page: 2, surah: 1, ayah: 2 },
    ]);
  });
});
