// Preserve complete SDK-owned profile and moderation decision objects.
type view
type options = ProfileLinkModeration.options
type decision
type ui
@get external did: view => string = "did"
@get external avatar: view => Nullable.t<string> = "avatar"

@module("@bsky/sdk/moderation")
external moderateNotification: (RescriptAtproto.Notification.t<view>, options) => decision =
  "moderateNotification"

@module("@bsky/sdk/moderation") external moderate: (view, options) => decision = "moderateProfile"
@send external ui: (decision, string) => ui = "ui"
@get external handle: view => string = "handle"
@get @return(nullable) external displayName: view => option<string> = "displayName"
type associated = {labeler: Nullable.t<bool>}
@get external associatedFeedgens: associated => Nullable.t<float> = "feedgens"
@get external associatedStarterPacks: associated => Nullable.t<float> = "starterPacks"
@get external associatedLists: associated => Nullable.t<float> = "lists"
@get @return(nullable) external associated: view => option<associated> = "associated"

type viewer = {following: Nullable.t<string>}
@get external viewer: view => Nullable.t<viewer> = "viewer"

type label = {@as("val") value: string, src: string}
@get external labels: view => Nullable.t<array<label>> = "labels"

type activitySubscription = {post: bool, reply: bool}

@get
external activitySubscription: viewer => Nullable.t<activitySubscription> = "activitySubscription"

@module("@bsky/sdk/moderation")
external moderateStatus: (view, options) => decision = "moderateStatus"

@get external followersCount: view => Nullable.t<float> = "followersCount"
@get external followsCount: view => Nullable.t<float> = "followsCount"
@get external postsCount: view => Nullable.t<float> = "postsCount"
@get @return(nullable) external pronouns: view => option<string> = "pronouns"
@get external blocking: viewer => Nullable.t<string> = "blocking"
@get external blockedBy: viewer => Nullable.t<bool> = "blockedBy"
@get external followedBy: viewer => Nullable.t<string> = "followedBy"

@get external blur: ui => bool = "blur"

@get external createdAt: view => Nullable.t<string> = "createdAt"

@get
external joinedViaStarterPack: view => Nullable.t<RescriptAtproto.StarterPackView.t<view>> =
  "joinedViaStarterPack"

@get external banner: view => Nullable.t<string> = "banner"
@get external noOverride: ui => bool = "noOverride"

type germ
@get external germShowButtonTo: germ => string = "showButtonTo"
@get external germMessageMeUrl: germ => string = "messageMeUrl"
@get external germ: associated => Nullable.t<germ> = "germ"

type knownFollowers
@get external knownFollowers: viewer => Nullable.t<knownFollowers> = "knownFollowers"
type blockingList
@get external blockingByList: viewer => Nullable.t<blockingList> = "blockingByList"
@get external mutedByList: viewer => Nullable.t<blockingList> = "mutedByList"

type subscription

@get
external associatedActivitySubscription: associated => Nullable.t<subscription> =
  "activitySubscription"

@get external allowSubscriptions: subscription => Nullable.t<string> = "allowSubscriptions"

type labeler
@get external labelerUri: labeler => string = "uri"
@get external labelerCid: labeler => string = "cid"
type labelerViewer
@get @return(nullable) external labelerViewer: labeler => option<labelerViewer> = "viewer"
@get @return(nullable) external labelerLike: labelerViewer => option<string> = "like"
@get external labelerLikeCount: labeler => Nullable.t<float> = "likeCount"
@get external labelerCreator: labeler => view = "creator"

@get external followers: knownFollowers => array<view> = "followers"
@get external knownFollowersCount: knownFollowers => float = "count"
@get @return(nullable) external description: view => option<string> = "description"
@get external alert: ui => Nullable.t<bool> = "alert"

@module("@bsky/sdk/moderation")
external moderateUserList: (RescriptAtproto.Graph.listView, options) => decision =
  "moderateUserList"

@get external listItemProfile: RescriptAtproto.Graph.listItemView => view = "subject"

@module("react")
external useEmptyProfileState: unit => (option<view>, view => unit) = "useState"

@get external listCreatorProfile: RescriptAtproto.Graph.listView => view = "creator"

@get external feedCreatorProfile: RescriptAtproto.FeedView.t => view = "creator"

@module("@bsky/sdk/moderation")
external moderateFeedGenerator: (RescriptAtproto.FeedView.t, Nullable.t<options>) => decision =
  "moderateFeedGenerator"

@get external filter: ui => bool = "filter"

type filterCause
@get external alerts: ui => array<filterCause> = "alerts"
@get external informs: ui => array<filterCause> = "informs"
@set external setAlerts: (ui, array<filterCause>) => unit = "alerts"
@set external setBlurs: (ui, array<filterCause>) => unit = "blurs"
@set external setFilters: (ui, array<filterCause>) => unit = "filters"
@set external setInforms: (ui, array<filterCause>) => unit = "informs"
@get external blurs: ui => array<filterCause> = "blurs"
@get external filters: ui => array<filterCause> = "filters"
@get external causeType: filterCause => string = "type"

@module("@bsky/sdk/moderation")
external moderateUserListOptional: (
  RescriptAtproto.Graph.listView,
  Nullable.t<options>,
) => decision = "moderateUserList"

@get external listItemSubjectProfile: RescriptAtproto.Graph.listItemView => view = "subject"

@module("@bsky/sdk/moderation") @scope("ModerationDecision") @variadic
external merge: array<option<decision>> => decision = "merge"

@module("@bsky/sdk/moderation") @variadic
external mergeUi: array<option<ui>> => ui = "mergeModUIResults"

@get external mutedOnlyReposts: viewer => Nullable.t<bool> = "mutedOnlyReposts"

@get external following: viewer => Nullable.t<string> = "following"
@get external muted: viewer => Nullable.t<bool> = "muted"

type verificationEntry = {uri: string, issuer: string, isValid: bool, createdAt: string}

type verification = {
  verifications: array<verificationEntry>,
  verifiedStatus: string,
  trustedVerifierStatus: string,
}

@get external verification: view => Nullable.t<verification> = "verification"

@get
external verificationEntries: verification => Nullable.t<array<verificationEntry>> = "verifications"

type chatPreferences = {allowIncoming: Nullable.t<string>, allowGroupInvites: Nullable.t<string>}
@get external rawAssociated: view => Nullable.t<associated> = "associated"
@get external associatedChat: associated => Nullable.t<chatPreferences> = "chat"

@get external blocked: decision => bool = "blocked"
type blockCause = {@as("type") kind: [#blocking | #"blocked-by" | #"block-other"]}
@get @return(nullable) external blockCause: decision => option<blockCause> = "blockCause"

@get external causes: decision => array<filterCause> = "causes"
@set external setCauses: (decision, array<filterCause>) => unit = "causes"

@get external labelerReasonTypes: labeler => Nullable.t<array<string>> = "reasonTypes"

@get external labelerSubjectTypes: labeler => option<array<string>> = "subjectTypes"
@get external labelerSubjectCollections: labeler => option<array<string>> = "subjectCollections"
@get external inform: ui => bool = "inform"

@get @return(nullable)
external pinnedPost: view => option<BskyProfile.strongRef> = "pinnedPost"
