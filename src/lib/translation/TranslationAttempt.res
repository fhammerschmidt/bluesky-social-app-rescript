@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/env") external isIos: bool = "IS_IOS"
let sameAsSourceLanguage = "Translation result is the same as the source text."
let emptyResult = "Translation result is empty."
type result = {translatedText: string, targetLanguage: string, sourceLanguage: Nullable.t<string>}

// Android only supports two-character codes. On iOS keep the device's
// regional language variant when it matches one of the requested base codes.
let attemptTranslation = async (input, targetLangCodeOriginal, sourceLangCodeOriginal) => {
  let targetLangCode = isAndroid
    ? targetLangCodeOriginal->String.split("-")->Array.getUnsafe(0)
    : targetLangCodeOriginal
  let sourceLangCode = if isAndroid {
    switch sourceLangCodeOriginal {
    | Nullable.Value(source) => Nullable.make(source->String.split("-")->Array.getUnsafe(0))
    | _ => Nullable.undefined
    }
  } else {
    sourceLangCodeOriginal
  }
  let targetLangCode = if isIos {
    let primaryLanguageTag = switch JsArray.getNullable(ExpoLocalization.getLocales(), 0) {
    | Nullable.Value(locale) => Nullable.make(locale.languageTag)
    | _ => Nullable.undefined
    }
    switch targetLangCodeOriginal {
    | "en" | "es" | "pt" | "zh" =>
      switch primaryLanguageTag {
      | Nullable.Value(tag)
        if JsValue.isTruthy(tag) && String.startsWith(tag, targetLangCodeOriginal) => tag
      | _ => targetLangCode
      }
    | _ => targetLangCode
    }
  } else {
    targetLangCode
  }
  let result = await ExpoTranslateText.onTranslateTask(
    ExpoTranslateText.textRequest(~input, ~targetLangCode, ~sourceLangCode),
  )
  let translatedText = switch ExpoTranslateText.translatedTexts(result) {
  | ExpoTranslateText.SingleText(_) => ExpoTranslateText.singleTranslation(result)
  | _ => ""
  }
  if translatedText == input {
    JsExn.throw(JsError.make(sameAsSourceLanguage))
  }
  if translatedText == "" {
    JsExn.throw(JsError.make(emptyResult))
  }
  let targetLanguage = ExpoTranslateText.targetLanguage(result)
  let sourceLanguage = switch ExpoTranslateText.sourceLanguage(result) {
  | Nullable.Value(_) as source => source
  | _ =>
    switch sourceLangCode {
    | Nullable.Value(_) => sourceLangCode
    | _ => TranslationLanguage.guessLanguage(input)->Null.asNullable
    }
  }
  {translatedText, targetLanguage, sourceLanguage}
}
