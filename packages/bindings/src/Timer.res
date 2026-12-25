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
