type timeoutId
@val external setTimeout: (unit => unit, float) => timeoutId = "setTimeout"
@val external clearTimeout: timeoutId => unit = "clearTimeout"
@val external setTimeoutDefault: (unit => unit) => timeoutId = "setTimeout"
@val @scope("performance") external performanceNow: unit => float = "now"

@val external setImmediate: (unit => unit) => unknown = "setImmediate"
