type timeoutId
@val external setTimeout: (unit => unit, float) => timeoutId = "setTimeout"
@val external clearTimeout: timeoutId => unit = "clearTimeout"
@val external setTimeoutDefault: (unit => unit) => timeoutId = "setTimeout"
@val @scope("performance") external performanceNow: unit => float = "now"

@val external setImmediate: (unit => unit) => unknown = "setImmediate"

@val external requestFrame: (float => unit) => float = "requestAnimationFrame"
@val external clearOptionalTimeout: option<timeoutId> => unit = "clearTimeout"

type intervalId
@val external setInterval: (unit => unit, float) => intervalId = "setInterval"
@val external clearInterval: intervalId => unit = "clearInterval"
@val external clearOptionalInterval: option<intervalId> => unit = "clearInterval"
@val external setIntervalReturning: (unit => 'a, float) => intervalId = "setInterval"

// Timers ignore a callback's return value; preserve native callback identity
// and raw result without requiring a discarded/rewrapped callback.
@val external setTimeoutDefaultReturning: (unit => 'a) => timeoutId = "setTimeout"

@val external setTimeoutReturning: (unit => 'a, float) => timeoutId = "setTimeout"
@val external clearNullableTimeout: Nullable.t<timeoutId> => unit = "clearTimeout"

type clearTimeoutFn = timeoutId => unknown
@val external clearTimeoutValue: clearTimeoutFn = "clearTimeout"

@val external queueMicrotask: (unit => unit) => unit = "queueMicrotask"
