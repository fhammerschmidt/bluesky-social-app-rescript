module Country = InternationalTelephoneCodes
module Phone = Bindings.PhoneNumber
module Lingui = Bindings.Lingui

// The libphonenumber API supplies its own closed country-code set. AC and TA
// are the only codes excluded from our matching pinned table.

@tag("valid")
type result =
  | @as(true) Valid({formatted: string, countryCode: Country.countryCode})
  | @as(false) Invalid({reason?: string})

let isMobile = phone =>
  switch Phone.getType(phone) {
  | Some("MOBILE" | "FIXED_LINE_OR_MOBILE" | "PERSONAL_NUMBER") => true
  | _ => false
  }

let formatWithoutCountryCode = phone => {
  let intl = Phone.format(phone, #"E.164")
  let prefix = "+" ++ Phone.countryCallingCode(phone)
  intl->String.replace(prefix, "")->String.trim
}

let processPhoneNumber = (number, country: Country.countryCode) =>
  try {
    let phone = Phone.parseWithError(number, {defaultCountry: (country :> string)})
    if !Phone.isValid(phone) {
      Invalid({reason: Lingui.t`Invalid phone number`})
    } else if !isMobile(phone) {
      Invalid({reason: Lingui.t`Number should be a mobile number`})
    } else {
      let countryCode = switch Phone.country(phone) {
      | Nullable.Value(code) if code != "" && code != (country :> string) =>
        code == "AC" || code == "TA" ? #SH : Country.knownCountryCode(code)
      | _ => country
      }
      Valid({formatted: formatWithoutCountryCode(phone), countryCode})
    }
  } catch {
  | JsExn(error) =>
    switch Phone.parseErrorMessage(error) {
    | Some(reason) => Invalid({reason: reason})
    | None => Invalid({})
    }
  | _ => Invalid({})
  }

let constructFullPhoneNumber = (countryCode: Country.countryCode, phoneNumber) => {
  let phone = Phone.parse(phoneNumber, {defaultCountry: (countryCode :> string)})
  if !Phone.isValid(phone) {
    JsError.throwWithMessage("Invalid phone number passed to constructFullPhoneNumber")
  }
  Phone.format(phone, #"E.164")
}

let prettyPhoneNumber = phoneNumber => phoneNumber->Phone.parseInternational->Phone.formatNational

type pasted = {countryCode: Country.countryCode, rest: string}

let getCountryCodeFromPastedNumber = text =>
  try {
    let phone = Phone.parseInternational(text)
    if !Phone.isValid(phone) {
      None
    } else {
      switch Phone.country(phone) {
      | Nullable.Value(code) if code != "" && code != "AC" && code != "TA" =>
        Some({countryCode: Country.knownCountryCode(code), rest: formatWithoutCountryCode(phone)})
      | _ => None
      }
    }
  } catch {
  | _ => None
  }

let normalizePhoneNumber = (rawNumber, countryCode, fallbackCountryCode: Country.countryCode) =>
  try {
    let defaultCountry = switch countryCode {
    | Nullable.Value(code) if code != "" && Phone.isSupportedCountry(code) => code
    | _ => (fallbackCountryCode :> string)
    }
    let phone = Phone.parse(rawNumber, {defaultCountry: defaultCountry})
    if !Phone.isValid(phone) || !isMobile(phone) {
      Null.null
    } else {
      Null.make(Phone.format(phone, #"E.164"))
    }
  } catch {
  | JsExn(error) =>
    Console.log2("Failed to normalize phone number:", error)
    Null.null
  | error =>
    Console.log2("Failed to normalize phone number:", error)
    Null.null
  }
