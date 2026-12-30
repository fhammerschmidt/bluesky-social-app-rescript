type imageEdit = {platform: NativeApi.Platform.os}

type threadgateOpen = {nudged: bool}

type threadgateSave = {hasChanged: bool, persist: bool, replyOptions: string, quotesEnabled: bool}

type opened = {
  logContext: [#Fab | #PostReply | #QuotePost | #ProfileFeed | #Deeplink | #Hashtag | #Other],
  isReply: bool,
  hasQuote: bool,
  hasDraft: bool,
}

type languageSuggestion = {
  os: NativeApi.Platform.os,
  suggestedLanguage: option<string>,
  currentTargetLanguages: array<string>,
  textLength: float,
}

type replyNudge = {replyToLanguage: string, currentTargetLanguages: array<string>}

type languageLangSelectorPressed = {wasNudged: bool}
