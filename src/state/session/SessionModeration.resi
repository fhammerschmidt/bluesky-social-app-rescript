type moderationSession = {
  appviewClient: RescriptAtproto.Client.t,
  chatClient: RescriptAtproto.Client.t,
}

let saveLabelers: (string, array<string>) => unit
let readLabelers: string => option<array<string>>
let applyLabelersToClient: (RescriptAtproto.Client.t, array<string>) => unit
let configureModerationForGuest: unit => unit
let configureModerationForAccount: (moderationSession, SessionAccount.t) => unit
