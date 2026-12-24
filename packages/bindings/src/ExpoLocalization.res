type calendar = {uses24hourClock: Nullable.t<bool>}

@module("expo-localization")
external getCalendars: unit => array<Nullable.t<calendar>> = "getCalendars"
