@module("#/geolocation/geolocationProvider")
external useGeolocation: unit => InternationalTelephoneCodes.location = "useGeolocation"

@module("#/env") external isDev: bool = "IS_DEV"

// The current product policy; unknown geolocation fails open so users can try
// with an allowlisted phone number.
let allowed: array<string> = [
  "US",
  "GB",
  "JP",
  "CA",
  "DE",
  "FR",
  "ES",
  "BR",
  "KR",
  "NL",
  "AU",
  "SE",
  "IT",
]

let isFindContactsFeatureEnabled = (countryCode: Nullable.t<string>) =>
  isDev ||
  switch countryCode {
  | Nullable.Value(code) if code != "" => allowed->Array.includes(code->String.toUpperCase)
  | _ => true
  }

let useIsFindContactsFeatureEnabledBasedOnGeolocation = () =>
  isFindContactsFeatureEnabled(useGeolocation().countryCode)
