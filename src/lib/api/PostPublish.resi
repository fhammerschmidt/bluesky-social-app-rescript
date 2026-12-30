type options = {
  thread: ComposerDraftTypes.thread,
  includeTopics: bool,
  replyTo?: string,
  onStateChange?: string => unit,
  langs?: array<string>,
  appviewClient: RescriptAtproto.Client.t,
  chatClient: RescriptAtproto.Client.t,
  pdsClient: RescriptAtproto.Client.t,
}

type posted = {uris: array<string>}

@module("./ReplyDeletedError") @instanceOf("ReplyDeletedError")
type replyDeletedError = private JsError.t

let post: (ReactQuery.client, options) => promise<posted>
