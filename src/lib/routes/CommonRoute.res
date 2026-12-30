// The public common-destination contract keeps each route coupled to its own
// parameters. Its tagged representation is the exact React Navigation
// {name, params} object, including undefined for routes without parameters.
type named = {name: string}
type namedRecord = {name: string, rkey: string}
type activityList = {uris: string}
type inbox = {tab?: [#reports | #account], status?: [#"open"]}
type reportDetails = {moderationService: string, id: string}
type noticeDetails = {moderationService: string, subject: string}
type profile = {name: string, hideBackButton?: bool, tab?: string}

type searchFilters = {
  author?: string,
  mentions?: string,
  domain?: string,
  url?: string,
  tag?: string,
  excludeAuthor?: string,
  excludeMentions?: string,
  excludeDomain?: string,
  excludeUrl?: string,
  excludeTag?: string,
  lang?: string,
  since?: string,
  until?: string,
  replies?: string,
  media?: string,
  video?: string,
  following?: string,
  from?: string,
}

type search = {...searchFilters, q?: string, tab?: [#user | #profile | #feed | #latest]}
type profileSearch = {...search, name: string}

type postImage = {
  ...namedRecord,
  mode?: [#story | #image],
  opThreadPostIndex?: float,
  opThreadPostCount?: float,
}

type customFeed = {...namedRecord, feedCacheKey?: [#discover | #explore]}
type debug = {story?: string}
type hashtag = {tag: string, author?: string}
type topicFeed = {value?: string}
@unboxed type accept = | @as(true) Accept

type conversation = {
  conversation: string,
  embed?: string,
  embedSource?: [#recentChat | #chatSearch],
  text?: string,
  accept?: accept,
}

type conversationRef = {conversation: string}
type notificationsActivity = {posts: string}
type starterPack = {rkey: string, name: string, new?: bool}
type starterPackShort = {code: string}
type starterPackWizard = {fromDialog?: bool, targetDid?: string, onSuccess?: unit => unit}
type starterPackEdit = {rkey?: string}

@tag("name")
type t =
  | NotFound({params: unit})
  | Atmosphere({params: unit})
  | AtmosphereActivityList({params: activityList})
  | Lists({params: unit})
  | Moderation({params: unit})
  | ModerationInbox({params: inbox})
  | ModerationInboxSettings({params: unit})
  | ModerationInboxReportDetails({params: reportDetails})
  | ModerationInboxNoticeDetails({params: noticeDetails})
  | ModerationModlists({params: unit})
  | ModerationMutedAccounts({params: unit})
  | ModerationBlockedAccounts({params: unit})
  | ModerationInteractionSettings({params: unit})
  | ModerationVerificationSettings({params: unit})
  | Settings({params: unit})
  | Profile({params: profile})
  | ProfileFollowers({params: named})
  | ProfileFollows({params: named})
  | ProfileKnownFollowers({params: named})
  | ProfileSearch({params: profileSearch})
  | ProfileList({params: namedRecord})
  | PostThread({params: namedRecord})
  | PostLikedBy({params: namedRecord})
  | PostRepostedBy({params: namedRecord})
  | PostQuotes({params: namedRecord})
  | PostImage({params: postImage})
  | PostEditHistory({params: namedRecord})
  | CustomFeed({params: customFeed})
  | CustomFeedLikedBy({params: namedRecord})
  | ProfileLabelerLikedBy({params: named})
  | Debug({params: option<debug>})
  | DebugMod({params: unit})
  | SharedPreferencesTester({params: unit})
  | Log({params: unit})
  | Support({params: unit})
  | PrivacyPolicy({params: unit})
  | TermsOfService({params: unit})
  | CommunityGuidelines({params: unit})
  | CopyrightPolicy({params: unit})
  | LanguageSettings({params: unit})
  | AppPasswords({params: unit})
  | SavedFeeds({params: unit})
  | PreferencesFollowingFeed({params: unit})
  | PreferencesThreads({params: unit})
  | PreferencesExternalEmbeds({params: unit})
  | AccessibilitySettings({params: unit})
  | AppearanceSettings({params: unit})
  | BetaFeaturesSettings({params: unit})
  | AccountSettings({params: unit})
  | AutomationLabelSettings({params: unit})
  | PrivacyAndSecuritySettings({params: unit})
  | ActivityPrivacySettings({params: unit})
  | ContentAndMediaSettings({params: unit})
  | NotificationSettings({params: unit})
  | ActivityNotificationSettings({params: unit})
  | InterestsSettings({params: unit})
  | AboutSettings({params: unit})
  | AppIconSettings({params: unit})
  | FindContactsSettings({params: unit})
  | InviteScanner({params: unit})
  | Search({params: search})
  | Hashtag({params: hashtag})
  | TopicFeed({params: topicFeed})
  | MessagesConversation({params: conversation})
  | MessagesConversationSettings({params: conversationRef})
  | MessagesJoinRequests({params: conversationRef})
  | MessagesSettings({params: unit})
  | MessagesInbox({params: unit})
  | NotificationsActivityList({params: notificationsActivity})
  | LegacyNotificationSettings({params: unit})
  | Feeds({params: unit})
  | Start({params: namedRecord})
  | StarterPack({params: starterPack})
  | StarterPackShort({params: starterPackShort})
  | StarterPackWizard({params: starterPackWizard})
  | StarterPackEdit({params: starterPackEdit})
  | VideoFeed({params: VideoFeedSource.t})
  | Bookmarks({params: unit})
  | FindContactsFlow({params: unit})

// Only the foreign navigation dispatcher needs to erase the route's payload.
module Runtime = {
  @get external name: t => string = "name"
  @get external params: t => unknown = "params"
}

// Keep the native method's original one- or two-argument shape. The only
// erased value is the parameter object at this foreign dispatch boundary.
let navigate = (navigation, destination) => {
  let name = Runtime.name(destination)
  let params = Runtime.params(destination)
  if typeof(params) === #undefined {
    ReactNavigation.navigate(navigation, name)
  } else {
    ReactNavigation.navigateWithParams(navigation, name, params)
  }
}
