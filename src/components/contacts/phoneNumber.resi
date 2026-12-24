@tag("valid")
type result =
  | @as(true) Valid({formatted: string, countryCode: InternationalTelephoneCodes.countryCode})
  | @as(false) Invalid({reason?: string})

type pasted = {countryCode: InternationalTelephoneCodes.countryCode, rest: string}
let processPhoneNumber: (string, InternationalTelephoneCodes.countryCode) => result
let constructFullPhoneNumber: (InternationalTelephoneCodes.countryCode, string) => string
let prettyPhoneNumber: string => string
let getCountryCodeFromPastedNumber: string => option<pasted>

let normalizePhoneNumber: (
  string,
  Nullable.t<string>,
  InternationalTelephoneCodes.countryCode,
) => Null.t<string>
