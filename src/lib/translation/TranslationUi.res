@module("#/lib/hooks/useGoogleTranslate")
external useGoogleTranslate: unit => (string, string, Nullable.t<string>) => promise<unit> =
  "useGoogleTranslate"

type prefs = {appLanguage: string}

@module("#/state/preferences/PreferenceProviders")
external useLanguagePrefs: unit => prefs = "useLanguagePrefs"

@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/env") external isTranslationSupported: bool = "IS_TRANSLATION_SUPPORTED"
type logger
@module("#/logger") external logger: logger = "logger"
@send external warn: (logger, string, {"safeMessage": JsPromise.reason}) => unknown = "warn"

let configureLayout = () =>
  if !isAndroid {
    NativeApi.LayoutAnimation.configureNext(NativeApi.LayoutAnimation.easeInEaseOut)
  }
