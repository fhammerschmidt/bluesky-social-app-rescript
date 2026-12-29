// Normalize legacy Java language codes and native Chinese language tags;
// keep the original Expo locale objects and their remaining fields unchanged.
let getLocales = () => {
  let locales = switch ExpoLocalization.getLocalesOptional {
  | Nullable.Value(get) => get()->Nullable.toOption->Option.getOr([])
  | _ => []
  }
  let output = []
  for locale of Array.asIterable(locales) {
    switch ExpoLocalization.languageCode(locale) {
    | Nullable.Value("in") => ExpoLocalization.setLanguageCode(locale, "id")
    | Value("iw") => ExpoLocalization.setLanguageCode(locale, "he")
    | Value("ji") => ExpoLocalization.setLanguageCode(locale, "yi")
    | _ => ()
    }
    switch ExpoLocalization.languageTag(locale) {
    | Value(tag)
      if typeof(JsValue.toUnknown(tag)) === #string &&
        (String.startsWith(tag, "zh-Hans") || tag === "zh-CN") =>
      ExpoLocalization.setLanguageTag(locale, "zh-Hans-CN")
    | Value(tag)
      if typeof(JsValue.toUnknown(tag)) === #string &&
        (String.startsWith(tag, "zh-Hant") || tag === "zh-TW") =>
      ExpoLocalization.setLanguageTag(locale, "zh-Hant-TW")
    | _ => ()
    }
    Array.push(output, locale)->ignore
  }
  output
}

let deviceLocales = getLocales()

let deviceLanguageCodes =
  deviceLocales->Array.map(ExpoLocalization.languageCode)->Functions.dedupArray
