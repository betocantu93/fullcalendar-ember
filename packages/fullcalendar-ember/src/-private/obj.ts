/*
Deep equality and copying for the options in OPTION_IS_DEEP.

Adapted from `@fullcalendar/angular` (`utils/fast-deep-equal.ts`, itself a fork of
fast-deep-equal, MIT, and `utils/obj.ts`). One difference: two objects are not considered different
because their constructors differ. Ember's tracked collections (`trackedArray`, `TrackedObject`)
are proxies with their own classes, and the snapshot we compare against is a plain copy.

Reading every nested value here is what makes in-place changes reactive: the comparison runs inside
an autotracked modifier, so it consumes each tracked array, object and property it visits.
*/
const hasOwn = (obj: object, key: string) =>
  Object.prototype.hasOwnProperty.call(obj, key);

export function deepEqual(a: unknown, b: unknown): boolean {
  if (a === b) {
    return true;
  }

  if (a && b && typeof a === 'object' && typeof b === 'object') {
    const aIsArray = Array.isArray(a);
    if (aIsArray !== Array.isArray(b)) {
      return false;
    }

    if (aIsArray) {
      const aArr = a as unknown[];
      const bArr = b as unknown[];
      let length = aArr.length;
      if (length !== bArr.length) {
        return false;
      }
      while (length-- !== 0) {
        if (!deepEqual(aArr[length], bArr[length])) {
          return false;
        }
      }
      return true;
    }

    if (a instanceof Date || b instanceof Date) {
      return (
        a instanceof Date && b instanceof Date && a.valueOf() === b.valueOf()
      );
    }
    if (a instanceof RegExp || b instanceof RegExp) {
      return (
        a instanceof RegExp &&
        b instanceof RegExp &&
        a.source === b.source &&
        a.flags === b.flags
      );
    }
    if (!isPlainish(a) || !isPlainish(b)) {
      // class instances: equal when they are the same kind of value and print the same
      // (Temporal objects, for example); otherwise only by identity, checked above
      const proto = Object.getPrototypeOf(a) as { toString?: unknown } | null;
      return (
        proto === Object.getPrototypeOf(b) &&
        proto?.toString !== Object.prototype.toString &&
        (a as { toString(): string }).toString() ===
          (b as { toString(): string }).toString()
      );
    }

    const aObj = a as Record<string, unknown>;
    const bObj = b as Record<string, unknown>;
    const keys = Object.keys(aObj);
    let length = keys.length;
    if (length !== Object.keys(bObj).length) {
      return false;
    }
    while (length-- !== 0) {
      const key = keys[length]!;
      if (!hasOwn(bObj, key) || !deepEqual(aObj[key], bObj[key])) {
        return false;
      }
    }
    return true;
  }

  // true if both NaN, false otherwise
  return a !== a && b !== b;
}

/*
Really simple clone utility. Only copies arrays, plain(ish) objects and Dates; transfers everything
else (functions, class instances, null) as-is. Same contract as `deepCopy` in `@fullcalendar/angular`.
*/
export function deepCopy<T>(input: T): T {
  if (Array.isArray(input)) {
    return input.map(deepCopy) as T;
  }
  if (input instanceof Date) {
    return new Date(input.valueOf()) as T;
  }
  if (input && typeof input === 'object' && isPlainish(input)) {
    return mapHash(input as Record<string, unknown>, deepCopy) as T;
  }
  return input;
}

export function mapHash<V, R>(
  input: Record<string, V>,
  func: (value: V, key: string) => R,
): Record<string, R> {
  const output: Record<string, R> = {};
  for (const key in input) {
    if (hasOwn(input, key)) {
      output[key] = func(input[key]!, key);
    }
  }
  return output;
}

/*
Plain data: plain objects, and objects whose class adds no members. The second case covers tracked
objects: tracked-built-ins' `TrackedObject` reports `TrackedObject.prototype` (a class with nothing
but a constructor), and `trackedObject()` keeps the source's prototype. Class instances with members
(EventApi, Temporal values, ...) are not data to copy or walk into.
*/
function isPlainish(value: object): boolean {
  const proto = Object.getPrototypeOf(value) as object | null;
  if (proto === null || proto === Object.prototype) {
    return true;
  }
  return (
    Object.getPrototypeOf(proto) === Object.prototype &&
    Object.getOwnPropertyNames(proto).every((name) => name === 'constructor')
  );
}
