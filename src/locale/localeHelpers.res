module PostView = RescriptAtproto.PostView

let code2ToCode3 = lang =>
  if String.length(lang) === 2 {
    switch Languages.mapCode2->Dict.get(lang) {
    | Some(language) if language.code3 !== "" => language.code3
    | _ => lang
    }
  } else {
    lang
  }

let code3ToCode2 = lang =>
  if String.length(lang) === 3 {
    switch Languages.mapCode3->Dict.get(lang) {
    | Some(language) if language.code2 !== "" => language.code2
    | _ => lang
    }
  } else {
    lang
  }

let code3ToCode2Strict = lang =>
  if String.length(lang) === 3 {
    Languages.mapCode3->Dict.get(lang)->Option.map(language => language.code2)
  } else {
    None
  }

let displayNamesCache: Map.t<string, IntlDisplayNames.t> = Map.make()

let getDisplayNames = appLang =>
  switch displayNamesCache->Map.get(appLang) {
  | Some(cached) => cached
  | None =>
    let cached = IntlDisplayNames.make(
      [appLang],
      {kind: #language, fallback: #none, languageDisplay: #standard},
    )
    displayNamesCache->Map.set(appLang, cached)
    cached
  }

let getLocalizedLanguage = (langCode, appLang) =>
  NativeControl.tryCatchSync(
    () =>
      IntlDisplayNames.nameFor(getDisplayNames(appLang), langCode)->Option.filter(text =>
        text !== ""
      ),
    error => IntlDisplayNames.isRangeError(error) ? None : JsExn.throw(error),
  )

@get external rawLangs: unknown => unknown = "langs"
external languageArray: unknown => array<string> = "%identity"

let getPostLanguageTags = (post: PostView.t) => {
  let record = PostView.record(post)
  if (
    LexiconBindings.isType(LexiconBindings.feedPostRecord, record) &&
    JsObject.hasProperty(record, "langs")
  ) {
    let langs = rawLangs(record)
    JsObject.isArray(langs) ? languageArray(langs) : []
  } else {
    []
  }
}

let languageName = (language: Languages.language, appLang) =>
  if !IntlDisplayNames.available() {
    language.name
  } else {
    getLocalizedLanguage(language.code2, appLang)->Option.getOr(language.name)
  }

let codeToLanguageName = (lang2or3, appLang) => {
  let code2 = code3ToCode2(lang2or3)
  switch Languages.mapCode2->Dict.get(code2) {
  | Some(language) => languageName(language, appLang)
  | None => code2
  }
}

@get external rawText: unknown => unknown = "text"

let getPostLanguage = (post: PostView.t) => {
  let candidates = getPostLanguageTags(post)
  let record = PostView.record(post)
  let postText = if JsObject.hasProperty(record, "text") {
    let text = rawText(record)
    typeof(text) === #string ? JsValue.toString(text) : ""
  } else {
    ""
  }
  switch candidates {
  | [language] => Some(language)
  | _ if String.trim(postText) === "" => None
  | _ =>
    let probabilities = Lande.detect(postText)
    let probabilities = if candidates->Array.length > 0 {
      probabilities->Array.filter(((lang, _)) => candidates->Array.includes(code3ToCode2(lang)))
    } else {
      probabilities
    }
    probabilities->Array.get(0)->Option.map(((lang, _)) => code3ToCode2(lang))
  }
}

let isPostInLanguage = (post, targetLangs) =>
  switch getPostLanguage(post) {
  | None | Some("") => true
  | Some(lang) => LanguageMatch.basicFilterMany(lang, targetLangs)->Array.length > 0
  }

let getTranslatorLink = (text, targetLangCode, sourceLanguage) =>
  `https://translate.google.com/?sl=${sourceLanguage
    ->Nullable.toOption
    ->Option.getOr("auto")}&tl=${targetLangCode}&text=${encodeURIComponent(text)}`

// Handles legacy migration for Java devices (Bluesky #4461, ISO 639 legacy codes).
let fixLegacyString = code =>
  switch code {
  | "in" => "id"
  | "iw" => "he"
  | "ji" => "yi"
  | _ => code
  }

let fixLegacyLanguageCode = code =>
  switch code {
  | Null.Value(value) => Null.make(fixLegacyString(value))
  | Null.Null => Null.null
  }

// Historical settings can contain comma-separated post languages rather than
// one supported app locale. Retain the first supported language, default to English.
let sanitizeAppLanguageSetting = appLanguage =>
  appLanguage
  ->String.split(",")
  ->Array.findMap(lang => lang === "" ? None : Languages.parseAppLanguage(fixLegacyString(lang)))
  ->Option.getOr(#en)

// This path deliberately does not normalize legacy codes: language tags must
// already match a supported app translation, in order of preference.
let findSupportedAppLanguage = tags =>
  tags->Array.findMap(tag => tag->Option.flatMap(Languages.parseAppLanguage))->Option.getOr(#en)

let regionNamesCache: Map.t<string, IntlDisplayNames.t> = Map.make()

let getRegionNames = appLang =>
  switch regionNamesCache->Map.get(appLang) {
  | Some(cached) => cached
  | None =>
    let cached = IntlDisplayNames.make([appLang], {kind: #region, fallback: #none})
    regionNamesCache->Map.set(appLang, cached)
    cached
  }

let getLocalizedRegionName = (countryCode, appLang) =>
  NativeControl.tryCatchSync(
    () => IntlDisplayNames.nameFor(getRegionNames(appLang), countryCode),
    error => {
      Console.warn2("Error getting localized region name:", error)
      None
    },
  )

let regionName = (countryCode, appLang) =>
  switch getLocalizedRegionName(countryCode, appLang) {
  | Some(name) if name !== "" => name
  | _ =>
    switch getLocalizedRegionName(countryCode, "en") {
    | Some(name) if name !== "" => name
    | _ => countryCode
    }
  }
