module PostView = RescriptAtproto.PostView

type item = {
  value: ThreadPostPresentation.value,
  uri: string,
  moderation: ProfileModeration.decision,
}

type rule = {@as("$type") kind: string}
@get external rules: PostPresentationUi.threadgateRecord => Nullable.t<array<rule>> = "allow"

type actorStatus = {isActive: bool}

@module("#/features/liveNow")
external useActorStatus: ProfileModeration.view => actorStatus = "useActorStatus"

@module("#/analytics") @scope("Features") external topicsEnable: string = "TopicsEnable"

@module("#/analytics") @scope("Features")
external knownLikersFeature: string = "PostThreadKnownLikersEnable"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: (unit => unit) => unit => unit = "useNonReactiveCallback"

type metricData = {
  uri: string,
  authorDid: string,
  logContext: [#PostThreadItem],
  feedDescriptor: Nullable.t<string>,
}

@send external metric: (PostUi.analytics, string, metricData) => unknown = "metric"

module ProfileHoverCard = {
  type props = {did: string, style: NativeStyle.t, children: React.element}

  @module("#/components/ProfileHoverCard")
  external make: React.component<props> = "ProfileHoverCard"
}

module StatLink = {
  type props = {to: string, label: string, children: React.element}
  @module("#/components/Link") external make: React.component<props> = "Link"
}

module KnownLikers = {
  type props = {post: PostView.t, feature: string, outerStyle: NativeStyle.t}
  @module("#/components/Post/KnownLikers") external make: React.component<props> = "KnownLikers"
}

@obj
external richProps: (
  ~enableTags: bool,
  ~selectable: bool,
  ~value: SdkRichText.value,
  ~style: NativeStyle.t,
  ~authorHandle: string,
  ~shouldProxyLinks: bool,
  ~suffixOffset: float,
  ~suffix: React.element,
) => RichText.props = ""

@obj
external embedProps: (
  ~embed: unknown,
  ~moderation: ProfileModeration.decision,
  ~viewContext: PostEmbed.viewContext,
  ~onOpen: unit => unit,
  ~post: PostView.t,
  ~feedDescriptor: Nullable.t<string>,
) => PostEmbed.embedProps = ""

@obj
external controlProps: (
  ~big: bool,
  ~post: PostView.t,
  ~record: PostPresentationUi.postRecord,
  ~richText: SdkRichText.t,
  ~onPressReply: unit => unit,
  ~logContext: PostControls.logContext,
  ~threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  ~postNumbering: Nullable.t<ThreadItemPostNumber.numbering>,
) => PostControls.props = ""
