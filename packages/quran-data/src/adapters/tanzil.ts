/**
 * Tanzil adapter: `quran-uthmani.xml` (ayah text) and `quran-data.xml` (metadata).
 * Column mapping is documented in the package README.
 */

export interface TanzilAyah {
  surah: number;
  ayah: number;
  /** The `text` attribute, verbatim (the separate `bismillah` attribute is not part of it). */
  text: string;
}

export interface TanzilText {
  ayahs: TanzilAyah[];
  /** Body of the copyright comment block, verbatim; it must accompany derived files. */
  notice: string;
}

export interface TanzilMetadata {
  suras: { number: number; nameAr: string; ayahCount: number }[];
  juzStarts: { juz: number; surah: number; ayah: number }[];
  pageStarts: { page: number; surah: number; ayah: number }[];
}

const ENTITIES: Record<string, string> = {
  amp: '&',
  lt: '<',
  gt: '>',
  quot: '"',
  apos: "'",
};

function decode(value: string): string {
  return value.replace(/&([^;\s]*);?/g, (match, name: string) => {
    const decoded = ENTITIES[name];
    if (decoded === undefined || !match.endsWith(';')) {
      throw new Error(`Unsupported XML entity "${match}"`);
    }
    return decoded;
  });
}

interface Element {
  name: string;
  attrs: Map<string, string>;
}

/** Yields start tags and end tags (named "/x"), skipping comments and the XML prolog. */
function* elements(xml: string): Generator<Element> {
  const body = xml.replace(/<!--[\s\S]*?-->/g, '').replace(/<\?[\s\S]*?\?>/g, '');
  const tag = /<(\/?)([A-Za-z_][\w.-]*)((?:\s+[\w:.-]+\s*=\s*"[^"]*")*)\s*\/?>/g;
  for (const m of body.matchAll(tag)) {
    const [, closing = '', name = '', rawAttrs = ''] = m;
    const attrs = new Map<string, string>();
    for (const a of rawAttrs.matchAll(/([\w:.-]+)\s*=\s*"([^"]*)"/g)) {
      attrs.set(a[1] ?? '', decode(a[2] ?? ''));
    }
    yield { name: closing ? `/${name}` : name, attrs };
  }
}

function intAttr(el: Element, attr: string): number {
  const raw = el.attrs.get(attr);
  if (raw === undefined || !/^\d+$/.test(raw)) {
    throw new Error(`<${el.name}> has a missing or non-integer "${attr}" attribute: ${raw}`);
  }
  return Number(raw);
}

function strAttr(el: Element, attr: string): string {
  const raw = el.attrs.get(attr);
  if (raw === undefined) throw new Error(`<${el.name}> is missing the "${attr}" attribute`);
  return raw;
}

export function parseTanzilText(xml: string): TanzilText {
  const ayahs: TanzilAyah[] = [];
  let surah: number | null = null;
  for (const el of elements(xml)) {
    if (el.name === 'sura') surah = intAttr(el, 'index');
    else if (el.name === '/sura') surah = null;
    else if (el.name === 'aya') {
      if (surah === null) throw new Error('<aya> found outside a <sura>');
      ayahs.push({ surah, ayah: intAttr(el, 'index'), text: strAttr(el, 'text') });
    }
  }
  const comment = /<!--([\s\S]*?)-->/.exec(xml);
  return { ayahs, notice: (comment?.[1] ?? '').trim() };
}

export function parseTanzilMetadata(xml: string): TanzilMetadata {
  const meta: TanzilMetadata = { suras: [], juzStarts: [], pageStarts: [] };
  for (const el of elements(xml)) {
    if (el.name === 'sura') {
      meta.suras.push({
        number: intAttr(el, 'index'),
        nameAr: strAttr(el, 'name'),
        ayahCount: intAttr(el, 'ayas'),
      });
    } else if (el.name === 'juz') {
      meta.juzStarts.push({
        juz: intAttr(el, 'index'),
        surah: intAttr(el, 'sura'),
        ayah: intAttr(el, 'aya'),
      });
    } else if (el.name === 'page') {
      meta.pageStarts.push({
        page: intAttr(el, 'index'),
        surah: intAttr(el, 'sura'),
        ayah: intAttr(el, 'aya'),
      });
    }
  }
  return meta;
}
