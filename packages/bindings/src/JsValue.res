// Native JavaScript truthiness, including undefined, null, empty strings and NaN.
@val external isTruthy: 'a => bool = "Boolean"
@val external toNumber: string => float = "Number"
// A representation-preserving widening; no assumption about the JS value.
external toUnknown: 'a => unknown = "%identity"

// Unlike global isFinite, Number.isFinite never coerces non-number values.
@val @scope("Number") external isFiniteNumber: float => bool = "isFinite"

@val external toString: 'a => string = "String"

@val external toNumberValue: unknown => float = "Number"

@val @scope("console") external consoleError: (string, 'a) => unit = "error"
@val @scope("console") external consoleErrorMessage: string => unit = "error"

@val @scope("console") external consoleError3: (string, string, 'a) => unit = "error"

@val @scope("String") external fromCharCode: int => string = "fromCharCode"
@val external base64EncodeBinary: string => string = "btoa"

@val @scope("Number") external isInteger: float => bool = "isInteger"
@val external globalIsNaN: 'a => bool = "isNaN"

@val @scope("Number") external isSafeInteger: float => bool = "isSafeInteger"

// Invoke an already-read callback with its native receiver, without a second getter read.
@val @scope("Reflect")
external applyOne: ('arg => 'result, 'receiver, array<'arg>) => 'result = "apply"

// Invoke the native receiver's method, not String coercion.
@send external methodToStringNullable: unknown => Nullable.t<string> = "toString"

@val @scope("console") external consoleWarn: string => unit = "warn"

// Capture the original console function as a first-class raw rejection callback.
type consoleErrorReporter = JsPromise.reason => unknown
@val @scope("console") external consoleErrorReporter: consoleErrorReporter = "error"

@val @scope("console") external consoleDebug: (string, 'a) => unit = "debug"
@val @scope("console") external consoleInfo: string => unit = "info"

// Native SyntaxError's standard instance membership; no message/name coercion.
@val @scope(("SyntaxError", "prototype"))
external isSyntaxError: JsPromise.reason => bool = "isPrototypeOf"

@val @scope("console")
external consoleGroupCollapsed: (string, string, string) => unit = "groupCollapsed"

@val @scope("console") external consoleGroupEnd: unit => unit = "groupEnd"
@val @scope("console") external consoleLogStyled: (string, string, string) => unit = "log"
@val @scope("console") external consoleLog: 'a => unit = "log"
@val @scope("console") external consoleErrorValue: 'a => unit = "error"

@val @scope("console") external consoleLog2: ('a, 'b) => unit = "log"
