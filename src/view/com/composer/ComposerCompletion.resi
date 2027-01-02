type threadItem = {value: unknown}
type successData = {replyToUri: option<string>, posts: array<threadItem>}
type quote = RescriptAtproto.PostView.t
type account = SessionAccount.t
type navigation = ReactNavigation.navigation

let waitForPublishedThread: (RescriptAtproto.Client.t, string, float) => promise<array<threadItem>>

let complete: (
  RescriptAtproto.Client.t,
  Nullable.t<quote>,
  option<ComposerDraftTypes.postRef>,
  option<string>,
  option<successData>,
  Nullable.t<option<string> => unit>,
  Nullable.t<option<successData> => unit>,
  unit => unit,
  array<ComposerDraftTypes.post>,
  Nullable.t<account>,
  navigation,
  Lingui.i18n,
) => unit
