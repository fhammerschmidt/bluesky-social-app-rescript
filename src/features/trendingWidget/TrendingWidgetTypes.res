type copy = {emptyMessage: string, shortTitle: string, title: string}
type topic = {displayName: string, description: Nullable.t<string>, destination: string}

type layoutProps = {
  emptyMessage?: string,
  shortTitle?: string,
  title?: string,
  topics?: array<topic>,
}

// The separately evaluated native runtime receives JSON; null and omitted
// values both select the existing default layout text.
@get external layoutTopics: layoutProps => Nullable.t<array<topic>> = "topics"
@get external layoutTitle: layoutProps => Nullable.t<string> = "title"
@get external layoutShortTitle: layoutProps => Nullable.t<string> = "shortTitle"
@get external layoutEmptyMessage: layoutProps => Nullable.t<string> = "emptyMessage"

type backgroundConfig = {
  contentLanguages: array<string>,
  interests: string,
  mutedWords: array<MutedWords.word>,
  copy: copy,
}

@module("#/logger") @scope("logger")
external logError: (string, {"safeMessage": JsPromise.reason}) => unit = "error"

let widgetName = "TrendingTopicsWidget"
