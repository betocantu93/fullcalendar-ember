/** DOM geometry utils, ported from upstream (`react/tests/utils.ts`, the bottom of `vue3/tests/render.test.ts`). */
export function anyElsIntersect(els: Element[]): [Element, Element] | false {
  const rects = els.map((el) => el.getBoundingClientRect());

  for (let i = 0; i < rects.length; i += 1) {
    for (let j = i + 1; j < rects.length; j += 1) {
      if (rectsIntersect(rects[i]!, rects[j]!)) {
        return [els[i]!, els[j]!];
      }
    }
  }

  return false;
}

export function rectsIntersect(rect0: DOMRect, rect1: DOMRect): boolean {
  return (
    rect0.left < rect1.right &&
    rect0.right > rect1.left &&
    rect0.top < rect1.bottom &&
    rect0.bottom > rect1.top
  );
}

/** Wait real time, like upstream's `setTimeout(..., 100)` checks. */
export function wait(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

/** Captures the `@ref` of a `<FullCalendar>`, like a React ref or a Vue template ref. */
export function createRef<T>(): {
  current: T | null;
  set: (value: T | null) => void;
} {
  const ref = {
    current: null as T | null,
    set: (value: T | null) => {
      ref.current = value;
    },
  };
  return ref;
}
