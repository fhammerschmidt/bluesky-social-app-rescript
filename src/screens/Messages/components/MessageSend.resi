type postArgs = {uri: string}

type context = {
  appviewClient: RescriptAtproto.Client.t,
  convoState: ConvoStateTypes.activeState,
  getPost: postArgs => promise<option<RescriptAtproto.PostView.t>>,
  getJoinLinkPreview: JoinLinks.singleArgs => promise<option<unknown>>,
  hasSession: bool,
  accountDid: option<string>,
  analytics: PostUi.analytics,
  beforeSend: unit => unit,
}

let send: (
  context,
  string,
  option<MessageInputEmbed.messageEmbedState>,
  option<ConvoStateTypes.message>,
) => promise<unit>
