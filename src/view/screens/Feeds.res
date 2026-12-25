module Style = NativeStyle
module Lingui = Bindings.Lingui
module Query = ReactQuery
let keyExtractor = item => FeedsListSlices.key(item)

let styles = NativeApi.StyleSheet.create({
  "contentContainer": Style.Object(dict{"paddingBottom": JsValue.toUnknown(100)}),
})

type props = {}

let \"FeedsScreen" = React.component((_: props) => {
  let pal = ProfileSubpageHeaderUi.usePalette("default")
  let theme = RescriptUi.useTheme()
  let {openComposer} = ProfileListScreenUi.useOpenComposer()
  let {isMobile} = ProfileSubpageHeaderUi.useWebMediaQueries()
  let (query, setQuery) = ReactState.useStringState("")
  let (isPTR, setIsPTR) = ReactState.useBoolState(false)
  let saved = FeedQueries.useSavedFeeds()
  let savedFeeds = Query.fullDataObserved(saved)
  let isSavedFeedsPlaceholder = Query.fullPlaceholderObserved(saved)
  let savedFeedsError = Query.fullErrorObserved(saved)
  let refetchSavedFeeds = Query.fullRefetchObserved(saved)
  let popular = FeedQueries.useGetPopularFeedsQuery(Nullable.undefined)
  let popularFeeds = Query.infiniteDataObserved(popular)
  let isPopularFeedsFetching = Query.infiniteIsFetching(popular)
  let popularFeedsError = Query.infiniteErrorObserved(popular)
  let refetchPopularFeeds = Query.infiniteRefetchObserved(popular)
  let fetchNextPopularFeedsPage = Query.infiniteFetchNextObserved(popular)
  let isPopularFeedsFetchingNextPage = Query.infiniteFetchingNextObserved(popular)
  let hasNextPopularFeedsPage = Query.infiniteHasNextPage(popular)
  let {translate} = Lingui.useLingui()
  let searchMutation = FeedQueries.useSearchPopularFeedsMutation()
  let searchResults = Query.variableDataObserved(searchMutation)
  let search = Query.variableMutateObserved(searchMutation)
  let resetSearch = Query.variableResetObserved(searchMutation)
  let isSearchPending = Query.variablePendingObserved(searchMutation)
  let searchError = Query.variableErrorObserved(searchMutation)
  let {hasSession} = BadgeUi.useSession()
  let listRef = React.useRef(Nullable.null)
  let isUserSearching = String.length(query) > 1
  let debouncedSearch = React.useMemo1(() => Debounce.effect(q => search(q), 500), [search])
  let onPressCompose = React.useCallback1(
    () => openComposer({logContext: #Fab})->ignore,
    [openComposer],
  )
  let onChangeQuery = React.useCallback4(text => {
    setQuery(text)
    if String.length(text) > 1 {
      debouncedSearch(text)->ignore
    } else {
      refetchPopularFeeds()->ignore
      resetSearch()->ignore
    }
  }, (setQuery, refetchPopularFeeds, debouncedSearch, resetSearch))
  let onPressCancelSearch = React.useCallback3(() => {
    setQuery("")
    refetchPopularFeeds()->ignore
    resetSearch()->ignore
  }, (refetchPopularFeeds, setQuery, resetSearch))
  let onSubmitQuery = React.useCallback2(
    () => debouncedSearch(query)->ignore,
    (query, debouncedSearch),
  )
  let onPullToRefresh = React.useCallback3(async () => {
    setIsPTR(true)
    let _ = await Promise.all([
      refetchSavedFeeds()->JsPromise.catchToOption(_ => ()),
      refetchPopularFeeds()->JsPromise.catchToOption(_ => ()),
    ])
    setIsPTR(false)
  }, (setIsPTR, refetchSavedFeeds, refetchPopularFeeds))
  let onEndReached = React.useCallback5(() => {
    if (
      !(
        isPopularFeedsFetching ||
        isUserSearching ||
        !hasNextPopularFeedsPage ||
        JsValue.isTruthy(popularFeedsError)
      )
    ) {
      fetchNextPopularFeedsPage()->ignore
    }
  }, (
    isPopularFeedsFetching,
    isUserSearching,
    popularFeedsError,
    hasNextPopularFeedsPage,
    fetchNextPopularFeedsPage,
  ))
  let items = ReactState.useMemo12(() =>
    FeedsListSlices.build({
      hasSession,
      savedFeeds,
      isSavedFeedsPlaceholder,
      savedFeedsError,
      popularFeeds,
      isPopularFeedsFetching,
      popularFeedsError,
      isPopularFeedsFetchingNextPage,
      searchResults,
      isSearchPending,
      searchError,
      isUserSearching,
    })
  , (
    hasSession,
    savedFeeds,
    isSavedFeedsPlaceholder,
    savedFeedsError,
    popularFeeds,
    isPopularFeedsFetching,
    popularFeedsError,
    isPopularFeedsFetchingNextPage,
    searchResults,
    isSearchPending,
    searchError,
    isUserSearching,
  ))
  let searchBarIndex = items->Array.findIndex(item =>
    switch item {
    | FeedsListSlices.PopularFeedsHeader(_) => true
    | _ => false
    }
  )
  let onChangeSearchFocus = React.useCallback2(focus => {
    if focus && searchBarIndex > -1 {
      if FeedsScreenUi.isNative {
        switch listRef.current {
        | Nullable.Value(list) =>
          FeedsScreenUi.scrollToIndex(list, {index: searchBarIndex, animated: true})
        | _ => ()
        }
      } else {
        let headerHeight = isMobile ? 43. : 53.
        let feedItemHeight = isMobile ? 49. : 58.
        switch listRef.current {
        | Nullable.Value(list) =>
          AddMembersFlowUi.scrollToOffset(
            list,
            {offset: Int.toFloat(searchBarIndex) * feedItemHeight - headerHeight, animated: true},
          )
        | _ => ()
        }
      }
    }
  }, (searchBarIndex, isMobile))
  let border = ProfileSubpageHeaderUi.border(pal)
  let renderItem = ReactState.useCallback8(({item}: FeedsScreenUi.renderItemProps) =>
    switch item {
    | FeedsListSlices.Error({error}) => <FeedsScreenUi.ErrorMessage message=error />
    | PopularFeedsLoadingMore(_) =>
      <NativeView style=FeedsScreenUi.p10>
        <NativeControls.BareActivityIndicator size=#large />
      </NativeView>
    | SavedFeedsHeader(_) => <FeedsListRows.SavedHeader />
    | SavedFeedNoResults(_) =>
      <NativeView
        style={Style.Array([
          ProfileSubpageHeaderUi.border(pal),
          Style.Object(dict{"borderBottomWidth": JsValue.toUnknown(1)}),
        ])}
      >
        <NoSavedFeedsOfAnyType />
      </NativeView>
    | SavedFeedPlaceholder(_) => <FeedsListRows.Placeholder />
    | SavedFeed({savedFeed}) => <FeedsListRows.OrFollowing savedFeed />
    | PopularFeedsHeader(_) =>
      <>
        <FeedsListRows.AboutHeader />
        <NativeView
          style={Style.Object(
            dict{
              "paddingHorizontal": JsValue.toUnknown(12),
              "paddingBottom": JsValue.toUnknown(4),
            },
          )}
        >
          {React.jsx(
            SearchInput.\"SearchInput",
            dict{
              "placeholder": JsValue.toUnknown(translate(Lingui.msgTag`Search feeds`)),
              "value": JsValue.toUnknown(query),
              "onChangeText": JsValue.toUnknown(onChangeQuery),
              "onClearText": JsValue.toUnknown(onPressCancelSearch),
              "onSubmitEditing": JsValue.toUnknown(onSubmitQuery),
              "onFocus": JsValue.toUnknown(() => onChangeSearchFocus(true)),
              "onBlur": JsValue.toUnknown(() => onChangeSearchFocus(false)),
            },
          )}
        </NativeView>
      </>
    | PopularFeedsLoading(_) => <FeedCardSkeleton.List />
    | PopularFeed({feed}) =>
      <NativeView style={Style.Array([RescriptUi.pxLg, RescriptUi.ptLg, RescriptUi.gapLg])}>
        <FeedCard view=feed />
        <ProfileSectionUi.Divider />
      </NativeView>
    | PopularFeedsNoResults(_) =>
      <NativeView
        style={Style.Object(
          dict{
            "paddingHorizontal": JsValue.toUnknown(16),
            "paddingTop": JsValue.toUnknown(10),
            "paddingBottom": JsValue.toUnknown("150%"),
          },
        )}
      >
        <RescriptUi.LegacyText kind=#lg style=pal.textLight>
          {Lingui.trans(Lingui.msgTag`No results found for "${Lingui.Text(query)}"`)}
        </RescriptUi.LegacyText>
      </NativeView>
    | NoFollowingFeed(_) =>
      <NativeView
        style={Style.Array([
          ProfileSubpageHeaderUi.border(pal),
          Style.Object(dict{"borderBottomWidth": JsValue.toUnknown(1)}),
        ])}
      >
        <NoFollowingFeed />
      </NativeView>
    | SavedFeedsLoadMore(_) => React.null
    }
  , (
    translate,
    border,
    pal.textLight,
    query,
    onChangeQuery,
    onPressCancelSearch,
    onSubmitQuery,
    onChangeSearchFocus,
  ))
  <LayoutHeaderUi.Screen testID="FeedsScreen">
    <LayoutHeaderUi.Center>
      <LayoutHeaderUi.Outer>
        <LayoutHeaderUi.BackButton />
        <LayoutHeaderUi.Content>
          <LayoutHeaderUi.TitleText>{Lingui.trans(Lingui.msgTag`Feeds`)}</LayoutHeaderUi.TitleText>
        </LayoutHeaderUi.Content>
        <LayoutHeaderUi.Slot>
          <FeedsScreenUi.EditLink
            testID="editFeedsBtn"
            to="/settings/saved-feeds"
            label={translate(Lingui.msgTag`Edit My Feeds`)}
            size=#small
            variant=#ghost
            color=#secondary
            shape=#round
            style={Style.Array([
              RescriptUi.justifyCenter,
              Style.Object(dict{"right": JsValue.toUnknown(-3)}),
            ])}
          >
            <InterestTabsUi.ButtonIcon
              icon=SvgIconSettingsGear2.\"SettingsGear2_Stroke2_Corner0_Rounded" size=#lg
            />
          </FeedsScreenUi.EditLink>
        </LayoutHeaderUi.Slot>
      </LayoutHeaderUi.Outer>
    </LayoutHeaderUi.Center>
    <FeedsScreenUi.List
      ref=listRef
      data=items
      keyExtractor
      contentContainerStyle={styles["contentContainer"]}
      renderItem
      refreshing=isPTR
      onRefresh=?{isUserSearching ? None : Some(onPullToRefresh)}
      initialNumToRender=10
      onEndReached
      desktopFixedHeight=true
      keyboardShouldPersistTaps=#handled
      keyboardDismissMode=#"on-drag"
      sideBorders=false
    />
    {hasSession
      ? <ProfileListScreenUi.Fab
          testID="composeFAB"
          onPress=onPressCompose
          icon={React.jsx(
            SvgIconEditBig.\"EditBig_Stroke2_Corner2_Rounded",
            dict{
              "size": JsValue.toUnknown("lg"),
              "fill": JsValue.toUnknown(theme.palette->RescriptUi.white),
            },
          )}
          accessibilityRole=#button
          accessibilityLabel={translate(Lingui.msgTag`New post`)}
          accessibilityHint=""
        />
      : ReactElements.falseNode}
  </LayoutHeaderUi.Screen>
})

let make = \"FeedsScreen"
