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
  acquireTranslation: string => unit => unit,
  clearTranslation: string => unit,
  translate: (params, options) => promise<unit>,
  translationState: dict<state>,
}

type translation = {
  translationState: state,
  translate: translate,
  clearTranslation: unit => unknown,
}

let \"Context" = React.createContext((Nullable.null: Nullable.t<t>))
ReactState.setContextDisplayName(\"Context", "TranslationContext")

let useTranslationContext = () =>
  switch React.useContext(\"Context") {
  | Nullable.Value(context) if JsValue.isTruthy(context) => context
  | _ => JsExn.throw(JsError.make("useTranslate must be used within a TranslateOnDeviceProvider"))
  }

@get external state: t => dict<state> = "translationState"
@get_index external lookup: (dict<state>, string) => Nullable.t<state> = ""

@inline(never)
let stateForStore = (storedTranslations, key) =>
  switch lookup(storedTranslations, key) {
  | Nullable.Value(state) => state
  | _ => Idle({})
  }

@send external acquire: (t, string) => unit => unit = "acquireTranslation"
@send external clear: (t, string) => unknown = "clearTranslation"
@send external request: (t, params, options) => promise<unit> = "translate"
@get external text: params => string = "text"
@get external expectedTargetLanguage: params => string = "expectedTargetLanguage"
@get external expectedSourceLanguage: params => Nullable.t<string> = "expectedSourceLanguage"

@get
external possibleSourceLanguages: params => Nullable.t<array<string>> = "possibleSourceLanguages"

@get external forceGoogleTranslate: params => Nullable.t<bool> = "forceGoogleTranslate"
@get external clearTranslation: translation => unit => unknown = "clearTranslation"
@get external translate: translation => translate = "translate"
@get external translationState: translation => state = "translationState"

@obj
external basicParams: (
  ~text: string,
  ~expectedTargetLanguage: string,
  ~possibleSourceLanguages: array<string>,
) => params = ""

let setKey = (previous, key, value) => {
  // Production Babel creates a computed own property, then copies the two
  // sources. A plain assignment would mishandle a special property name.
  let override = JsObject.defineTypedProperty(
    dict{},
    key,
    {value, enumerable: true, configurable: true, writable: true},
  )
  JsObject.assignTwo(dict{}, previous, override)
}

@get external optionForce: options => Nullable.t<bool> = "forceGoogleTranslate"
@get external optionKey: options => string = "key"

@obj external optionsForKey: (~key: string) => options = ""

@obj
external sourceParams: (
  ~text: string,
  ~expectedTargetLanguage: string,
  ~expectedSourceLanguage: string,
  ~possibleSourceLanguages: Nullable.t<array<string>>,
) => params = ""
