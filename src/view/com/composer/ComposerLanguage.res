module V = Bindings.JsValue

@module("#/state/preferences/languages")
external toPostLanguages: string => array<string> = "toPostLanguages"

type session = {
  currentLanguages: array<string>,
  replyToLanguages: array<string>,
  setSelectedPostLanguage: Null.t<string> => unit,
  onSelectLanguage: string => unit,
  languageNudgeAt: float,
  onLanguageNudge: unit => unit,
}

let useComposerLanguage = (primaryLanguage, replyLanguages): session => {
  let (selectedPostLanguage, setSelectedPostLanguage) = Bindings.ReactState.useNullStringState(
    Null.null,
  )
  let (replyToLanguages, setReplyToLanguages) = Bindings.ReactState.useStringArrayState(
    switch replyLanguages {
    | Some(languages) if V.isTruthy(languages) => languages
    | _ => []
    },
  )
  let currentLanguages = React.useMemo2(() =>
    switch selectedPostLanguage {
    | Null.Value(language) if V.isTruthy(language) => toPostLanguages(language)
    | _ => [primaryLanguage]
    }
  , (selectedPostLanguage, primaryLanguage))
  let onSelectLanguage = language => {
    setSelectedPostLanguage(Null.make(language))
    setReplyToLanguages([])
  }
  let (languageNudgeAt, setLanguageNudgeAt) = React.useState(() => 0.)
  let onLanguageNudge = () => {
    let now = Date.now()
    setLanguageNudgeAt(prev => now -. prev > 10000. ? now : prev)
  }
  {
    currentLanguages,
    replyToLanguages,
    setSelectedPostLanguage,
    onSelectLanguage,
    languageNudgeAt,
    onLanguageNudge,
  }
}
