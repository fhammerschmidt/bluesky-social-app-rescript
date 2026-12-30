type followContext = [
  | #RecommendedFollowsItem
  | #PostThreadItem
  | #ProfileCard
  | #ProfileHeader
  | #ProfileHeaderSuggestedFollows
  | #ProfileMenu
  | #ProfileHoverCard
  | #AvatarButton
  | #StarterPackProfilesList
  | #FeedInterstitial
  | #PostOnboardingFindFollows
  | #ImmersiveVideo
  | #ExploreSuggestedAccounts
  | #OnboardingSuggestedAccounts
  | #FindContacts
  | #GroupChat
  | #NotificationExpandedProfileCard
  | #NotificationFollowRow
  | #NotificationFollowersTabRow
  | #NotificationContactMatchRow
]

type unfollowContext = [
  | #RecommendedFollowsItem
  | #PostThreadItem
  | #ProfileCard
  | #ProfileHeader
  | #ProfileHeaderSuggestedFollows
  | #ProfileMenu
  | #ProfileHoverCard
  | #Chat
  | #AvatarButton
  | #StarterPackProfilesList
  | #FeedInterstitial
  | #PostOnboardingFindFollows
  | #ImmersiveVideo
  | #ExploreSuggestedAccounts
  | #OnboardingSuggestedAccounts
  | #FindContacts
  | #GroupChat
  | #NotificationExpandedProfileCard
  | #NotificationFollowRow
  | #NotificationFollowersTabRow
  | #NotificationContactMatchRow
]

type follow = {
  logContext: followContext,
  didBecomeMutual: option<bool>,
  followeeClout: option<float>,
  followeeDid: string,
  followerClout: option<float>,
  position?: float,
  contextProfileDid?: string,
}

type followersView = {contextProfileDid: string, isOwnProfile: bool, sort?: [#latest | #top]}

type followersPaginate = {
  contextProfileDid: string,
  itemCount: float,
  page: float,
  sort?: [#latest | #top],
}

type unfollow = {logContext: unfollowContext}

type linksClick = {
  profileDid: string,
  linkUri: option<string>,
  domain: string,
  supportProvider: option<string>,
  isOwnProfile: bool,
}

type linksImpression = {
  profileDid: string,
  linkCount: float,
  supportLinkCount: float,
  linkUris: array<string>,
  isOwnProfile: bool,
}

type pronounSource = [#preset | #combined | #custom]

@tag("action")
type pronounsSave =
  | @as("remove") Remove({})
  | @as("add") Add({source: pronounSource})
  | @as("edit") Edit({source: pronounSource})

type linksEditorOpen = {linkCount: float}

type linksAdd = {linkUri: option<string>, domain: string, supportProvider: option<string>}

type linksRejected = {reason: [#safelink | #shortener | #insecure], domain?: string}
