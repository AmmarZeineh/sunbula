/** "K7M42QRT" → "K7M4-2QRT": easier to read aloud. Copying always gives the code as issued. */
export function groupCode(code: string): string {
  if (code.length < 6 || code.length % 2 !== 0) return code;
  const half = code.length / 2;
  return `${code.slice(0, half)}-${code.slice(half)}`;
}
