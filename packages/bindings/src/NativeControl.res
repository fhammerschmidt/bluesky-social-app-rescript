// A synchronous native catch does not inspect or normalize arbitrary reasons.
@module("./NativeControlNative")
external tryCatchSync: (unit => 'a, JsPromise.reason => 'a) => 'a = "tryCatchSync"

// Native for-in, not Object.keys: inherited enumerable keys are observable.
@module("./NativeControlNative")
external forInKeys: (dict<'a>, string => unit) => unit = "forInKeys"

@module("./NativeControlNative") external raiseReason: 'reason => 'a = "raiseReason"

@new external typeError: string => JsError.t = "TypeError"

@module("./NativeControlNative")
external createAwaitGuard: (
  'input => promise<'result>,
  unit => unit,
  JsPromise.reason => unit,
) => 'input => promise<unit> = "createAwaitGuard"

type awaitContinuation = {pending: promise<unit>}

@module("./NativeControlNative")
external createAwaitChainGuard: (
  'input => unit,
  'input => promise<'value>,
  ('input, 'value) => option<awaitContinuation>,
  unit => unit,
  JsPromise.reason => unit,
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

// Uint8Array is not an iterable type in the pinned compiler; retain the
// native Symbol.iterator semantics rather than bypassing a custom iterator.
@module("./NativeControlNative")
external forOfBytes: (Uint8Array.t, int => unit) => unit = "forOfBytes"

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
