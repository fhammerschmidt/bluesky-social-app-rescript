type copy = {emptyMessage: string, shortTitle: string, title: string}
type topic = {displayName: string, description: Nullable.t<string>, destination: string}
type snapshot = {emptyMessage: string, shortTitle: string, title: string, topics: array<topic>}

type backgroundConfig = {
  contentLanguages: array<string>,
  interests: string,
  mutedWords: array<MutedWords.word>,
  copy: copy,
}

@module("#/logger") @scope("logger")
external logError: (string, {"safeMessage": JsPromise.reason}) => unit = "error"

let widgetName = "TrendingTopicsWidget"
