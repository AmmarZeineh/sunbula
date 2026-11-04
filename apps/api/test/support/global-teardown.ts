export default async function globalTeardown(): Promise<void> {
  await globalThis.__SUNBULA_PG__?.stop();
}
