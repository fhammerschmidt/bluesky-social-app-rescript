type context = {
  openDeleteMessage: DmLexicon.message => unit,
  openReportMessage: (DmLexicon.message, option<ProfileModeration.view>) => unit,
  openReactions: DmLexicon.message => unit,
}

type props = {children: React.element}
let useMessageDialogs: unit => context
let \"MessageOverlays": React.component<props>

let make: React.component<props>
