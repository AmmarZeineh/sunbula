import { describeDifference, qpcDiacriticForm, tanzilDiacriticForm } from '../src/diacritics';

/** Builds a string from code points so every mark in a fixture is explicit. */
const cp = (...points: number[]) => String.fromCodePoint(...points);
const same = (tanzil: string, qpc: string) =>
  expect(qpcDiacriticForm(qpc)).toBe(tanzilDiacriticForm(tanzil));
const differ = (tanzil: string, qpc: string) =>
  expect(qpcDiacriticForm(qpc)).not.toBe(tanzilDiacriticForm(tanzil));

const BA = 0x0628;
const LAM = 0x0644;
const MEEM = 0x0645;
const RA = 0x0631;
const SAD = 0x0635;
const FATHA = 0x064e;
const DAMMA = 0x064f;
const KASRA = 0x0650;
const SHADDA = 0x0651;
const SUKUN = 0x0652;

describe('diacritic forms (Tanzil vs QPC)', () => {
  it('maps QPC sukun U+06E1 to Tanzil sukun U+0652', () => {
    same(cp(BA, SUKUN, RA), cp(BA, 0x06e1, RA));
  });

  it('maps QPC round sukun (silent letter) to Tanzil small high rounded zero U+06DF', () => {
    same(cp(0x0648, 0x0627, 0x06df), cp(0x0648, 0x0627, SUKUN));
  });

  it('maps QPC open tanween (U+0657, U+065E, U+0656 and U+08F0–U+08F2) to tanween', () => {
    same(cp(BA, 0x064b, 0x0627), cp(BA, 0x0657, 0x0627));
    same(cp(BA, 0x064c), cp(BA, 0x065e));
    same(cp(BA, 0x064d), cp(BA, 0x0656));
    same(cp(BA, 0x064b, BA, 0x064c, BA, 0x064d), cp(BA, 0x08f0, BA, 0x08f1, BA, 0x08f2));
  });

  it('maps QPC ya/waw + hamza below to the hamza carriers ئ ؤ', () => {
    same(cp(LAM, 0x0626, KASRA), cp(LAM, 0x064a, KASRA, 0x0655));
    same(cp(LAM, 0x0626, 0x064d), cp(LAM, 0x064a, 0x0655, 0x0656));
    same(cp(LAM, 0x0624, KASRA), cp(LAM, 0x0648, KASRA, 0x0655));
  });

  it('treats tatweel + hamza + fatha + alef and alef-hamza + madda as one form, in both sources', () => {
    same(cp(LAM, SUKUN, 0x0640, 0x0654, FATHA, 0x0627), cp(LAM, 0x06e1, 0x0623, 0x0653));
    same(cp(LAM, 0x0640, FATHA, 0x0654, 0x0627), cp(LAM, 0x0640, 0x0654, FATHA, 0x0627));
  });

  it('reads the Tanzil hamza mark on a superscript alef as the letter ء (2:72)', () => {
    same(cp(RA, FATHA, 0x0670, 0x0654, SUKUN), cp(RA, FATHA, 0x0670, 0x0621, 0x06e1));
  });

  it('maps Tanzil iqlab tanween + small meem to the vowel + small meem', () => {
    same(cp(MEEM, 0x064c, 0x06e2), cp(MEEM, DAMMA, 0x06e2));
    same(cp(MEEM, 0x064b, 0x06e2), cp(MEEM, FATHA, 0x06e2));
    same(cp(RA, 0x064d, 0x06ed), cp(RA, KASRA, 0x06ed));
  });

  it('maps the Tanzil ishmam sign U+06EB to U+06EC', () => {
    same(cp(MEEM, FATHA, 0x06eb), cp(MEEM, FATHA, 0x06ec));
  });

  it('drops QPC-only annotation signs: pause marks, rub-el-hizb, sajdah, sajdah overline, sakta', () => {
    same(
      cp(BA, FATHA, BA, FATHA),
      cp(0x06de, 0x20, BA, FATHA, 0x06d6, BA, FATHA, 0x06e4, 0x20, 0x06e9),
    );
    same(cp(BA, FATHA, 0x0627), cp(BA, FATHA, 0x0627, 0x06dc));
  });

  it('keeps the small high seen on a sad and detects seen above vs seen below', () => {
    same(cp(SAD, 0x06dc, FATHA), cp(SAD, 0x06dc, FATHA));
    differ(cp(SAD, 0x06e3, FATHA), cp(SAD, 0x06dc, FATHA));
  });

  it('ignores spaces, tatweel and dotless vs dotted final ya', () => {
    same(cp(0x0641, KASRA, 0x0649, 0x20, BA), cp(0x0641, KASRA, 0x064a, BA, 0x0640));
  });

  it('detects a fatha written as a kasra', () => {
    differ(cp(BA, FATHA, RA), cp(BA, KASRA, RA));
  });

  it('detects a missing shadda, a missing vowel, and tanween vs single vowel', () => {
    differ(cp(RA, SHADDA, FATHA), cp(RA, FATHA));
    differ(cp(RA, FATHA, BA), cp(RA, BA));
    differ(cp(RA, 0x064c), cp(RA, DAMMA));
  });

  it('detects a silent-letter mark where Tanzil has a sukun', () => {
    differ(cp(BA, SUKUN), cp(BA, SUKUN)); // QPC U+0652 means "silent", not sukun
  });
});

describe('describeDifference', () => {
  it('shows the differing code points with two points of context', () => {
    expect(
      describeDifference(cp(BA, FATHA, RA, FATHA, MEEM), cp(BA, FATHA, RA, KASRA, MEEM)),
    ).toEqual({ left: '064E 0631 064E 0645', right: '064E 0631 0650 0645' });
  });
});
