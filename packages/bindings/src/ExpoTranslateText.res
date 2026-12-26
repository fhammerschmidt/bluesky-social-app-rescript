@unboxed type textOrTexts = Text(string) | Texts(array<string>)

@unboxed
type translatedTexts = SingleText(string) | MultipleTexts(array<string>) | ByKey(dict<textOrTexts>)

type request = {
  input: translatedTexts,
  targetLangCode?: string,
  sourceLangCode?: string,
  requireCharging?: bool,
  requiresWifi?: bool,
}

type result = {
  translatedTexts: translatedTexts,
  targetLanguage: string,
  sourceLanguage: Nullable.t<string>,
}

@module("@bsky.app/expo-translate-text")
external onTranslateTask: request => promise<result> = "onTranslateTask"

@obj
external textRequest: (
  ~input: string,
  ~targetLangCode: string,
  ~sourceLangCode: Nullable.t<string>,
) => request = ""

@get external translatedTexts: result => translatedTexts = "translatedTexts"
@get external targetLanguage: result => string = "targetLanguage"
@get external sourceLanguage: result => Nullable.t<string> = "sourceLanguage"
// A single-string request checks the raw result's kind first. Keep the second
// native property read separate, as in the original result validation.
@get external singleTranslation: result => string = "translatedTexts"
