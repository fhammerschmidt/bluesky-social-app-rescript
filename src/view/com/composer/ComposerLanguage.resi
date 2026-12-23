type session = {
  currentLanguages: array<string>,
  replyToLanguages: array<string>,
  setSelectedPostLanguage: Null.t<string> => unit,
  onSelectLanguage: string => unit,
  languageNudgeAt: float,
  onLanguageNudge: unit => unit,
}

let useComposerLanguage: (string, option<array<string>>) => session
