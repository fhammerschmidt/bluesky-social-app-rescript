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
type quoteEmbed = PostgateEmbeds.quoteEmbed

type quoteInput = Postgate.quoteInput

type replyInput = Threadgate.visibilityInput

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
  quoteInput => promise<unit>,
) => unit => promise<unit>

let makeReplyToggle: (
  translator,
  PostUi.analytics,
  string,
  string,
  bool,
  bool,
  replyInput => promise<unit>,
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

let postMetric: (metricContext, MetricEvent.event<PostMetricPayloads.postReference>) => unit

let positionedMetric: (
  metricContext,
  MetricEvent.event<PostMetricPayloads.postWithPosition>,
) => unit
