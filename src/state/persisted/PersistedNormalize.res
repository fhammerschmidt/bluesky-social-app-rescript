type safeLog = {safeMessage: unknown}
@module("#/logger") @scope("logger") external logError: (string, safeLog) => unit = "error"
@module("#/lib/functions") external dedupArray: array<string> => array<string> = "dedupArray"

let normalizeLanguageTagToTwoLetterCode = tag =>
  Bcp47.parse(tag).language->Null.toOption->Option.getOr(tag)

let normalizePostLanguage = lang =>
  lang
  ->String.split(",")
  ->Array.map(normalizeLanguageTagToTwoLetterCode)
  ->Array.filter(code => code !== "")
  ->Array.join(",")

module Copies: {
  let state: PersistedSchema.t => PersistedSchema.t
  let language: PersistedSchema.languagePrefs => PersistedSchema.languagePrefs
} = {
  // Native Babel lowers object spread to assign; web preserves native spread
  // semantics. Retain forward-compatible fields present in validated storage.
  external stateFromFields: dict<unknown> => PersistedSchema.t = "%identity"
  external languageFromFields: dict<unknown> => PersistedSchema.languagePrefs = "%identity"

  let state = value =>
    if AppEnv.isWeb {
      let fields = dict{}
      JsObject.copyOwnEnumerableTo(fields, value)
      stateFromFields(fields)
    } else {
      JsObject.copy(value)
    }

  let language = value =>
    if AppEnv.isWeb {
      let fields = dict{}
      JsObject.copyOwnEnumerableTo(fields, value)
      languageFromFields(fields)
    } else {
      JsObject.copy(value)
    }
}

// Only mutate freshly copied records; never update the existing stored state.
@set
external setPrimaryLanguage: (PersistedSchema.languagePrefs, string) => unit = "primaryLanguage"

@set
external setContentLanguages: (PersistedSchema.languagePrefs, array<string>) => unit =
  "contentLanguages"

@set external setPostLanguage: (PersistedSchema.languagePrefs, string) => unit = "postLanguage"

@set
external setPostLanguageHistory: (PersistedSchema.languagePrefs, array<string>) => unit =
  "postLanguageHistory"

@set
external setLanguagePrefs: (PersistedSchema.t, PersistedSchema.languagePrefs) => unit =
  "languagePrefs"

let normalizeData = data => {
  let next = Copies.state(data)
  NativeControl.tryCatchSync(
    () => {
      let lang = Copies.language(next.languagePrefs)
      setPrimaryLanguage(lang, normalizeLanguageTagToTwoLetterCode(lang.primaryLanguage))
      setContentLanguages(
        lang,
        lang.contentLanguages->Array.map(normalizeLanguageTagToTwoLetterCode)->dedupArray,
      )
      setPostLanguage(lang, normalizePostLanguage(lang.postLanguage))
      setPostLanguageHistory(
        lang,
        lang.postLanguageHistory->Array.map(normalizePostLanguage)->dedupArray,
      )
      setLanguagePrefs(next, lang)
    },
    reason =>
      logError(
        "persisted state: failed to normalize language prefs",
        {safeMessage: JsPromise.rawMessage(reason)},
      ),
  )
  next
}

let withValue = (state, key, value) => {
  let next = Copies.state(state)
  PersistedSchema.set(next, key, value)
  next
}
