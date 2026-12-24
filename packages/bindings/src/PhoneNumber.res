type t
type parseOptions = {defaultCountry: string}

@module("libphonenumber-js/max")
external parseWithError: (string, parseOptions) => t = "parsePhoneNumberWithError"

@module("libphonenumber-js/max") external parse: (string, parseOptions) => t = "parsePhoneNumber"
@module("libphonenumber-js/max") external parseInternational: string => t = "parsePhoneNumber"
@module("libphonenumber-js/max") external isSupportedCountry: string => bool = "isSupportedCountry"
@send external isValid: t => bool = "isValid"
@send external getType: t => option<string> = "getType"
@send external format: (t, [#"E.164"]) => string = "format"
@send external formatNational: t => string = "formatNational"
@get external country: t => Nullable.t<string> = "country"
@get external countryCallingCode: t => string = "countryCallingCode"

@module("libphonenumber-js/max") @instanceOf("ParseError")
type parseError = private JsError.t

module ParseReason = {
  @@warning("-37")

  // Exhaustive raw JS values, tested against the library's actual ParseError class.
  @unboxed
  type reason =
    | ParseError(parseError)
    | Object(dict<unknown>)
    | String(string)
    | Number(float)
    | Boolean(bool)
    | BigInt(bigint)
    | Symbol(Symbol.t)
    | Function(unit => unknown)
    | @as(null) Null
    | @as(undefined) Undefined

  external view: unknown => reason = "%identity"
}

let parseErrorMessage = (value: unknown) =>
  switch ParseReason.view(value) {
  | ParseError(error) => Some((error :> JsError.t)->JsError.message)
  | _ => None
  }
