type messageInfo = {
  message: Null.t<string>,
  sentAt: string,
  reportableMessage: option<DmLexicon.message>,
  isBlockedMessage: bool,
}

type blockedInput = {
  did: option<string>,
  members: array<ProfileModeration.view>,
  primaryProfile?: ProfileModeration.view,
}

type input = {
  convo: DmLexicon.convo,
  currentAccountDid: option<string>,
  primaryProfile?: ProfileModeration.view,
  i18n: Lingui.i18n,
}

let isDidBlockedInConvo: blockedInput => bool
let senderDid: Nullable.t<DmLexicon.sender> => option<string>
let displayName: (array<ProfileModeration.view>, option<string>) => option<string>
let getMessageInfo: input => Null.t<messageInfo>
