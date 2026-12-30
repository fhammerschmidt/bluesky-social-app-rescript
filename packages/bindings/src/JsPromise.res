// A native Promise may reject with any JavaScript value, not just an exn.
@unboxed
type reason =
  | Error(JsError.t)
  | Object(dict<unknown>)
  | String(string)
  | Number(float)
  | Boolean(bool)
  | BigInt(bigint)
  | Symbol(Symbol.t)
  | Function(unit => unknown)
  | @as(null) Null
  | @as(undefined) Undefined

@send external catchRaw: (promise<'a>, reason => unit) => promise<unknown> = "catch"
@val external stringify: reason => string = "String"

let errorMessage = reason =>
  switch reason {
  | Error(error) => JsError.message(error)
  | _ => stringify(reason)
  }

// Read the actual rejected value's native property, including undefined or a
// throwing getter. This is deliberately not the fallback string formatter.
@get external rawMessage: reason => unknown = "message"

@send external thenDo: (promise<'a>, 'a => unit) => promise<unit> = "then"
@val @scope("Promise") external rejectError: JsError.t => promise<'a> = "reject"

// Native Promise.all consumes undefined slots without manufacturing resolved
// promises; the middle promise may itself resolve to a nullish value.
@val @scope("Promise")
external all3OptionalNullable: (
  (option<promise<'a>>, option<promise<Nullable.t<'b>>>, option<promise<'c>>)
) => promise<(Nullable.t<'a>, Nullable.t<'b>, Nullable.t<'c>)> = "all"

@val @scope("Promise") external allSettled: array<promise<'a>> => promise<unknown> = "allSettled"

@send external thenMap: (promise<'a>, 'a => 'b) => promise<'b> = "then"

// Native async functions assimilate a returned Promise. The type checker can
// represent a nested promise, but JavaScript always adopts its fulfillment.
// This keeps the original return (not return-await) and microtask ordering.
external assimilatedAsync: ('input => promise<promise<'a>>) => 'input => promise<'a> = "%identity"

// A native Promise instance, for an unboxed return-value-or-Promise union
// that is assimilated by a native async function.
@instanceOf("Promise")
type nativePromise<'a>

// Invoke the Error instance method (not JavaScript String coercion).
@send external errorToString: JsError.t => string = "toString"

// Native catch with an undefined fallback, preserving the original Promise turn.
@send external catchToOption: (promise<'a>, reason => unit) => promise<option<'a>> = "catch"

@send external catchMap: (promise<'a>, reason => 'a) => promise<'a> = "catch"

@tag("status")
type settlement<'a> =
  | @as("fulfilled") Fulfilled({value: 'a})
  | @as("rejected") Rejected({reason: reason})

@val @scope("Promise")
external allSettledTyped: array<promise<'a>> => promise<array<settlement<'a>>> = "allSettled"

@send external finallyDo: (promise<'a>, unit => unit) => promise<'a> = "finally"

@val @scope("Promise")
external all7: (
  (promise<'a>, promise<'b>, promise<'c>, promise<'d>, promise<'e>, promise<'f>, promise<'g>)
) => promise<('a, 'b, 'c, 'd, 'e, 'f, 'g)> = "all"

@get @return(nullable) external rawMessageText: reason => option<string> = "message"

@send
external thenWithRejection: (promise<'a>, 'a => unit, reason => unit) => promise<unit> = "then"

type causeOptions = {cause: reason}
@new external errorWithCause: (string, causeOptions) => JsError.t = "Error"

// A raw rejection's native name getter (including arbitrary thrown values).
@get external rawName: reason => Nullable.t<string> = "name"

@send external thenEither: (promise<'a>, unit => unit, unit => unit) => promise<unit> = "then"

// A native catch which either recovers with a value or rethrows the raw reason.
@send external catchValue: (promise<'a>, reason => 'a) => promise<'a> = "catch"

// Call the raw rejected value's own toString with its native receiver.
@send external rawToString: reason => string = "toString"

// A checked/expected Error boundary which deliberately preserves the native
// getter's raw behavior (including throws, rather than String coercion).
@get external errorMessageProperty: reason => string = "message"

// Native Promise.all preserves undefined slots without allocating extra promises.
@val @scope("Promise")
external allOptional: array<option<promise<'a>>> => promise<array<option<'a>>> = "all"

@val @scope("Promise")
external allSettledOptional: array<option<promise<'a>>> => promise<array<settlement<'a>>> =
  "allSettled"

@val @scope("Promise") external race: array<promise<'a>> => promise<'a> = "race"

// A native rejection callback may return an arbitrary value or thenable.
@send external catchUnknown: (promise<'a>, reason => unknown) => promise<unknown> = "catch"

// A native Promise constructor can reject with arbitrary JS values. Unlike
// Promise.make's exn boundary, this preserves the original raw reason.
@new external makeRaw: (('a => unit, reason => unit) => unit) => promise<'a> = "Promise"
@new external emptyError: unit => JsError.t = "Error"
@set external setErrorName: (JsError.t, string) => unit = "name"

@send external thenMapWithRejection: (promise<'a>, 'a => 'b, reason => 'b) => promise<'b> = "then"

@val @scope("Promise")
external all4: ((promise<'a>, promise<'b>, promise<'c>, promise<'d>)) => promise<('a, 'b, 'c, 'd)> =
  "all"
