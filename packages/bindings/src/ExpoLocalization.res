type calendar = {uses24hourClock: Nullable.t<bool>}

@module("expo-localization")
external getCalendars: unit => array<Nullable.t<calendar>> = "getCalendars"

type locale = {languageTag: string}
@module("expo-localization") external getLocales: unit => array<locale> = "getLocales"

@get external timeZone: calendar => Nullable.t<string> = "timeZone"
