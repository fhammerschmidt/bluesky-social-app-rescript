type searchTab = [#user | #profile | #feed]

type searchButton = {
  label: string,
  metricsTag: [#suggestedAccounts | #suggestedFeeds],
  tab: searchTab,
}

type recommendation = {recId: option<string>, position: int}

@tag("type")
type item =
  | @as("topBorder") TopBorder({key: string})
  | @as("header")
  ModuleHeader({
      key: string,
      title: string,
      icon: TEMPLATE.icon,
      iconSize?: ModuleHeaderUi.size,
      bottomBorder?: bool,
      searchButton?: searchButton,
    })
  | @as("tabbedHeader")
  TabbedHeader({
      key: string,
      title: string,
      icon: TEMPLATE.icon,
      iconSize?: ModuleHeaderUi.size,
      searchButton?: searchButton,
      hideDefaultTab?: bool,
    })
  | @as("trendingTopics") TrendingTopics({key: string})
  | @as("trendingVideos") TrendingVideos({key: string})
  | @as("profile")
  Profile({
      key: string,
      profile: ProfileModeration.view,
      recId: option<string>,
    })
  | @as("profileEmpty") ProfileEmpty({key: string})
  | @as("feed")
  Feed({
      key: string,
      feed: RescriptAtproto.FeedView.t,
      recommendation?: recommendation,
    })
  | @as("loadMore")
  LoadMore({
      key: string,
      message: string,
      isLoadingMore: bool,
      onLoadMore: unit => promise<unit>,
    })
  | @as("profilePlaceholder") ProfilePlaceholder({key: string})
  | @as("feedPlaceholder") FeedPlaceholder({key: string})
  | @as("error") SectionError({key: string, message: string, error: string})
  | @as("starterPack")
  StarterPack({
      key: string,
      view: StarterPackQueryContext.pack,
      recommendation: recommendation,
    })
  | @as("starterPackSkeleton") StarterPackSkeleton({key: string})
  | ...ExploreFeedPreviews.item
  | @as("interests-card") InterestsCard({key: string})
  | @as("liveEventFeedsBanner") LiveEventFeedsBanner({key: string})

type translate = Lingui.descriptor => string
type error = Nullable.t<JsPromise.reason>
@module("#/lib/strings/errors") external cleanError: JsPromise.reason => string = "cleanError"

type phase<'data> = Awaiting | Failed(JsPromise.reason) | Ready('data) | Absent
let errorOption = error => error->Nullable.toOption->Option.filter(JsValue.isTruthy)

let phase = (loading, error, data) =>
  if loading {
    Awaiting
  } else {
    switch errorOption(error) {
    | Some(error) => Failed(error)
    | None =>
      switch data {
      | Some(data) => Ready(data)
      | None => Absent
      }
    }
  }

let topBorder = () => TopBorder({key: "top-border"})
let trendingTopics = () => TrendingTopics({key: "trending-topics"})

type accountsInput = {
  translate: translate,
  moderationAvailable: bool,
  suggestedUsers: option<RecommendationQueries.actorData>,
  loading: bool,
  error: error,
  selectedInterest: Null.t<string>,
  useFullExperience: bool,
}

let suggestedFollows = (input: accountsInput): array<item> => {
  let l = input.translate
  let header = TabbedHeader({
    key: "suggested-accounts-header",
    title: l(Lingui.msgTag`Suggested accounts`),
    icon: SvgIconUserCircle.\"UserCircle_Stroke2_Corner0_Rounded",
    iconSize: #md,
    searchButton: {
      label: l(Lingui.msgTag`Search for more accounts`),
      metricsTag: #suggestedAccounts,
      tab: #user,
    },
    hideDefaultTab: !input.useFullExperience,
  })
  let empty = () => ProfileEmpty({key: "profileEmpty"})
  let placeholder = () => ProfilePlaceholder({key: "profilePlaceholder"})
  switch phase(input.loading, input.error, input.suggestedUsers) {
  | Awaiting | Absent => [header, placeholder()]
  | Failed(error) => [
      header,
      SectionError({
        key: "suggestedUsersError",
        message: l(Lingui.msgTag`Failed to load suggested follows`),
        error: cleanError(error),
      }),
    ]
  | Ready(users) if users.actors->Array.length > 0 && input.moderationAvailable =>
    let seen = Set.make()
    let profiles = []
    for actor of users.actors->Array.asIterable {
      let did = ProfileModeration.did(actor)
      if !Set.has(seen, did) {
        let following = switch ProfileModeration.viewer(actor) {
        | Nullable.Value(viewer) => JsValue.isTruthy(ProfileModeration.following(viewer))
        | _ => false
        }
        if !following {
          seen->Set.add(did)
          profiles->Array.push(Profile({key: did, profile: actor, recId: users.recId}))
        }
      }
    }
    let profiles = if profiles->Array.length == 0 {
      [empty()]
    } else if input.selectedInterest === Null.null && input.useFullExperience {
      profiles->Array.slice(~start=0, ~end=5)
    } else {
      profiles
    }
    Array.concat([header], profiles)
  | Ready(_) => [header, empty()]
  }
}

type feedsInput = {
  translate: translate,
  useFullExperience: bool,
  suggestedFeeds: option<UseGetSuggestedFeedsQuery.data>,
  feeds: option<ReactQuery.infiniteData<FeedQueries.popularPage>>,
  preferencesAvailable: bool,
  suggestedFeedsError: error,
  preferencesError: error,
  feedsError: error,
  hasNextFeedsPage: bool,
  hasPressedLoadMoreFeeds: bool,
  isLoadingMoreFeeds: bool,
  onLoadMoreFeeds: unit => promise<unit>,
}

type feedErrorSource = PopularFeeds | SuggestedFeeds | Preferences

let feedError = (l, source, error, key) => {
  let message = switch source {
  | PopularFeeds => l(Lingui.msgTag`Failed to load feeds`)
  | SuggestedFeeds => l(Lingui.msgTag`Failed to load suggested feeds`)
  | Preferences => l(Lingui.msgTag`Failed to load feeds preferences`)
  }
  SectionError({key, message, error: cleanError(error)})
}

let feedsPlaceholderOrError = (input: feedsInput) => {
  let l = input.translate
  switch (
    errorOption(input.feedsError),
    errorOption(input.suggestedFeedsError),
    errorOption(input.preferencesError),
  ) {
  | (Some(error), _, _) => feedError(l, PopularFeeds, error, "feedsError")
  | (_, Some(error), _) =>
    feedError(
      l,
      SuggestedFeeds,
      error,
      input.useFullExperience ? "suggestedFeedsError" : "feedsError",
    )
  | (_, _, Some(error)) => feedError(l, Preferences, error, "preferencesError")
  | _ => FeedPlaceholder({key: "feedPlaceholder"})
  }
}

let rankedFeedItems = (data: UseGetSuggestedFeedsQuery.data): array<item> => {
  let seen = Set.make()
  let rows = []
  for rankedFeed of data.feeds->Array.asIterable {
    let {feed, position} = rankedFeed
    let uri = RescriptAtproto.FeedView.uri(feed)
    if !Set.has(seen, uri) {
      seen->Set.add(uri)
      rows->Array.push(Feed({key: uri, feed, recommendation: {recId: data.recId, position}}))
    }
  }
  rows
}

let popularFeedItems = (data: ReactQuery.infiniteData<FeedQueries.popularPage>): array<item> => {
  let seen = Set.make()
  let rows = []
  for page of data->ReactQuery.infinitePages->Array.asIterable {
    for feed of page->FeedQueries.pageFeeds->Array.asIterable {
      let uri = RescriptAtproto.FeedView.uri(feed)
      if !Set.has(seen, uri) {
        seen->Set.add(uri)
        rows->Array.push(Feed({key: uri, feed}))
      }
    }
  }
  rows
}

let suggestedFeeds = (input: feedsInput): array<item> => {
  let l = input.translate
  let rows = [
    ModuleHeader({
      key: "suggested-feeds-header",
      title: l(Lingui.msgTag`Discover feeds`),
      icon: SvgIconListSparkle.\"ListSparkle_Stroke2_Corner0_Rounded",
      iconSize: #md,
      searchButton: {
        label: l(Lingui.msgTag`Search for more feeds`),
        metricsTag: #suggestedFeeds,
        tab: #feed,
      },
    }),
  ]
  let loadMore = () => LoadMore({
    key: "loadMoreFeeds",
    message: l(Lingui.msgTag`Load more suggested feeds`),
    isLoadingMore: input.isLoadingMoreFeeds,
    onLoadMore: input.onLoadMoreFeeds,
  })
  if input.useFullExperience {
    switch input.suggestedFeeds {
    | Some(data) if input.preferencesAvailable =>
      let feedItems = rankedFeedItems(data)
      switch (errorOption(input.suggestedFeedsError), errorOption(input.preferencesError)) {
      | (Some(error), _) =>
        rows->Array.push(feedError(l, SuggestedFeeds, error, "suggestedFeedsError"))
      | (_, Some(error)) => rows->Array.push(feedError(l, Preferences, error, "preferencesError"))
      | _ =>
        if feedItems->Array.length == 0 {
          rows->Array.pop->ignore
        } else {
          rows->Array.pushMany(
            input.hasPressedLoadMoreFeeds ? feedItems : feedItems->Array.slice(~start=0, ~end=6),
          )
        }

        // The first press reveals the remaining suggested feed rows.
        if !input.hasPressedLoadMoreFeeds {
          rows->Array.push(loadMore())
        }
      }
    | _ => rows->Array.push(feedsPlaceholderOrError(input))
    }
  } else {
    switch input.feeds {
    | Some(data) if input.preferencesAvailable =>
      let feedItems = popularFeedItems(data)
      switch (
        errorOption(input.feedsError),
        errorOption(input.suggestedFeedsError),
        errorOption(input.preferencesError),
      ) {
      | (Some(error), _, _) => rows->Array.push(feedError(l, PopularFeeds, error, "feedsError"))
      | (_, Some(error), _) =>
        rows->Array.push(feedError(l, SuggestedFeeds, error, "suggestedFeedsError"))
      | (_, _, Some(error)) =>
        rows->Array.push(feedError(l, Preferences, error, "preferencesError"))
      | _ =>
        if feedItems->Array.length == 0 {
          if !input.hasNextFeedsPage {
            rows->Array.pop->ignore
          }
        } else {
          rows->Array.pushMany(
            input.hasPressedLoadMoreFeeds ? feedItems : feedItems->Array.slice(~start=0, ~end=3),
          )
        }
        if input.hasNextFeedsPage {
          rows->Array.push(loadMore())
        }
      }
    | _ => rows->Array.push(feedsPlaceholderOrError(input))
    }
  }
  rows
}

type packsInput = {
  translate: translate,
  suggestedPacks: option<SuggestedStarterPacksQueries.data>,
  loading: bool,
  error: error,
}

let suggestedPacks = (input: packsInput): array<item> => {
  let header = ModuleHeader({
    key: "suggested-starterPacks-header",
    title: input.translate(Lingui.msgTag`Starter Packs`),
    icon: SvgIconStarterPack.\"StarterPackMultiPathLarge",
    iconSize: #md,
  })
  switch phase(input.loading, input.error, input.suggestedPacks) {
  | Awaiting =>
    [
      header,
      ...Array.fromInitializer(~length=3, index => StarterPackSkeleton({
        key: `starterPackSkeleton-${Int.toString(index)}`,
      })),
    ]
  | Failed(_) | Absent => []
  | Ready(data) =>
    [
      header,
      ...data.starterPacks->Array.mapWithIndex((view, position) => StarterPack({
        key: RescriptAtproto.StarterPackView.uri(view),
        view,
        recommendation: {recId: data.recId, position},
      })),
    ]
  }
}

let feedPreviews = (items: array<ExploreFeedPreviews.item>, fetching): array<item> => {
  let rows = []
  for item of items->Array.asIterable {
    rows->Array.push(item :> item)
  }
  if fetching {
    rows->Array.push(Loading({key: "preview-loading-more"}))
  }
  rows
}

let interestsNux = show => show ? [InterestsCard({key: "interests-card"})] : []

type sections = {
  topBorder: item,
  interestsNux: array<item>,
  trendingTopics: item,
  suggestedFollows: array<item>,
  suggestedFeeds: array<item>,
  suggestedPacks: array<item>,
  feedPreviews: array<item>,
  useFullExperience: bool,
}

let items = (sections: sections): array<item> => {
  let items = [
    sections.topBorder,
    ...sections.interestsNux,
    LiveEventFeedsBanner({key: "liveEventFeedsBanner"}),
  ]
  if sections.useFullExperience {
    items->Array.push(sections.trendingTopics)
    items->Array.pushMany(sections.suggestedFeeds)
    items->Array.pushMany(sections.suggestedFollows)
    items->Array.pushMany(sections.suggestedPacks)
    items->Array.pushMany(sections.feedPreviews)
  } else {
    items->Array.pushMany(sections.suggestedFollows)
  }
  items
}

let stickyHeaderIndices = (items: array<item>) => {
  let indices = []
  for row of items->Array.asIterable {
    switch row {
    | TopBorder(_) | Header(_) => indices->Array.push(items->Array.indexOf(row))
    | _ => ()
    }
  }
  indices
}

@get external key: item => string = "key"
