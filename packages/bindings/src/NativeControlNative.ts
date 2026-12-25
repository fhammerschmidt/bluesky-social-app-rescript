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

/** Uint8Array lacks an iterable view in the pinned compiler. Preserve its
 * native iterator receiver and closure on a throwing visitor. */
export function forOfBytes(
  items: Uint8Array,
  visit: (item: number) => void,
): void {
  for (const item of items) visit(item)
}

/** Throw the original arbitrary native value, without exception normalization. */
export function raiseReason(reason: unknown): never {
  throw reason
}

/** Native await/catch preserves arbitrary rejection values and callback turns.
 * The callbacks contain policy; this helper does not inspect the reason. */
export function createAwaitGuard<Input, Result>(
  run: (input: Input) => Promise<Result>,
  onSuccess: () => void,
  onFailure: (reason: unknown) => void,
): (input: Input) => Promise<void> {
  return async input => {
    try {
      await run(input)
      onSuccess()
    } catch (reason) {
      onFailure(reason)
    }
  }
}

/** A two-stage native await/catch, with a preflight outside the catch and an
 * absent continuation representing an early return. The continuation record
 * distinguishes an actual undefined awaitable from a skipped await. */
export function createAwaitChainGuard<Input, Value>(
  preflight: (input: Input) => void,
  first: (input: Input) => Promise<Value>,
  next: (input: Input, value: Value) => {pending: Promise<void>} | undefined,
  onSuccess: () => void,
  onFailure: (reason: unknown) => void,
): (input: Input) => Promise<void> {
  return async input => {
    preflight(input)
    try {
      const value = await first(input)
      const pending = next(input, value)
      if (pending === undefined) return
      await pending.pending
      onSuccess()
    } catch (reason) {
      onFailure(reason)
    }
  }
}

/** Two native awaits with synchronous preparation/transformation and an exact
 * raw catch/finally. Preparation deliberately precedes the try. */
export function createAwaitTransformGuard<
  Input,
  Context,
  First,
  Next,
  Result,
  Pending,
>(
  prepare: (input: Input) => Context,
  first: (context: Context) => Promise<First>,
  next: (
    context: Context,
    value: First,
  ) => {pending: Promise<Pending>; value: Next},
  finish: (context: Context, value: Next) => Result,
  onFailure: (context: Context, reason: unknown) => Result,
  cleanup: (context: Context) => void,
): (input: Input) => Promise<Result> {
  return async input => {
    const context = prepare(input)
    try {
      const firstValue = await first(context)
      const nextStep = next(context, firstValue)
      await nextStep.pending
      return finish(context, nextStep.value)
    } catch (reason) {
      return onFailure(context, reason)
    } finally {
      cleanup(context)
    }
  }
}

export function createSelectedAwaitGuard<Input, Result>(
  select: (input: Input) =>
    | {
        start: () => Promise<Result>
        onSuccess: () => void
        onFailure: (reason: unknown) => void
      }
    | undefined,
): (input: Input) => Promise<void> {
  return async input => {
    const selected = select(input)
    if (!selected) return
    try {
      await selected.start()
      selected.onSuccess()
    } catch (reason) {
      selected.onFailure(reason)
    }
  }
}

/** One native await with raw catch/finally and preparation outside the try. */
export function createAwaitFinallyGuard<Result>(
  before: () => void,
  run: () => Promise<Result>,
  onError: (reason: unknown) => void,
  onFinally: () => void,
  onSuccess?: (value: Result) => void,
): () => Promise<void> {
  return async () => {
    before()
    try {
      const value = await run()
      onSuccess?.(value)
    } catch (reason) {
      onError(reason)
    } finally {
      onFinally()
    }
  }
}

/** Two native awaits with the raw second result and arbitrary rejection identity. */
export function createAwaitPairGuard<First, Second>(
  first: () => Promise<First>,
  second: (value: First) => Promise<Second>,
  onSuccess: (value: Second) => void,
  onFailure: (reason: unknown) => void,
): () => Promise<void> {
  return async () => {
    try {
      const firstValue = await first()
      const secondValue = await second(firstValue)
      onSuccess(secondValue)
    } catch (reason) {
      onFailure(reason)
    }
  }
}

/** Optional best-effort native await, then an independent immediate or awaited
 * result. Raw preparation failures are reported without intercepting next-stage
 * failures or adding a Promise adoption turn on the skipped branch. */
export function createOptionalPreparation<Input, Next, Result>(
  prepare: (input: Input) => (() => Promise<unknown>) | undefined,
  onPreparationError: (reason: unknown) => void,
  select: (
    input: Input,
  ) =>
    | {kind: 'immediate'; result: Result}
    | {kind: 'await'; pending: Promise<Next>; finish: (value: Next) => Result},
): (input: Input) => Promise<Result> {
  return async input => {
    const start = prepare(input)
    if (start) {
      try {
        await start()
      } catch (reason) {
        onPreparationError(reason)
      }
    }
    const next = select(input)
    if (next.kind === 'immediate') return next.result
    const value = await next.pending
    return next.finish(value)
  }
}
