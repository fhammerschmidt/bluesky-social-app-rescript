module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui

type props = {uri: string}

let renderItem = ({item, index}: ProfileListUi.item<ProfileListUi.like>) =>
  <ProfileCardUi.WithFollowButton
    key={item.actor->Profile.did} profile={item.actor} noBorder={index === 0}
  />

let keyExtractor = item => item.ProfileListUi.actor->Profile.did

let make = React.component(({uri}: props) => {
  let l = Lingui.useLingui().translate
  let initialNumToRender = ProfileListUi.useInitialNumToRender()
  let (isPTRing, setIsPTRing) = Bindings.ReactState.useBoolState(false)
  let {
    data: resolvedUri,
    error: resolveError,
    isLoading: isUriLoading,
  } = ProfileListUi.useResolveUriQuery(uri)
  let {
    data,
    isLoading: isLikedByLoading,
    isFetchingNextPage,
    hasNextPage,
    fetchNextPage,
    error: likedByError,
    refetch,
  } = ProfileListUi.useLikedByQuery(resolvedUri->Nullable.toOption->Option.map(value => value.uri))
  let error = ProfileListUi.combinedError(resolveError, likedByError)
  let isError = Bindings.JsValue.isTruthy(resolveError) || Bindings.JsValue.isTruthy(likedByError)
  let likes = React.useMemo1(
    () => ProfileListUi.flattenPages(data, page => page.ProfileListUi.likes),
    [data],
  )
  let onRefresh = React.useCallback2(
    () => ProfileListUi.refreshList(refetch, setIsPTRing, "Failed to refresh likes"),
    (refetch, setIsPTRing),
  )
  let onEndReached = React.useCallback4(
    () =>
      ProfileListUi.loadNextPage(
        fetchNextPage,
        isFetchingNextPage || !hasNextPage || isError,
        "Failed to load more likes",
      ),
    (isFetchingNextPage, hasNextPage, isError, fetchNextPage),
  )
  if likes->Array.length < 1 {
    <Lists.Placeholder
      isLoading={isUriLoading || isLikedByLoading}
      isError
      emptyType=#results
      emptyTitle={Nullable.make(l(Lingui.msgTag`No likes yet`))}
      emptyMessage={Nullable.make(
        l(Lingui.msgTag`Nobody has liked this yet. Maybe you should be the first!`),
      )}
      errorMessage={Nullable.make(ProfileListUi.cleanError(error))}
      onRetry=?{isError ? Some(refetch) : None}
      topBorder=false
      sideBorders={Nullable.make(false)}
    />
  } else {
    <ProfileListUi.List
      data=likes
      renderItem
      keyExtractor
      refreshing=isPTRing
      onRefresh
      onEndReached
      onEndReachedThreshold=3.
      listFooterComponent={<Lists.Footer
        isFetchingNextPage
        error={Nullable.make(ProfileListUi.cleanError(error))}
        onRetry=fetchNextPage
      />}
      initialNumToRender
      windowSize=11
      sideBorders=false
    />
  }
})

let \"LikedByList" = make
