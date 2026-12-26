module Style = NativeStyle

type topic = {value: string}
type replyRef = {uri: string}
type reply = {root: Nullable.t<replyRef>, parent: Nullable.t<replyRef>}

type postRecord = {
  text: string,
  facets: option<array<SdkRichText.facet>>,
  langs: Nullable.t<array<string>>,
  topic: Nullable.t<topic>,
  reply: Nullable.t<reply>,
}

type threadgateRecord
type threadgateView = {record: unknown}
@get external threadgate: RescriptAtproto.PostView.t => Nullable.t<threadgateView> = "threadgate"
@get external threadgatePresent: RescriptAtproto.PostView.t => threadgateView = "threadgate"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external postSchema: LexiconBindings.schema<postRecord> = "post"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external threadgateSchema: LexiconBindings.schema<threadgateRecord> = "threadgate"

type reasonRepost

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external reasonRepostSchema: LexiconBindings.schema<reasonRepost> = "reasonRepost"

@get external checkedThreadgateRecord: threadgateView => threadgateRecord = "record"

type account = {did: string}
type session = {currentAccount: Nullable.t<account>}
@module("#/state/session") external useSession: unit => session = "useSession"
type paletteColors = {border: string}
type palette = {colors: paletteColors}
@module("#/lib/hooks/usePalette") external usePalette: [#default] => palette = "usePalette"
type themeSelection = {light: string, dim: string, dark: string}
@module("#/alf") external selectColor: (string, themeSelection) => string = "select"
@module("#/alf") @scope("atoms") external mb2xs: Style.t = "mb_2xs"
@module("#/lib/constants") external maxPostLines: int = "MAX_POST_LINES"

@module("#/analytics") @scope("Features")
external knownLikersFeature: string = "PostFeedKnownLikersEnable"

@module("#/features/liveNow")
external useActorStatus: ProfileModeration.view => LiveStatusTypes.status = "useActorStatus"

// Local typed projections preserve the complete SDK-owned post object in
// existing app APIs without reconstructing the viewer or author records.
external knownLikersPost: RescriptAtproto.PostView.t => KnownLikers.post = "%identity"

type threadgateProps = {threadgateRecord: Nullable.t<threadgateRecord>}

@module("#/state/threadgate-hidden-replies")
external useMergedThreadgateHiddenReplies: threadgateProps => Set.t<string> =
  "useMergedThreadgateHiddenReplies"

type userSource = {@as("type") kind: [#user], did: Nullable.t<string>}

// Additional moderation causes are a narrower app-created source shape.
// Keep the absent list/label fields absent, as in the original JS object.
@obj
external replyHiddenCause: (
  ~\"type": [#"reply-hidden"],
  ~source: userSource,
  ~priority: int,
) => UseModerationCauseDescription.cause = ""

type replyTo = {
  uri: string,
  cid: string,
  text: string,
  author: ProfileModeration.view,
  embed: unknown,
  moderation: ProfileModeration.decision,
  langs: Nullable.t<array<string>>,
}

type replyParams = {replyTo: replyTo, logContext: [#PostReply]}
type composer = {openComposer: replyParams => unknown}

@module("#/lib/hooks/useOpenComposer")
external useOpenComposer: unit => composer = "useOpenComposer"

type metricData = {
  uri: string,
  authorDid: string,
  logContext: [#FeedItem],
  feedDescriptor: Nullable.t<string>,
}

@send external metric: (PostUi.analytics, string, metricData) => unknown = "metric"

@module("#/state/queries/profile")
external unstableCacheProfileView: (ReactQuery.client, ProfileModeration.view) => unknown =
  "unstableCacheProfileView"

module PreviewableUserAvatar = {
  type props = {
    size: float,
    profile: ProfileModeration.view,
    moderation: ProfileModeration.ui,
    @as("type") kind: [#labeler | #user],
    onBeforePress: unit => unit,
    live: bool,
  }

  @module("#/view/com/util/UserAvatar")
  external make: React.component<props> = "PreviewableUserAvatar"
}

module PostControls = {
  type props = {
    post: RescriptAtproto.PostView.t,
    record: postRecord,
    richText: SdkRichText.t,
    onPressReply: unit => unit,
    logContext: [#FeedItem],
    threadgateRecord: Nullable.t<threadgateRecord>,
    postNumbering: Nullable.t<ThreadItemPostNumber.numbering>,
    onShowLess: Nullable.t<FeedFeedbackQueue.interaction => unit>,
  }

  @module("#/components/PostControls") external make: React.component<props> = "PostControls"
}

module TranslatedPost = {
  type props = {hideTranslateLink: bool, post: RescriptAtproto.PostView.t}
  @module("#/components/Post/Translated") external make: React.component<props> = "TranslatedPost"
}

module DiscoverDebug = {
  type props = {feedContext: Nullable.t<string>}

  @module("#/components/PostControls/DiscoverDebug")
  external make: React.component<props> = "DiscoverDebug"
}

@get
external rawSendInteraction: FeedFeedback.state => FeedFeedbackQueue.interaction => unknown =
  "sendInteraction"

@get external nullableRecord: RescriptAtproto.PostView.t => Nullable.t<postRecord> = "record"

type sourceRecord = {
  post: RescriptAtproto.PostView.t,
  reason: unknown,
  feedContext: Nullable.t<string>,
  reqId: Nullable.t<string>,
}

type sourceInput = {feedSourceInfo: Nullable.t<FeedSourceInfo.t>, post: sourceRecord}

@module("#/features/feedFeedback/postSource")
external stashPostSource: sourceInput => unit = "stashPostSource"

// These app-local projections preserve explicit raw optional props and the
// original JSX evaluation order rather than converting SDK objects to options.
type contentHiderProps = {
  testID: string,
  modui: ProfileModeration.ui,
  ignoreMute: bool,
  childContainerStyle: Style.t,
  children: array<React.element>,
}

@module("#/components/moderation/ContentHider")
external contentHider: React.component<contentHiderProps> = "ContentHider"

type alertsProps = {
  post: RescriptAtproto.PostView.t,
  modui: ProfileModeration.ui,
  style: Style.t,
  additionalCauses: array<UseModerationCauseDescription.cause>,
}

@module("#/components/moderation/PostAlerts")
external postAlerts: React.component<alertsProps> = "PostAlerts"

type richProps = {
  enableTags: bool,
  testID: string,
  value: SdkRichText.t,
  numberOfLines: Nullable.t<float>,
  style: Style.t,
  authorHandle: string,
  shouldProxyLinks: bool,
  suffixOffset: float,
  suffix: React.element,
}

@module("#/components/RichText") external richText: React.component<richProps> = "RichText"

type embedProps = {
  embed: unknown,
  moderation: ProfileModeration.decision,
  onOpen: unit => unit,
  viewContext: PostEmbed.viewContext,
  post: RescriptAtproto.PostView.t,
  feedDescriptor: Nullable.t<string>,
}

@module("#/components/Post/Embed/PostEmbed") external embed: React.component<embedProps> = "Embed"
type showMoreProps = {style: Style.t, onPress: unit => unit}

@module("#/components/Post/ShowMoreTextButton")
external showMore: React.component<showMoreProps> = "ShowMoreTextButton"

type reasonProps = {
  reason: PostFeedReason.reason,
  moderation: ProfileModeration.decision,
  onOpenReposter: unit => unit,
}

@module("./PostFeedReason") external postReason: React.component<reasonProps> = "PostFeedReason"

type metaProps = {
  author: ProfileModeration.view,
  moderation: ProfileModeration.decision,
  timestamp: string,
  editedAt: Nullable.t<string>,
  topic: Nullable.t<string>,
  postHref: string,
  postUri: string,
  onOpenAuthor: unit => unit,
}

@module("#/view/com/util/PostMeta") external postMeta: React.component<metaProps> = "PostMeta"

type repliedProps = {
  parentAuthor: Nullable.t<PostRepliedTo.profile>,
  isParentBlocked: Nullable.t<bool>,
  isParentNotFound: Nullable.t<bool>,
}

@module("#/components/Post/PostRepliedTo")
external repliedTo: React.component<repliedProps> = "PostRepliedTo"

// Standalone post presentation uses the same SDK values but intentionally
// omits feed-only props (rather than passing extra undefined fields).
@get external checkedRecord: RescriptAtproto.PostView.t => postRecord = "record"
@get external presentReply: postRecord => reply = "reply"
@get external presentRoot: reply => replyRef = "root"

type standaloneAvatarProps = {
  size: float,
  profile: ProfileModeration.view,
  moderation: ProfileModeration.ui,
  @as("type") kind: [#labeler | #user],
}

@module("#/view/com/util/UserAvatar")
external standaloneAvatar: React.component<standaloneAvatarProps> = "PreviewableUserAvatar"

type standaloneMetaProps = {
  author: ProfileModeration.view,
  moderation: ProfileModeration.decision,
  timestamp: string,
  editedAt: Nullable.t<string>,
  topic: Nullable.t<string>,
  postHref: string,
  postUri: string,
}

@module("#/view/com/util/PostMeta")
external standaloneMeta: React.component<standaloneMetaProps> = "PostMeta"

type standaloneHiderProps = {
  modui: ProfileModeration.ui,
  style: Style.t,
  childContainerStyle: Style.t,
  children: array<React.element>,
}

@module("#/components/moderation/ContentHider")
external standaloneHider: React.component<standaloneHiderProps> = "ContentHider"

type standaloneAlertsProps = {
  post: RescriptAtproto.PostView.t,
  modui: ProfileModeration.ui,
  style: Style.t,
}

@module("#/components/moderation/PostAlerts")
external standaloneAlerts: React.component<standaloneAlertsProps> = "PostAlerts"

type standaloneRichProps = {
  enableTags: bool,
  testID: string,
  value: SdkRichText.t,
  numberOfLines: Nullable.t<float>,
  style: Style.t,
  authorHandle: string,
  shouldProxyLinks: bool,
}

@module("#/components/RichText")
external standaloneRich: React.component<standaloneRichProps> = "RichText"

type standaloneEmbedProps = {
  embed: unknown,
  moderation: ProfileModeration.decision,
  viewContext: PostEmbed.viewContext,
  post: RescriptAtproto.PostView.t,
}

@module("#/components/Post/Embed/PostEmbed")
external standaloneEmbed: React.component<standaloneEmbedProps> = "Embed"

type standaloneControlsProps = {
  post: RescriptAtproto.PostView.t,
  record: postRecord,
  richText: SdkRichText.t,
  onPressReply: unit => unit,
  logContext: [#Post],
}

@module("#/components/PostControls")
external standaloneControls: React.component<standaloneControlsProps> = "PostControls"

type replyAuthorProps = {parentAuthor: string}

@module("#/components/Post/PostRepliedTo")
external replyAuthor: React.component<replyAuthorProps> = "PostRepliedTo"
