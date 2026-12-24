module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module Navigation = Bindings.ReactNavigation

type props = {name: string}

let renderItem = ({item, index}: ProfileListUi.item<Profile.view>, contextProfileDid) =>
  <ProfileCardUi.WithFollowButton
    key={item->Profile.did}
    profile=item
    noBorder={index === 0}
    position={index + 1}
    contextProfileDid=?contextProfileDid
  />

let keyExtractor = Profile.did

let make = React.component(({name}: props) => {
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let initialNumToRender = ProfileListUi.useInitialNumToRender()
  let currentDid = ProfileFollowListUi.userDid()
  let navigation = Navigation.useNavigation()
  let isSortEnabled = ProfileFollowListUi.useSortEnabled(ax)
  let onPressFindAccounts = React.useCallback1(() =>
    if ProfileFollowListUi.isWeb {
      navigation->Navigation.navigateWithParams("Search", dict{})
    } else {
      navigation->Navigation.dispatch(ProfileFollowListUi.getTabNavigationAction("Search"))
      navigation->Navigation.popToTop
    }
  , [navigation])
  let (isPTRing, setIsPTRing) = Bindings.ReactState.useBoolState(false)
  let {
    data: resolvedDid,
    isLoading: isDidLoading,
    error: resolveError,
  } = ProfileScreenUi.useResolveDidQuery(name)
  let isMe = resolvedDid === currentDid
  let sort = isMe ? #latest : #top
  let {
    data,
    isLoading: isFollowsLoading,
    isFetchingNextPage,
    hasNextPage,
    fetchNextPage,
    error,
    refetch,
  } = ProfileFollowListUi.useProfileFollowsQuery(resolvedDid, {sort: sort})
  let isError = Bindings.JsValue.isTruthy(resolveError) || Bindings.JsValue.isTruthy(error)
  let follows = React.useMemo1(
    () => ProfileListUi.flattenPages(data, page => page.ProfileFollowListUi.follows),
    [data],
  )
  ProfileFollowTracking.usePagination(
    Following,
    ax,
    ProfileFollowListUi.pageLength(data),
    resolvedDid,
    follows->Array.length,
    sort,
    isSortEnabled,
  )
  let onRefresh = React.useCallback2(
    () =>
      ProfileListUi.refreshListWithError(refetch, setIsPTRing, "Failed to refresh follows", #error),
    (refetch, setIsPTRing),
  )
  let onEndReached = React.useCallback4(
    () =>
      ProfileListUi.loadNextPageWithError(
        fetchNextPage,
        isFetchingNextPage || !hasNextPage || Bindings.JsValue.isTruthy(error),
        "Failed to load more follows",
        #error,
      ),
    (isFetchingNextPage, hasNextPage, error, fetchNextPage),
  )
  let renderItemWithContext = React.useCallback1(
    item => renderItem(item, resolvedDid),
    [resolvedDid],
  )
  ProfileFollowTracking.useView(Following, ax, resolvedDid, isMe, sort, isSortEnabled)
  let onItemSeen = ProfileFollowTracking.useSeen(ax, follows, resolvedDid, sort, isSortEnabled)

  if follows->Array.length < 1 {
    <Lists.Placeholder
      isLoading={isDidLoading || isFollowsLoading}
      isError
      emptyType=#results
      emptyMessage={Nullable.make(
        isMe
          ? l(Lingui.msgTag`You are not following anyone yet`)
          : l(Lingui.msgTag`This user isn't following anyone.`),
      )}
      errorMessage={Nullable.make(
        ProfileListUi.cleanError(ProfileListUi.combinedError(resolveError, error)),
      )}
      onRetry=?{isError ? Some(refetch) : None}
      sideBorders={Nullable.make(false)}
      useEmptyState=true
      emptyStateIcon={SvgIconPeopleRemove2.\"PeopleRemove2_Stroke1_Corner0_Rounded"}
      emptyStateButton={{
        label: l(Lingui.msgTag`See suggested accounts`),
        text: l(Lingui.msgTag`See suggested accounts`),
        onPress: onPressFindAccounts,
        size: #tiny,
        color: #primary,
      }}
    />
  } else {
    <ProfileListUi.List
      data=follows
      renderItem=renderItemWithContext
      keyExtractor
      refreshing=isPTRing
      onRefresh={() => onRefresh()->ignore}
      onEndReached={() => onEndReached()->ignore}
      onEndReachedThreshold=4.
      onItemSeen
      listHeaderComponent={<FindContactsBannerNUX />}
      listFooterComponent={<Lists.Footer
        isFetchingNextPage
        error={Nullable.make(ProfileListUi.cleanError(error))}
        onRetry=fetchNextPage
      />}
      desktopFixedHeight=true
      initialNumToRender
      windowSize=11
      sideBorders=false
    />
  }
})

let \"ProfileFollows" = make
