module Presentation = SearchResultPresentation
module Ui = RescriptUi
module Style = NativeStyle
module Post = RescriptAtproto.PostView
module Feed = RescriptAtproto.FeedView
module Pack = RescriptAtproto.StarterPackView

@module("#/lib/hooks/usePostViewTracking")
external usePostViewTracking: [#SearchResults] => Post.t => unknown = "usePostViewTracking"

let pageValues = (data, get) =>
  switch data->Nullable.toOption {
  | Some(data) => data.ReactQuery.pages->Array.flatMap(get)
  | None => []
  }

let useEndReached = (isFetching, error, hasNextPage, fetchNextPage) => React.useCallback4(_ => {
    if !isFetching && hasNextPage && !JsValue.isTruthy(error) {
      fetchNextPage()->ignore
    }
  }, (isFetching, error, hasNextPage, fetchNextPage))

let footer = (hasNextPage, isFetchingNextPage) =>
  Null.make(AppList.Accessory.element(<Lists.Footer hasNextPage isFetchingNextPage />))

let loaded = (ax, tab, count) =>
  PostUi.metric(
    ax,
    "search:results:loaded",
    dict{
      "tab": JsValue.toUnknown(tab),
      "initialCount": JsValue.toUnknown(count),
    },
  )

let pressed = (ax, tab, resultType, position, uri) =>
  PostUi.metric(
    ax,
    "search:result:press",
    dict{
      "tab": JsValue.toUnknown(tab),
      "resultType": JsValue.toUnknown(resultType),
      "position": JsValue.toUnknown(position),
      "uri": JsValue.toUnknown(uri),
    },
  )

module SearchPost = {
  @react.component
  let make = (~from: option<SearchPostsV2.sort>, ~position, ~post) => {
    let ax = PostUi.useAnalytics()
    let onBeforePress = React.useCallback4(
      () => pressed(ax, from, "post", position, Post.uri(post)),
      (ax, from, position, post),
    )
    <PostCard post onBeforePress />
  }
}

@tag("type")
type postRow =
  | @as("post") Post({key: string, post: Post.t})
  | @as("loadingMore") LoadingMore({key: string})

type phase = Failed(unknown) | Waiting | Empty | Content

let phase = (error, isFetched, hasContent) =>
  if JsValue.isTruthy(error) {
    Failed(Nullable.getUnsafe(error))
  } else if !isFetched {
    Waiting
  } else if hasContent {
    Content
  } else {
    Empty
  }

module PostResults = {
  @react.component
  let make = (~hasFilters=false, ~query, ~filters=?, ~sort=?, ~active) => {
    let ax = PostUi.useAnalytics()
    let {translate} = Lingui.useLingui()
    let {hasSession} = SessionContexts.useSession()
    let (refreshing, setRefreshing) = ReactState.useBoolState(false)
    let trackPostView = usePostViewTracking(#SearchResults)
    let augmented = React.useMemo1(
      () => Helpers.augmentSearchQuery(JsValue.isTruthy(query) ? query : ""),
      [query],
    )
    let {
      isFetched,
      data,
      isFetching,
      error,
      refetch,
      fetchNextPage,
      isFetchingNextPage,
      hasNextPage,
    } = SearchPostsV2.useSearchPostsV2Query({query: augmented, ?filters, ?sort, enabled: active})
    let theme = Ui.useTheme()
    let refresh = React.useCallback2(async () => {
      setRefreshing(true)
      (await refetch())->ignore
      setRefreshing(false)
    }, (setRefreshing, refetch))
    let onEndReached = useEndReached(isFetching, error, hasNextPage, fetchNextPage)
    let posts = React.useMemo1(
      () => pageValues(data, (page: SearchPostsV2.page) => page.posts),
      [data],
    )
    let items = React.useMemo2(() => {
      let items = []
      let seen = Set.make()
      for post of Array.asIterable(posts) {
        let uri = Post.uri(post)
        if !(seen->Set.has(uri)) {
          items->Array.push(Post({key: uri, post}))
          seen->Set.add(uri)
        }
      }
      if isFetchingNextPage {
        items->Array.push(LoadingMore({key: "loadingMore"}))
      }
      items
    }, (posts, isFetchingNextPage))
    let closeAll = SettingsRootUi.useCloseAllActiveElements()
    let {requestSwitchToAccount} = LoggedOutState.useLoggedOutViewControls()
    let track = Once.useCallOnce(
      Some(
        () =>
          switch sort {
          | Some(sort) => loaded(ax, sort, items->Array.length)
          | None => ()
          },
      ),
    )
    if isFetched && JsValue.isTruthy(sort) {
      track(None)
    }
    if !hasSession {
      <Presentation.SignedOut theme translate closeAll requestSwitchToAccount />
    } else {
      switch phase(error, isFetched, posts->Array.length > 0) {
      | Failed(error) =>
        <Presentation.EmptyState
          messageText={React.string(Presentation.errorMessage(translate, error))}
          error={Presentation.cleanError(error)}
        />
      | Waiting => <Presentation.Loader />
      | Empty =>
        <Presentation.EmptyState messageText={<Presentation.NoResultsText hasFilters query />} />
      | Content =>
        <AppList
          data={Null.make(items)}
          renderItem={Null.make(({item, index}: AppList.renderInfo<postRow>) =>
            switch item {
            | Post({post}) => <SearchPost from=sort position=index post />
            | LoadingMore(_) => React.null
            }
          )}
          keyExtractor={(item, _) =>
            switch item {
            | Post({key}) | LoadingMore({key}) => key
            }}
          refreshing
          onRefresh={() => refresh()->ignore}
          onEndReached
          onItemSeen={(item, _) =>
            switch item {
            | Post({post}) => trackPostView(post)->ignore
            | LoadingMore(_) => ()
            }}
          desktopFixedHeight={ViewsTypes.Fixed(true)}
          listFooterComponent={footer(hasNextPage, isFetchingNextPage)}
        />
      }
    }
  }

  let make = React.memo(make)
}

module SearchProfile = {
  @react.component
  let make = (~position, ~profile) => {
    let ax = PostUi.useAnalytics()
    <ProfileCard
      profile
      onPress={_ => pressed(ax, "people", "profile", position, ProfileModeration.did(profile))}
    />
  }
}

module PeopleResults = {
  @react.component
  let make = (~query, ~active) => {
    let ax = PostUi.useAnalytics()
    let {translate} = Lingui.useLingui()
    let {hasSession} = SessionContexts.useSession()
    let (refreshing, setRefreshing) = ReactState.useBoolState(false)
    let {
      isFetched,
      data,
      isFetching,
      error,
      refetch,
      fetchNextPage,
      isFetchingNextPage,
      hasNextPage,
    } = ActorSearchQueries.useActorSearch({query, enabled: active})
    let refresh = React.useCallback2(async () => {
      setRefreshing(true)
      (await refetch())->ignore
      setRefreshing(false)
    }, (setRefreshing, refetch))
    let onEndReached = React.useCallback5(_ => {
      if hasSession && !isFetching && hasNextPage && !JsValue.isTruthy(error) {
        fetchNextPage()->ignore
      }
    }, (isFetching, error, hasNextPage, fetchNextPage, hasSession))
    let profiles = React.useMemo1(
      () => pageValues(data, (page: ActorSearchQueries.page) => page.actors),
      [data],
    )
    let track = Once.useCallOnce(Some(() => loaded(ax, "people", profiles->Array.length)))
    if isFetched {
      track(None)
    }
    switch phase(error, isFetched, profiles->Array.length > 0) {
    | Failed(error) =>
      <Presentation.EmptyState
        messageText={React.string(Presentation.errorMessage(translate, error))}
        error={Presentation.errorString(error)}
      />
    | Waiting => <Presentation.Loader />
    | Empty => <Presentation.EmptyState messageText={<Presentation.NoResultsText query />} />
    | Content =>
      <AppList
        data={Null.make(profiles)}
        renderItem={Null.make(({item, index}: AppList.renderInfo<ProfileModeration.view>) =>
          <SearchProfile position=index profile=item />
        )}
        keyExtractor={(profile, _) => ProfileModeration.did(profile)}
        refreshing
        onRefresh={() => refresh()->ignore}
        onEndReached
        desktopFixedHeight={ViewsTypes.Fixed(true)}
        listFooterComponent={footer(hasNextPage && hasSession, isFetchingNextPage)}
      />
    }
  }

  let make = React.memo(make)
}

module SearchFeedCard = {
  @react.component
  let make = (~position, ~view) => {
    let ax = PostUi.useAnalytics()
    <FeedCard view onPress={() => pressed(ax, "feeds", "feed", position, Feed.uri(view))} />
  }
}

module FeedResults = {
  @react.component
  let make = (~query, ~active) => {
    let ax = PostUi.useAnalytics()
    let theme = Ui.useTheme()
    let {
      isFetched,
      data,
      isFetching,
      error,
      fetchNextPage,
      isFetchingNextPage,
      hasNextPage,
    } = FeedQueries.usePopularFeedsSearch({query, enabled: active})
    let feeds = React.useMemo1(() => pageValues(data, FeedQueries.pageFeeds), [data])
    let onEndReached = useEndReached(isFetching, error, hasNextPage, fetchNextPage)
    let track = Once.useCallOnce(Some(() => loaded(ax, "feeds", feeds->Array.length)))
    if isFetched {
      track(None)
    }
    switch (isFetched, feeds->Array.length > 0 || hasNextPage) {
    | (false, _) => <Presentation.Loader />
    | (true, false) =>
      <Presentation.EmptyState messageText={<Presentation.NoResultsText query />} />
    | (true, true) =>
      <AppList
        data={Null.make(feeds)}
        renderItem={Null.make(({item, index}: AppList.renderInfo<Feed.t>) =>
          <NativeView
            style={Style.Array([
              Ui.borderT,
              Style.Object(theme.atoms.border_contrast_low),
              Ui.pxLg,
              Ui.pyLg,
            ])}
          >
            <SearchFeedCard position=index view=item />
          </NativeView>
        )}
        keyExtractor={(feed, _) => Feed.uri(feed)}
        onEndReached
        desktopFixedHeight={ViewsTypes.Fixed(true)}
        listFooterComponent={footer(hasNextPage, isFetchingNextPage)}
      />
    }
  }

  let make = React.memo(make)
}

module SearchPack = {
  @react.component
  let make = (~position, ~view) => {
    let ax = PostUi.useAnalytics()
    <SearchStarterPackCard
      view
      onPress={Nullable.make(() =>
        pressed(ax, "starterPacks", "starterPack", position, Pack.uri(view))
      )}
    />
  }
}

module PackResults = {
  @react.component
  let make = (~query, ~active) => {
    let ax = PostUi.useAnalytics()
    let {translate} = Lingui.useLingui()
    let (refreshing, setRefreshing) = ReactState.useBoolState(false)
    let {
      isFetched,
      data,
      isFetching,
      error,
      refetch,
      fetchNextPage,
      isFetchingNextPage,
      hasNextPage,
    } = StarterPackSearch.useStarterPackSearch({query, enabled: active})
    let refresh = React.useCallback2(async () => {
      setRefreshing(true)
      (await refetch())->ignore
      setRefreshing(false)
    }, (setRefreshing, refetch))
    let onEndReached = useEndReached(isFetching, error, hasNextPage, fetchNextPage)
    let packs = React.useMemo1(
      () => pageValues(data, (page: StarterPackSearch.page) => page.starterPacks),
      [data],
    )
    let track = Once.useCallOnce(Some(() => loaded(ax, "starterPacks", packs->Array.length)))
    if isFetched {
      track(None)
    }
    switch phase(error, isFetched, packs->Array.length > 0) {
    | Failed(error) =>
      <Presentation.EmptyState
        messageText={React.string(Presentation.errorMessage(translate, error))}
        error={Presentation.cleanError(error)}
      />
    | Waiting => <Presentation.Loader />
    | Empty => <Presentation.EmptyState messageText={<Presentation.NoResultsText query />} />
    | Content =>
      <AppList
        data={Null.make(packs)}
        renderItem={Null.make(({item, index}: AppList.renderInfo<Pack.t<ProfileModeration.view>>) =>
          <NativeView style={Style.Array([Ui.pxLg, Ui.pbLg, index === 0 ? Ui.ptLg : Style.False])}>
            <SearchPack position=index view=item />
          </NativeView>
        )}
        keyExtractor={(pack, _) => Pack.uri(pack)}
        refreshing
        onRefresh={() => refresh()->ignore}
        onEndReached
        desktopFixedHeight={ViewsTypes.Fixed(true)}
        listFooterComponent={footer(hasNextPage, isFetchingNextPage)}
      />
    }
  }

  let make = React.memo(make)
}
