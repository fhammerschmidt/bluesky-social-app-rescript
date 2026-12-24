module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

// Keep the native SDK records and unique object sentinels in the list itself.
// The private narrowing occurs only after the four pointer-identity checks.
type item
type sentinel = {@as("_reactKey") reactKey: string}
external sentinelItem: sentinel => item = "%identity"
external viewItems: array<RescriptAtproto.FeedView.t> => array<item> = "%identity"
external asView: item => RescriptAtproto.FeedView.t = "%identity"
@get external reactKey: item => option<string> = "_reactKey"
@get external uri: item => string = "uri"

let loading = sentinelItem({reactKey: "__loading__"})
let empty = sentinelItem({reactKey: "__empty__"})
let errorItem = sentinelItem({reactKey: "__error__"})
let loadMoreErrorItem = sentinelItem({reactKey: "__load_more_error__"})

let keyExtractor = item =>
  switch item->reactKey {
  | Some(key) if Bindings.JsValue.isTruthy(key) => key
  | _ => item->uri
  }

type props = {
  ref?: React.ref<Null.t<ProfileSectionUi.sectionRef>>,
  did: string,
  scrollElRef: ProfileSectionUi.listRef,
  headerOffset: float,
  enabled?: bool,
  style?: Style.t,
  testID?: string,
  setScrollViewTag: ProfileSectionUi.tagSetter,
}

let \"ProfileFeedgens" = React.component((
  {?ref, did, scrollElRef, headerOffset, ?enabled, ?style, ?testID, setScrollViewTag}: props,
) => {
  let l = Lingui.useLingui().translate
  let t = RescriptUi.useTheme()
  let (isPTRing, setIsPTRing) = Bindings.ReactState.useBoolState(false)
  let {height} = Bindings.NativeDimensions.useWindowDimensions()
  let opts = React.useMemo1(() => {ProfileFeedgensQueries.enabled: enabled}, [enabled])
  let {
    data,
    isPending,
    isFetchingNextPage,
    hasNextPage,
    fetchNextPage,
    isError,
    error,
    refetch,
  } = ProfileFeedgensQueries.useProfileFeedgensQuery(did, Nullable.make(opts))
  let isEmpty =
    !isPending &&
    !(
      switch data {
      | Nullable.Value(data) =>
        data.pages->Array.some(page => ProfileFeedgensQueries.pageFeeds(page)->Array.length > 0)
      | _ => false
      }
    )
  let {data: preferences} = ProfileListScreenUi.usePreferencesQuery()
  let navigation = Bindings.ReactNavigation.useNavigation()
  let {currentAccount} = StarterPackCardUi.useSession()
  let isSelf = switch currentAccount {
  | Nullable.Value(account) => account.did == did
  | _ => false
  }
  let items = React.useMemo4(() => {
    let prefix = isError && isEmpty ? [errorItem] : []
    if isPending {
      prefix->Array.concat([loading])
    } else if isEmpty {
      prefix->Array.concat([empty])
    } else {
      switch data {
      | Nullable.Value(data) if Bindings.JsValue.isTruthy(data.pages) =>
        let items = {contents: prefix}
        for page of data.pages {
          items := items.contents->Array.concat(viewItems(ProfileFeedgensQueries.pageFeeds(page)))
        }
        items.contents
      | _ => isError && !isEmpty ? prefix->Array.concat([loadMoreErrorItem]) : prefix
      }
    }
  }, (isError, isEmpty, isPending, data))
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let onScrollToTop = React.useCallback4(() => {
    ProfileSectionUi.scrollToTop(scrollElRef, headerOffset)
    queryClient
    ->Bindings.ReactQuery.invalidateQueries({queryKey: ProfileFeedgensQueries.\"RQKEY"(did)})
    ->ignore
  }, (scrollElRef, queryClient, headerOffset, did))
  Bindings.ReactState.useImperativeHandleEveryRender(ref, () => {
    ProfileSectionUi.scrollToTop: onScrollToTop,
  })
  let onRefresh = React.useCallback2(
    () => ProfileListUi.refreshList(refetch, setIsPTRing, "Failed to refresh feeds"),
    (refetch, setIsPTRing),
  )
  let onEndReached = React.useCallback4(
    () =>
      ProfileListUi.loadNextPage(
        fetchNextPage,
        isFetchingNextPage || !hasNextPage || isError,
        "Failed to load more feeds",
      ),
    (isFetchingNextPage, hasNextPage, isError, fetchNextPage),
  )
  let onPressRetryLoadMore = React.useCallback1(() => fetchNextPage()->ignore, [fetchNextPage])
  let renderItem = Bindings.ReactState.useCallback8(
    ({Bindings.NativeControls.FlatList.item: item, index}) =>
      if item === empty {
        <ProfilePagedCardsUi.EmptyState
          style={Style.Object(dict{"width": Bindings.JsValue.toUnknown("100%")})}
          icon=SvgIconHashtag.\"HashtagWide_Stroke1_Corner0_Rounded"
          message={isSelf
            ? l(Lingui.msgTag`You haven't made any custom feeds yet.`)
            : l(Lingui.msgTag`No custom feeds yet`)}
          textStyle={Style.Array([
            Style.Object(t.atoms.text_contrast_medium),
            RescriptUi.fontMedium,
          ])}
          button={isSelf
            ? Some({
                EmptyStateUi.label: l(Lingui.msgTag`Browse custom feeds`),
                text: l(Lingui.msgTag`Browse custom feeds`),
                onPress: () => navigation->Bindings.ReactNavigation.navigate("Feeds"),
                size: #small,
                color: #secondary,
              })
            : None}
        />
      } else if item === errorItem {
        <ListMembersUi.ErrorMessage
          message={ProfileListUi.cleanError(error)} onPressTryAgain={Some(refetch)}
        />
      } else if item === loadMoreErrorItem {
        <ListMembersUi.LoadMoreRetryBtn
          label={l(Lingui.msgTag`There was an issue fetching your lists. Tap here to try again.`)}
          onPress=onPressRetryLoadMore
        />
      } else if item === loading {
        <ProfilePagedCardsUi.Skeleton />
      } else if Bindings.JsValue.isTruthy(preferences) {
        <Bindings.NativeView
          style={Style.Array([
            index != 0 || AvatarReadOnlyUi.isWeb ? RescriptUi.borderT : Style.False,
            Style.Object(t.atoms.border_contrast_low),
            RescriptUi.pxLg,
            RescriptUi.pyLg,
          ])}
        >
          <ProfilePagedCardsUi.FeedCard view={asView(item)} />
        </Bindings.NativeView>
      } else {
        React.null
      },
    (l, t, error, refetch, onPressRetryLoadMore, preferences, navigation, isSelf),
  )
  React.useEffect3(() => {
    if ProfileFollowListUi.isNative && enabled->Option.getOr(false) {
      switch scrollElRef.current {
      | Nullable.Value(list) => setScrollViewTag(ProfileSectionUi.findListNativeTag(list))
      | _ => ()
      }
    }
    None
  }, (enabled, scrollElRef, setScrollViewTag))
  let renderFooter = React.useCallback6(
    () =>
      isEmpty
        ? React.null
        : <Lists.Footer
            hasNextPage
            isFetchingNextPage
            onRetry=fetchNextPage
            error={Nullable.make(ProfileListUi.cleanError(error))}
            height={Nullable.make(180.0 + headerOffset)}
          />,
    (hasNextPage, error, isFetchingNextPage, headerOffset, fetchNextPage, isEmpty),
  )
  <Bindings.NativeView ?testID ?style>
    <ProfilePagedCardsUi.List
      testID={testID->Option.flatMap(id =>
        Bindings.JsValue.isTruthy(id) ? Some(id ++ "-flatlist") : None
      )}
      ref=scrollElRef
      data=items
      keyExtractor
      renderItem
      listFooter=renderFooter
      refreshing=isPTRing
      onRefresh
      headerOffset
      progressViewOffset={ProfileSectionUi.iosNumber(0.0)}
      removeClippedSubviews=true
      desktopFixedHeight=true
      onEndReached
      contentContainerStyle={{minHeight: height + headerOffset}}
    />
  </Bindings.NativeView>
})

let make = \"ProfileFeedgens"
