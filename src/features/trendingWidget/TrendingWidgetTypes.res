type copy = {emptyMessage: string, shortTitle: string, title: string}

type backgroundConfig = {
  contentLanguages: array<string>,
  interests: string,
  mutedWords: array<MutedWords.word>,
  copy: copy,
}

@module("#/logger") @scope("logger")
external logError: (string, {"safeMessage": JsPromise.reason}) => unit = "error"

let widgetName = "TrendingTopicsWidget"
