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
export function createAwaitChainGuard<Input, Value, Second>(
  preflight: (input: Input) => void | boolean,
  first: (input: Input) => Promise<Value>,
  next: (
    input: Input,
    value: Value,
  ) =>
    {pending: Promise<Second>; finish?: (result: Second) => void} | undefined,
  onSuccess: () => void,
  onFailure: (reason: unknown) => void,
  conditionalContinuation = false,
): (input: Input) => Promise<void> {
  return async input => {
    const proceed = preflight(input)
    if (conditionalContinuation && proceed === false) return
    try {
      const value = await first(input)
      const pending = next(input, value)
      if (pending === undefined) return
      const secondValue = await pending.pending
      if (conditionalContinuation) pending.finish?.(secondValue)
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
        after?: () => void
      }
    | undefined,
  runAfter = false,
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
    // Unlike finally, this does not run if the error handler itself throws.
    // Existing calls do not read an after property at all.
    if (runAfter) selected.after!()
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

/** Native generators defer the factory until the first next(), and close the
 * nested iterators on return()/throw() as ordinary for-of loops do. */
export function* generate<Value>(
  factory: () => Iterable<Value>,
): Generator<Value, undefined, unknown> {
  for (const value of factory()) yield value
  return undefined
}

/** Delegate rather than loop: yield* forwards next, return and throw arguments. */
export function* flatMapDelegateGenerator<Input, Value>(
  source: () => Iterable<Input>,
  mapper: (input: Input) => Iterable<Value>,
): Generator<Value, undefined, unknown> {
  for (const input of source()) yield* mapper(input)
  return undefined
}

export function* flatMapGenerator<Input, Output>(
  source: () => Iterable<Input>,
  mapper: (input: Input) => Iterable<Output>,
): Generator<Output, undefined, unknown> {
  for (const input of source()) {
    for (const value of mapper(input)) yield value
  }
  return undefined
}

/** Native await/catch with an actual result rather than the void guard's
 * discarded callbacks. The success callback is inside the raw catch. */
export function createAwaitResultGuard<Input, Value, Result>(
  run: (input: Input) => Promise<Value>,
  onSuccess: () => Result,
  onFailure: (reason: unknown) => Result,
): (input: Input) => Promise<Result> {
  return async input => {
    try {
      await run(input)
      return onSuccess()
    } catch (reason) {
      return onFailure(reason)
    }
  }
}

/** Preserve native await timing and raw error identity before mapping a rejection. */
export async function awaitWithMappedError<Result>(
  run: () => Promise<Result>,
  mapError: (reason: unknown) => unknown,
): Promise<Result> {
  try {
    return await run()
  } catch (reason) {
    // oxlint-disable-next-line typescript/only-throw-error -- mapped raw JavaScript rejection
    throw mapError(reason)
  }
}

/** One native await, with synchronous selection before the raw catch/finally. */
export function createSelectedAwaitFinallyGuard<Input, Result>(
  select: (input: Input) =>
    | {
        start: () => Promise<Result>
        onSuccess: (value: Result) => void
        onFailure: (reason: unknown) => void
        onFinally: () => void
      }
    | undefined,
): (input: Input) => Promise<void> {
  return async input => {
    const selection = select(input)
    if (!selection) return
    const {start, onSuccess, onFailure, onFinally} = selection
    try {
      const value = await start()
      onSuccess(value)
    } catch (reason) {
      onFailure(reason)
    } finally {
      onFinally()
    }
  }
}

/** Select outside the catch; a forwarding branch awaits without catching,
 * while a handled branch consumes the single awaited value in its raw catch. */
export function createAwaitBranchGuard<Input, Context, Result>(
  select: (
    input: Input,
    context: Context,
  ) =>
    | {kind: 'forward'; run: () => Promise<void>}
    | {
        kind: 'handled'
        run: () => Promise<Result>
        onSuccess: (value: Result) => void
        onFailure: (reason: unknown) => void
      },
): (input: Input, context: Context) => Promise<void> {
  return async (input, context) => {
    const selected = select(input, context)
    if (selected.kind === 'forward') {
      await selected.run()
      return
    }
    try {
      const value = await selected.run()
      selected.onSuccess(value)
    } catch (reason) {
      selected.onFailure(reason)
    }
  }
}

/** One optional native await outside the catch by default, followed by one native await
 * and result transform inside it. The selected thunk is awaited even if a
 * legacy JS implementation returns undefined instead of a Promise. Options
 * can guard the preparation and run a synchronous finally after settlement. */
export function createPreparedAwaitRecovery<
  Input,
  Context,
  Prepared,
  Value,
  Result,
>(
  prepare: (input: Input) => Context,
  selectPreparation: (
    context: Context,
  ) => (() => Promise<Prepared>) | undefined,
  finishPreparation: (context: Context, value: Prepared) => void,
  start: (context: Context) => Promise<Value>,
  onSuccess: (context: Context, value: Value) => Result,
  onFailure: (context: Context, reason: unknown) => Result,
  options?: {
    guardPreparation: boolean
    onFinally?: (context: Context) => void
  },
): (input: Input) => Promise<Result> {
  return async input => {
    const context = prepare(input)
    if (!options?.guardPreparation) {
      const preparation = selectPreparation(context)
      if (preparation) finishPreparation(context, await preparation())
    }
    try {
      if (options?.guardPreparation) {
        const preparation = selectPreparation(context)
        if (preparation) finishPreparation(context, await preparation())
      }
      return onSuccess(context, await start(context))
    } catch (reason) {
      return onFailure(context, reason)
    } finally {
      options?.onFinally?.(context)
    }
  }
}
