type props = {
  text: string,
  replyToLanguages: array<string>,
  currentLanguages: array<string>,
  onAcceptSuggestedLanguage: Null.t<string> => unit,
  onNudge?: unit => unit,
}

let make: React.component<props>
let \"SuggestedLanguage": React.component<props>
