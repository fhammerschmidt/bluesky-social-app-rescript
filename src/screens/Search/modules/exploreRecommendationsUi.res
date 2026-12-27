module Style = NativeStyle
module Ui = RescriptUi
module Profile = ProfileModeration
module Post = RescriptAtproto.PostView

@module("#/logger") @scope("logger") external logInfo: string => unit = "info"

type interests = {tags: Nullable.t<array<string>>}
type preferences = {interests: Nullable.t<interests>}
type preferencesQuery = {data: Nullable.t<preferences>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => preferencesQuery = "usePreferencesQuery"

@module("#/components/InterestTabs")
external boostPopular: array<Interests.interest> => (string, string) => float = "boostInterests"

@module("#/components/InterestTabs")
external boostInterests: Nullable.t<array<string>> => (string, string) => float = "boostInterests"

module InterestTabs = {
  type props = {
    interests: array<string>,
    selectedInterest: string,
    onSelectTab: string => unit,
    interestsDisplayNames: dict<string>,
  }

  @module("#/components/InterestTabs") external make: React.component<props> = "InterestTabs"
}

module ProfileLink = {
  type props = {
    profile: Profile.view,
    style: Style.t,
    onPress: unit => unit,
    children: Ui.interaction => React.element,
  }

  @module("#/components/ProfileCardMain") external make: React.component<props> = "Link"
}

module Avatar = {
  type props = {profile: Profile.view, moderationOpts: Profile.options, disableLink: bool}
  @module("#/components/ProfileCardMain") external make: React.component<props> = "Avatar"
}

module Follow = {
  type props = {
    profile: Profile.view,
    moderationOpts: Profile.options,
    withIcon: bool,
    logContext: [#ExploreSuggestedAccounts],
    onFollow: unit => unit,
  }

  @module("#/components/ProfileCardMain") external make: React.component<props> = "FollowButton"
}

module Description = {
  type props = {profile: Profile.view, numberOfLines: float}
  @module("#/components/ProfileCardMain") external make: React.component<props> = "Description"
}

@module("#/alf") @scope("atoms") external borderT: Style.t = "border_t"
@module("#/alf") @scope("atoms") external ptLg: Style.t = "pt_lg"
@module("#/alf") @scope(("tokens", "space")) external spaceSm: float = "sm"

@module("#/lib/constants") external videoFeedUri: string = "VIDEO_FEED_URI"
type feedParams = {feedCacheKey: [#explore]}
type moderation
type item = {post: Post.t, moderation: moderation}
type slice = {items: array<Nullable.t<item>>}
type page = {slices: array<slice>}
type feedData = {pages: array<page>}
type feedQuery = {data: Nullable.t<feedData>, isLoading: bool, error: Nullable.t<unknown>}

@module("#/state/queries/LegacyPostFeedQuery")
external usePostFeedQuery: (string, feedParams) => feedQuery = "usePostFeedQuery"

@module("#/state/queries/LegacyPostFeedQuery")
external queryKey: (string, feedParams) => ReactQuery.queryKey = "RQKEY"

@module("#/lib/routes/links")
external makeCustomFeedLink: (string, string, option<string>, [#explore]) => string =
  "makeCustomFeedLink"

type sourceContext = {@as("type") kind: [#feedgen], uri: string, sourceInterstitial: [#explore]}

module VideoCard = {
  type props = {
    post: Post.t,
    moderation: moderation,
    sourceContext: sourceContext,
    onInteract: unit => unit,
  }

  @module("#/components/VideoPostCard")
  external make: React.component<props> = "CompactVideoPostCard"
}

module VideoPlaceholder = {
  type props = {children?: React.element}

  @module("#/components/VideoPostCard")
  external make: React.component<props> = "CompactVideoPostCardPlaceholder"
}

module VideoLink = {
  type props = {
    to: string,
    label: string,
    style: Style.t,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module PlainText = {
  type props = {children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "Text"
}
