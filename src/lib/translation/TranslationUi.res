@module("#/lib/hooks/useGoogleTranslate")
external useGoogleTranslate: unit => (string, string, Nullable.t<string>) => promise<unit> =
  "useGoogleTranslate"

type prefs = {appLanguage: string}

@module("#/state/preferences/PreferenceProviders")
external useLanguagePrefs: unit => prefs = "useLanguagePrefs"

@module("#/locale/helpers")
external codeToLanguageName: (string, string) => string = "codeToLanguageName"

@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/env") external isTranslationSupported: bool = "IS_TRANSLATION_SUPPORTED"
type logger
@module("#/logger") external logger: logger = "logger"
@send external warn: (logger, string, {"safeMessage": JsPromise.reason}) => unknown = "warn"

type requestMetric = {
  os: string,
  possibleSourceLanguages: Nullable.t<array<string>>,
  expectedTargetLanguage: string,
  textLength: int,
  googleTranslate: bool,
}

@send external requestMetric: (PostUi.analytics, [#translate], requestMetric) => unknown = "metric"

type resultMetric = {
  success: bool,
  os: string,
  possibleSourceLanguages: Nullable.t<array<string>>,
  expectedSourceLanguage: Nullable.t<string>,
  expectedTargetLanguage: string,
  resultSourceLanguage: Nullable.t<string>,
  resultTargetLanguage: Nullable.t<string>,
  textLength: int,
}

@send
external resultMetric: (PostUi.analytics, [#"translate:result"], resultMetric) => unknown = "metric"

let configureLayout = () =>
  if !isAndroid {
    NativeApi.LayoutAnimation.configureNext(NativeApi.LayoutAnimation.easeInEaseOut)
  }
