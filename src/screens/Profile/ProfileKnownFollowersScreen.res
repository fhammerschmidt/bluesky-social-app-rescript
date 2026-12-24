module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui

let renderItem = ({item, index}: ProfileListUi.item<Profile.view>) =>
  <ProfileCardUi.WithFollowButton key={item->Profile.did} profile=item noBorder={index === 0} />

let keyExtractor = Profile.did

let \"ProfileKnownFollowersScreen" = React.component(({route}: ProfileScreenUi.props) => {
  let l = Lingui.useLingui().translate
  let initialNumToRender = ProfileListUi.useInitialNumToRender()
  let name = route.params.name
  let (isPTRing, setIsPTRing) = Bindings.ReactState.useBoolState(false)
  let {
    data: resolvedDid,
    isLoading: isDidLoading,
    error: resolveError,
  } = ProfileScreenUi.useResolveDidQuery(name)
  let {
    data,
    isLoading: isFollowersLoading,
    isFetchingNextPage,
    hasNextPage,
    fetchNextPage,
    error,
    refetch,
  } = ProfileListUi.useProfileKnownFollowersQuery(resolvedDid)
  let onRefresh = () =>
    ProfileListUi.refreshList(refetch, setIsPTRing, "Failed to refresh followers")
  let onEndReached = () =>
    ProfileListUi.loadNextPage(
      fetchNextPage,
      isFetchingNextPage || !hasNextPage || Bindings.JsValue.isTruthy(error),
      "Failed to load more followers",
    )
  let followers = React.useMemo1(
    () => ProfileListUi.flattenPages(data, page => page.ProfileListUi.followers),
    [data],
  )
  let isError = Bindings.JsValue.isTruthy(ProfileListUi.combinedError(resolveError, error))
  <LayoutHeaderUi.Screen>
    <ViewHeader title={l(Lingui.msgTag`Followers you know`)} />
    {followers->Array.length < 1
      ? <Lists.Placeholder
          isLoading={isDidLoading || isFollowersLoading}
          isError
          emptyType=#results
          emptyMessage={Nullable.make(
            l(Lingui.msgTag`You don't follow any users who follow @${Lingui.Text(name)}.`),
          )}
          errorMessage={Nullable.make(
            ProfileListUi.cleanError(ProfileListUi.combinedError(resolveError, error)),
          )}
          onRetry=?{isError ? Some(refetch) : None}
          topBorder=false
          sideBorders={Nullable.make(false)}
        />
      : <ProfileListUi.List
          data=followers
          renderItem
          keyExtractor
          refreshing=isPTRing
          onRefresh
          onEndReached
          onEndReachedThreshold=4.
          listFooterComponent={<Lists.Footer
            isFetchingNextPage
            error={Nullable.make(ProfileListUi.cleanError(error))}
            onRetry=fetchNextPage
          />}
          desktopFixedHeight=true
          initialNumToRender
          windowSize=11
          sideBorders=false
        />}
  </LayoutHeaderUi.Screen>
})
