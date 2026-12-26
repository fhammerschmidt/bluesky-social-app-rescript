@tag("status")
type state =
  | @as("idle") Idle({})
  | @as("loading") Loading({})
  | @as("success")
  Success({
      translatedText: string,
      sourceLanguage: Nullable.t<string>,
      targetLanguage: string,
      postLanguages: Nullable.t<array<string>>,
    })
  | @as("error") Error({message: string})

type params = {
  text: string,
  expectedTargetLanguage: string,
  expectedSourceLanguage: Nullable.t<string>,
  possibleSourceLanguages: Nullable.t<array<string>>,
  forceGoogleTranslate: Nullable.t<bool>,
}

type options = {key: string, forceGoogleTranslate: Nullable.t<bool>}
type translate = params => promise<unit>

type t = {
  translationState: dict<state>,
  translate: (params, options) => promise<unit>,
  clearTranslation: string => unit,
  acquireTranslation: string => unit => unit,
}

type translation = {translationState: state, translate: translate, clearTranslation: unit => unit}
let \"Context" = React.createContext((Nullable.null: Nullable.t<t>))
ReactState.setContextDisplayName(\"Context", "TranslationContext")
