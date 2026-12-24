/** Native control boundaries not expressible without changing observable JS
 * semantics in the current compiler. */
export function tryCatchSync<T>(
  body: () => T,
  onError: (reason: unknown) => T,
): T {
  try {
    return body()
  } catch (reason) {
    return onError(reason)
  }
}

/** Includes inherited enumerable string keys, with native enumeration order
 * and mutation/getter semantics; Object.keys would only visit own keys. */
export function forInKeys<T>(
  value: Record<string, T>,
  visit: (key: string) => void,
): void {
  for (const key in value) visit(key)
}

/** The native iterator, including iterator closing on a throwing visitor. */
export function forOfArray<T>(items: T[], visit: (item: T) => void): void {
  for (const item of items) visit(item)
}

/** Throw the original arbitrary native value, without exception normalization. */
export function raiseReason(reason: unknown): never {
  throw reason
}
