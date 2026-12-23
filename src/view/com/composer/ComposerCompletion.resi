type threadItem = {value: unknown}
type successData = {replyToUri: option<string>, posts: array<threadItem>}
type quote = {uri: string, quoteCount: Nullable.t<float>}
type account = {handle: Nullable.t<string>}
type navigation

let waitForPublishedThread: (RescriptAtproto.Client.t, string, float) => promise<array<threadItem>>

let complete: (
  RescriptAtproto.Client.t,
  Nullable.t<quote>,
  option<unknown>,
  option<string>,
  option<successData>,
  Nullable.t<option<string> => unknown>,
  Nullable.t<option<successData> => unknown>,
  unit => unknown,
  array<ComposerDraftTypes.post>,
  Nullable.t<account>,
  navigation,
  Bindings.Lingui.i18n,
) => unit
