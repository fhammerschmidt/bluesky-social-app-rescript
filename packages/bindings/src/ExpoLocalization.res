type calendar = {uses24hourClock: Nullable.t<bool>}

@module("expo-localization")
external getCalendars: unit => array<Nullable.t<calendar>> = "getCalendars"

type locale = {languageTag: string}
@module("expo-localization") external getLocales: unit => array<locale> = "getLocales"

@get external timeZone: calendar => Nullable.t<string> = "timeZone"

// Native locale objects are retained and updated by the app's legacy
// normalization; languageCode is explicitly nullable in Expo's contract.
type rawLocale

@module("expo-localization")
external getLocalesOptional: Nullable.t<unit => Nullable.t<array<rawLocale>>> = "getLocales"

@get external languageCode: rawLocale => Nullable.t<string> = "languageCode"
@get external languageTag: rawLocale => Nullable.t<string> = "languageTag"
@set external setLanguageCode: (rawLocale, string) => unit = "languageCode"
@set external setLanguageTag: (rawLocale, string) => unit = "languageTag"
