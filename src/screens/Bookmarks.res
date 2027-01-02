module Style = NativeStyle
module Post = RescriptAtproto.PostView

let atom = name => Alf.atoms->Dict.getUnsafe(name)

type item =
  | Loading
  | Empty
  | Bookmark(Post.t)
  | BookmarkNotFound(Post.unavailable)

let keyExtractor = (item, _) =>
  switch item {
  | Loading => "loading"
  | Empty => "empty"
  | Bookmark(post) => Post.uri(post)
  | BookmarkNotFound(post) => Post.unavailableUri(post)
  }

module NotFoundItem = {
  @react.component
  let make = (~hideTopBorder, ~post) => {
    let theme = Alf.useTheme(None)
    let {translate} = Lingui.useLingui()
    let bookmark = UseBookmarkMutation.useBookmarkMutation().mutateAsync
    let remove = NativeControl.createAwaitGuard(
      () => bookmark(UseBookmarkMutation.Delete({uri: Post.unavailableUri(post)})),
      () => Toast.showText(translate(Lingui.msgTag`Removed from saved posts`), {kind: #info}),
      reason =>
        Toast.showText(SettingsUtilityUi.cleanError(JsValue.toUnknown(reason)), {kind: #error}),
    )
    <NativeView
      style={Style.Array([
        atom("flex_row"),
        atom("align_start"),
        atom("px_xl"),
        atom("py_lg"),
        atom("gap_sm"),
        hideTopBorder ? Style.False : atom("border_t"),
        Style.Object(theme.atoms.border_contrast_low),
      ])}
    >
      <Skeleton.Round size=42.>
        {React.jsx(
          SvgIconCircleQuestion.\"CircleQuestion_Stroke2_Corner2_Rounded",
          dict{
            "size": JsValue.toUnknown("lg"),
            "fill": JsValue.toUnknown(RescriptUi.color(theme.atoms.text_contrast_low)),
          },
        )}
      </Skeleton.Round>
      <NativeView style={Style.Array([atom("flex_1"), atom("gap_2xs")])}>
        <NativeView style={Style.Array([atom("flex_row"), atom("gap_xs")])}>
          <Skeleton.TextLine
            style={Style.Array([
              atom("text_md"),
              Style.Object(dict{"width": JsValue.toUnknown(80)}),
            ])}
          />
          <Skeleton.TextLine
            style={Style.Array([
              atom("text_md"),
              Style.Object(dict{"width": JsValue.toUnknown(100)}),
            ])}
          />
        </NativeView>
        <Typography
          style={Style.Array([
            atom("text_md"),
            atom("leading_snug"),
            atom("italic"),
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {Lingui.trans(Lingui.msgTag`This post was deleted by its author`)}
        </Typography>
      </NativeView>
      <Button
        label={translate(Lingui.msgTag`Remove from saved posts`)}
        size=#tiny
        color=#secondary
        onPress={_ => remove()->ignore}
      >
        <Button.Icon icon=SvgIconBookmark.\"Bookmark_Filled_Corner0_Rounded" />
        <Button.Text>{Lingui.trans(Lingui.msgTag`Remove`)}</Button.Text>
      </Button>
    </NativeView>
  }
}

module BookmarkItem = {
  @react.component
  let make = (~post, ~hideTopBorder) => {
    let analytics = Analytics.useAnalytics()
    <PostCard
      post
      hideTopBorder
      onBeforePress={() =>
        Analytics.metricEvent(
          analytics :> Analytics.baseContext,
          MetricEvent.bookmarksPostClicked,
          {},
          None,
        )}
    />
  }
}

module EmptyView = {
  @react.component
  let make = () => {
    let theme = Alf.useTheme(None)
    let {translate} = Lingui.useLingui()
    let navigation = ReactNavigation.useNavigation()
    <EmptyState
      icon={Null.make(
        EmptyState.componentIcon(SvgIconBookmark.\"BookmarkDelete_Stroke2_Corner0_Rounded_Large"),
      )}
      message={translate(Lingui.msgTag`Nothing saved yet`)}
      textStyle={Style.Array([Style.Object(theme.atoms.text_contrast_medium), atom("font_medium")])}
      button={{
        label: translate(Lingui.msgTag`Button to go back to the home timeline`),
        text: translate(Lingui.msgTag`Go home`),
        onPress: () =>
          navigation->ReactNavigation.dispatch(
            NavigationActions.getHomeNavigationAction(
              Some(ReactNavigation.getState(navigation)),
              Some(#navigate),
            ),
          ),
        size: #small,
        color: #secondary,
      }}
      style={Style.Array([atom("pt_3xl")])}
    />
  }
}

let renderItem = ({item, index}: AppList.renderInfo<item>) =>
  switch item {
  | Loading => <PostFeedSkeleton />
  | Empty => <EmptyView />
  | Bookmark(post) => <BookmarkItem post hideTopBorder={index === 0} />
  | BookmarkNotFound(post) => <NotFoundItem post hideTopBorder={index === 0} />
  }

let itemsFor = (isLoading, error, data): array<item> => {
  if isLoading {
    [Loading]
  } else if JsValue.isTruthy(error) {
    []
  } else {
    switch data {
    | Nullable.Value(data) =>
      let bookmarks = data.ReactQuery.pages->Array.flatMap(page => page.UseBookmarksQuery.bookmarks)
      if bookmarks->Array.length === 0 {
        [Empty]
      } else {
        bookmarks->Array.filterMap(bookmark =>
          switch UseBookmarksQuery.classifyBookmark(bookmark) {
          | Some(UseBookmarksQuery.Unavailable(post)) => Some(BookmarkNotFound(post))
          | Some(Post(post)) => Some(Bookmark(post))
          | None => None
          }
        )
      }
    | _ => []
    }
  }
}

module Inner = {
  @react.component
  let make = () => {
    let initialNumToRender = ProfileListUi.useInitialNumToRender()
    let (refreshing, setRefreshing) = ReactState.useBoolState(false)
    let trackPostView = UsePostViewTracking.usePostViewTracking(#Bookmarks, None)
    let {
      data,
      isLoading,
      isFetchingNextPage,
      hasNextPage,
      fetchNextPage,
      error,
      refetch,
    } = UseBookmarksQuery.useBookmarksQuery()
    let onRefresh = React.useMemo2(
      () =>
        NativeControl.createAwaitFinallyGuard(
          () => setRefreshing(true),
          refetch,
          JsExn.throw,
          () => setRefreshing(false),
        ),
      (refetch, setRefreshing),
    )
    let onEndReached = React.useCallback4(async () => {
      if !isFetchingNextPage && hasNextPage && !JsValue.isTruthy(error) {
        try {
          let _ = await fetchNextPage()
        } catch {
        | _ => ()
        }
      }
    }, (isFetchingNextPage, hasNextPage, error, fetchNextPage))
    let items = React.useMemo3(() => itemsFor(isLoading, error, data), (isLoading, error, data))
    let isEmpty = switch items {
    | [Empty] => true
    | _ => false
    }
    <AppList
      data={Null.make(items)}
      renderItem={Null.make(renderItem)}
      keyExtractor
      refreshing
      onRefresh={() => onRefresh()->ignore}
      onEndReached={_ => onEndReached()->ignore}
      onEndReachedThreshold=4.
      onItemSeen={(item, index) =>
        switch item {
        | Bookmark(post) => trackPostView(post, index)
        | _ => ()
        }}
      listFooterComponent={Null.make(
        AppList.Accessory.element(
          <Lists.Footer
            isFetchingNextPage
            error={Nullable.make(SettingsUtilityUi.cleanError(JsValue.toUnknown(error)))}
            onRetry=fetchNextPage
            style={Style.Array([isEmpty ? atom("border_t_0") : Style.False])}
          />,
        ),
      )}
      initialNumToRender
      windowSize=9.
      maxToRenderPerBatch={AppEnv.isIos ? 5 : 1}
      updateCellsBatchingPeriod=40.
      sideBorders=false
    />
  }
}

@react.component
let make = () => {
  let analytics = Analytics.useAnalytics()
  ReactNavigation.useFocusEffect(
    React.useCallback1(
      () =>
        Analytics.metricEvent(
          analytics :> Analytics.baseContext,
          MetricEvent.bookmarksView,
          {},
          None,
        ),
      [analytics],
    ),
  )
  <Layout.ScreenView testID="bookmarksScreen">
    <LayoutHeader.OuterView>
      <LayoutHeader.BackButtonView />
      <LayoutHeader.ContentView>
        <LayoutHeader.TitleTextView>
          {Lingui.trans(Lingui.msgTag`Saved Posts`)}
        </LayoutHeader.TitleTextView>
      </LayoutHeader.ContentView>
      <LayoutHeader.SlotView />
    </LayoutHeader.OuterView>
    <Inner />
  </Layout.ScreenView>
}

let \"BookmarksScreen" = make
