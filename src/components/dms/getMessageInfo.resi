type messageInfo = {
  message: Null.t<string>,
  sentAt: string,
  reportableMessage: option<DmLexicon.message>,
  isBlockedMessage: bool,
}

type blockedInput = {
  did: option<string>,
  members: array<Bindings.ProfileModeration.view>,
  primaryProfile?: Bindings.ProfileModeration.view,
}

type input = {
  convo: DmLexicon.convo,
  currentAccountDid: option<string>,
  primaryProfile?: Bindings.ProfileModeration.view,
  i18n: Bindings.Lingui.i18n,
}

let isDidBlockedInConvo: blockedInput => bool
let senderDid: Nullable.t<DmLexicon.sender> => option<string>
let displayName: (array<Bindings.ProfileModeration.view>, option<string>) => option<string>
let getMessageInfo: input => Null.t<messageInfo>
