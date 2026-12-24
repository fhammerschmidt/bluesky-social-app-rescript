// A synchronous native catch does not inspect or normalize arbitrary reasons.
@module("./NativeControlNative")
external tryCatchSync: (unit => 'a, JsPromise.reason => 'a) => 'a = "tryCatchSync"

// Native for-in, not Object.keys: inherited enumerable keys are observable.
@module("./NativeControlNative")
external forInKeys: (dict<'a>, string => unit) => unit = "forInKeys"

@module("./NativeControlNative") external forOfArray: (array<'a>, 'a => unit) => unit = "forOfArray"

@module("./NativeControlNative") external raiseReason: 'reason => 'a = "raiseReason"

@new external typeError: string => JsError.t = "TypeError"
