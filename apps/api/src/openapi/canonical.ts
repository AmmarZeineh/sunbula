/** Maps whose entry order carries meaning (route order, a schema's property order). */
const ORDERED_MAPS = new Set(['paths', 'properties']);

/**
 * The same value with every other object's keys sorted, so that the committed document does
 * not depend on the order in which generators happen to emit keywords.
 */
export function canonical(value: unknown, keepOrder = false): unknown {
  if (Array.isArray(value)) return value.map((item) => canonical(item));
  if (value === null || typeof value !== 'object') return value;
  const entries = Object.entries(value);
  if (!keepOrder) entries.sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0));
  return Object.fromEntries(
    // An entry of an ordered map is a route or a property schema, whatever its name.
    entries.map(([key, item]) => [key, canonical(item, !keepOrder && ORDERED_MAPS.has(key))]),
  );
}
