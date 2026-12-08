/*
Every ported example, by name. The examples are lazy: a route loads only its own module (and CSS).
The upstream source of each one is in tests/UPSTREAM.json (`examples`).
*/
const modules = import.meta.glob<{ default: object }>('./examples/*.{gjs,gts}');

export const EXAMPLES: Record<string, () => Promise<{ default: object }>> = Object.fromEntries(
  Object.entries(modules).map(([path, load]) => [path.replace(/^\.\/examples\/|\.g[jt]s$/g, ''), load]),
);

export const EXAMPLE_NAMES = Object.keys(EXAMPLES).sort();
