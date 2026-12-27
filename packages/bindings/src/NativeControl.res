// A synchronous native catch does not inspect or normalize arbitrary reasons.
@module("./NativeControlNative")
external tryCatchSync: (unit => 'a, JsPromise.reason => 'a) => 'a = "tryCatchSync"

// Native for-in, not Object.keys: inherited enumerable keys are observable.
@module("./NativeControlNative")
external forInKeys: (dict<'a>, string => unit) => unit = "forInKeys"

@new external typeError: string => JsError.t = "TypeError"

@module("./NativeControlNative")
external createAwaitGuard: (
  'input => promise<'result>,
  unit => unit,
  JsPromise.reason => unit,
) => 'input => promise<unit> = "createAwaitGuard"

type awaitContinuation<'result> = {pending: promise<'result>, finish?: 'result => unit}

@module("./NativeControlNative")
external createAwaitChainGuard: (
  'input => unit,
  'input => promise<'value>,
  ('input, 'value) => option<awaitContinuation<'result>>,
  unit => unit,
  JsPromise.reason => unit,
) => 'input => promise<unit> = "createAwaitChainGuard"

// The preflight may return false before the native catch; the selected
// continuation may consume the second awaited value. Existing void chains
// retain their original unconditionally invoked, argument-free success hook.
@module("./NativeControlNative")
external createConditionalAwaitChainGuard: (
  'input => bool,
  'input => promise<'value>,
  ('input, 'value) => option<awaitContinuation<'result>>,
  unit => unit,
  JsPromise.reason => unit,
  @as(json`true`) _,
) => 'input => promise<unit> = "createAwaitChainGuard"

type awaitTransform<'value, 'pending> = {pending: promise<'pending>, value: 'value}

@module("./NativeControlNative")
external createAwaitTransformGuard: (
  'input => 'context,
  'context => promise<'first>,
  ('context, 'first) => awaitTransform<'next, 'pending>,
  ('context, 'next) => 'result,
  ('context, JsPromise.reason) => 'result,
  'context => unit,
) => 'input => promise<'result> = "createAwaitTransformGuard"

// Select outside the catch; execute only the chosen native await inside it.
// A missing selection resolves immediately, without manufacturing an await turn.
type awaitSelection<'result> = {
  start: unit => promise<'result>,
  onSuccess: unit => unit,
  onFailure: JsPromise.reason => unit,
}

@module("./NativeControlNative")
external createSelectedAwaitGuard: ('input => option<awaitSelection<'result>>) => 'input => promise<
  unit,
> = "createSelectedAwaitGuard"

// The native await also accepts undefined when old browser media APIs do not
// return a Promise. The selector still distinguishes skipping from awaiting it.
type optionalAwaitSelection = {
  start: unit => option<promise<unit>>,
  onSuccess: unit => unit,
  onFailure: JsPromise.reason => unit,
}

@module("./NativeControlNative")
external createSelectedOptionalAwaitGuard: (
  'input => option<optionalAwaitSelection>
) => 'input => promise<unit> = "createSelectedAwaitGuard"

@module("./NativeControlNative")
external createAwaitFinallyGuard: (
  unit => unit,
  unit => promise<'result>,
  JsPromise.reason => unit,
  unit => unit,
) => unit => promise<unit> = "createAwaitFinallyGuard"

@module("./NativeControlNative")
external createAwaitPairGuard: (
  unit => promise<'first>,
  'first => promise<'second>,
  'second => unit,
  JsPromise.reason => unit,
) => unit => promise<unit> = "createAwaitPairGuard"

@module("./NativeControlNative")
external createAwaitFinallyGuardWithSuccess: (
  unit => unit,
  unit => promise<'result>,
  JsPromise.reason => unit,
  unit => unit,
  'result => unit,
) => unit => promise<unit> = "createAwaitFinallyGuard"

@tag("kind")
type preparedResult<'next, 'result> =
  | @as("immediate") Immediate({result: 'result})
  | @as("await") Await({pending: promise<'next>, finish: 'next => 'result})

@module("./NativeControlNative")
external createOptionalPreparation: (
  'input => option<unit => promise<unit>>,
  JsPromise.reason => unit,
  'input => preparedResult<'next, 'result>,
) => 'input => promise<'result> = "createOptionalPreparation"

// Native generator control (including return/throw and IteratorClose) is not
// represented by the structural ReScript iterator helper.
@module("./NativeControlNative")
external generate: (unit => Iterable.t<'a>) => IterableIterator.t<'a, unit, unit> = "generate"

@module("./NativeControlNative")
external flatMapDelegateGenerator: (
  unit => Iterable.t<'a>,
  'a => Iterable.t<'b>,
) => Iterable.t<'b> = "flatMapDelegateGenerator"

@module("./NativeControlNative")
external flatMapGenerator: (unit => Iterable.t<'a>, 'a => Iterable.t<'b>) => Iterable.t<'b> =
  "flatMapGenerator"

@module("./NativeControlNative")
external createAwaitResultGuard: (
  'input => promise<'value>,
  unit => 'output,
  JsPromise.reason => 'output,
) => 'input => promise<'output> = "createAwaitResultGuard"

@module("./NativeControlNative")
external awaitWithMappedError: (
  unit => promise<'result>,
  JsPromise.reason => unknown,
) => promise<'result> = "awaitWithMappedError"

type awaitFinallySelection<'result> = {
  start: unit => promise<'result>,
  onSuccess: 'result => unit,
  onFailure: JsPromise.reason => unit,
  onFinally: unit => unit,
}

@module("./NativeControlNative")
external createSelectedAwaitFinallyGuard: (
  'input => option<awaitFinallySelection<'result>>
) => 'input => promise<unit> = "createSelectedAwaitFinallyGuard"

// An optional post-try action runs only after a successfully handled native await/catch.
type awaitSelectionAfter<'result> = {
  start: unit => promise<'result>,
  onSuccess: unit => unit,
  onFailure: JsPromise.reason => unit,
  after: unit => unit,
}

@module("./NativeControlNative")
external createSelectedAwaitGuardAfter: (
  'input => option<awaitSelectionAfter<'result>>,
  @as(json`true`) _,
) => 'input => promise<unit> = "createSelectedAwaitGuard"

@tag("kind")
type awaitBranch<'result> =
  | @as("forward") Forward({run: unit => promise<unit>})
  | @as("handled")
  Handled({
      run: unit => promise<'result>,
      onSuccess: 'result => unit,
      onFailure: JsPromise.reason => unit,
    })

@module("./NativeControlNative")
external createAwaitBranchGuard: (('input, 'context) => awaitBranch<'result>) => (
  'input,
  'context,
) => promise<unit> = "createAwaitBranchGuard"

@module("./NativeControlNative")
external createPreparedAwaitRecovery: (
  'input => 'context,
  'context => option<unit => promise<'prepared>>,
  ('context, 'prepared) => unit,
  'context => promise<'value>,
  ('context, 'value) => 'result,
  ('context, JsPromise.reason) => 'result,
) => 'input => promise<'result> = "createPreparedAwaitRecovery"

type preparedAwaitOptions<'context> = {
  guardPreparation: bool,
  onFinally?: 'context => unit,
}

@module("./NativeControlNative")
external createPreparedAwaitRecoveryWithOptions: (
  'input => 'context,
  'context => option<unit => promise<'prepared>>,
  ('context, 'prepared) => unit,
  'context => promise<'value>,
  ('context, 'value) => 'result,
  ('context, JsPromise.reason) => 'result,
  preparedAwaitOptions<'context>,
) => 'input => promise<'result> = "createPreparedAwaitRecovery"
