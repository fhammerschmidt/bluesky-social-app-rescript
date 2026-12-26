type translator = Lingui.descriptor => string
type queue = unit => promise<unknown>

type metricContext = {
  analytics: PostUi.analytics,
  postUri: string,
  postAuthor: ProfileModeration.view,
  logContext: BookmarkButton.logContext,
  feedFeedback: FeedFeedback.state,
}

type account = {did: string, handle: string}
type deleteInput = {uri: string}
type quoteEmbed = {uri: RescriptAtproto.AtUri.uriString, isDetached: bool, isOwnedByViewer: bool}

type quoteInput = {
  post: RescriptAtproto.PostView.t,
  quoteUri: RescriptAtproto.AtUri.uriString,
  action: [#detach | #reattach],
}

type replyInput = {postUri: string, replyUri: string, action: [#hide | #show]}

let makeDelete: (
  translator,
  deleteInput => promise<unknown>,
  string,
  ReactNavigation.navigation,
  Nullable.t<account>,
  bool,
  ProfileModeration.view,
  string,
) => unit => unit

let makeThreadMute: (metricContext, translator, bool, queue, queue) => unit => unit

let makeQuoteToggle: (
  translator,
  RescriptAtproto.PostView.t,
  Nullable.t<quoteEmbed>,
  quoteInput => promise<unknown>,
) => unit => promise<unit>

let makeReplyToggle: (
  translator,
  PostUi.analytics,
  string,
  string,
  bool,
  bool,
  replyInput => promise<unknown>,
) => unit => promise<unit>

let makeBlock: (
  metricContext,
  translator,
  FeedFeedback.itemFeedback,
  queue,
) => unit => promise<unit>

let makeMute: (
  metricContext,
  translator,
  FeedFeedback.itemFeedback,
  queue,
  queue,
) => unit => promise<unit>

let postMetric: (metricContext, string) => unit
