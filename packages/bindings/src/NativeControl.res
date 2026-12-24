// A synchronous native catch does not inspect or normalize arbitrary reasons.
@module("./NativeControlNative")
external tryCatchSync: (unit => 'a, JsPromise.reason => 'a) => 'a = "tryCatchSync"

// Native for-in, not Object.keys: inherited enumerable keys are observable.
@module("./NativeControlNative")
external forInKeys: (dict<'a>, string => unit) => unit = "forInKeys"

@module("./NativeControlNative") external forOfArray: (array<'a>, 'a => unit) => unit = "forOfArray"

@module("./NativeControlNative") external raiseReason: 'reason => 'a = "raiseReason"

@new external typeError: string => JsError.t = "TypeError"

@module("./NativeControlNative")
external createAwaitGuard: (
  'input => promise<unit>,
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

type awaitTransform<'value> = {pending: promise<unit>, value: 'value}

@module("./NativeControlNative")
external createAwaitTransformGuard: (
  'input => 'context,
  'context => promise<'first>,
  ('context, 'first) => awaitTransform<'next>,
  ('context, 'next) => 'result,
  ('context, JsPromise.reason) => 'result,
  'context => unit,
) => 'input => promise<'result> = "createAwaitTransformGuard"

@module("./NativeControlNative")
external forOfBytes: (Uint8Array.t, int => unit) => unit = "forOfArray"

@module("./NativeControlNative")
external forOfArrayWhile: (array<'a>, 'a => bool) => unit = "forOfWhile"
