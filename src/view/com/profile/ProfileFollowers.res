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
  let navigation = Navigation.useNavigation()
  let initialNumToRender = ProfileListUi.useInitialNumToRender()
  let currentDid = ProfileFollowListUi.userDid()
  let isSortEnabled = ProfileFollowListUi.useSortEnabled(ax)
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
    isLoading: isFollowersLoading,
    isFetchingNextPage,
    hasNextPage,
    fetchNextPage,
    error,
    refetch,
  } = ProfileFollowListUi.useProfileFollowersQuery(resolvedDid, {sort: sort})
  let isError = Bindings.JsValue.isTruthy(resolveError) || Bindings.JsValue.isTruthy(error)
  let followers = React.useMemo1(
    () => ProfileListUi.flattenPages(data, page => page.ProfileFollowListUi.followers),
    [data],
  )
  ProfileFollowTracking.usePagination(
    Followers,
    ax,
    ProfileFollowListUi.pageLength(data),
    resolvedDid,
    followers->Array.length,
    sort,
    isSortEnabled,
  )
  let onRefresh = React.useCallback2(
    () => ProfileListUi.refreshList(refetch, setIsPTRing, "Failed to refresh followers"),
    (refetch, setIsPTRing),
  )
  let onEndReached = React.useCallback4(
    () =>
      ProfileListUi.loadNextPage(
        fetchNextPage,
        isFetchingNextPage || !hasNextPage || Bindings.JsValue.isTruthy(error),
        "Failed to load more followers",
      ),
    (isFetchingNextPage, hasNextPage, error, fetchNextPage),
  )
  let renderItemWithContext = React.useCallback1(
    item => renderItem(item, resolvedDid),
    [resolvedDid],
  )
  ProfileFollowTracking.useView(Followers, ax, resolvedDid, isMe, sort, isSortEnabled)
  let onItemSeen = ProfileFollowTracking.useSeen(ax, followers, resolvedDid, sort, isSortEnabled)
  let (
    followersPromoDismissed,
    setFollowersPromoDismissed,
  ) = UseFollowersPromoDismissed.useFollowersPromoDismissed()
  let findContactsEnabled = CountryAllowlist.useIsFindContactsFeatureEnabledBasedOnGeolocation()
  // Mirror the native settings' geolocation and feature gates exactly.
  let features = ax->PostUi.features
  let followerCount = followers->Array.length
  let showFollowersPromo = Bindings.ReactState.useMemo8(
    () =>
      ProfileFollowListUi.isNative &&
      isMe &&
      findContactsEnabled &&
      !ProfileFollowListUi.contactsSettingDisabled(features) &&
      !followersPromoDismissed &&
      followerCount < 1 &&
      !isDidLoading &&
      !isFollowersLoading &&
      !isError,
    (
      features,
      findContactsEnabled,
      followerCount,
      followersPromoDismissed,
      isDidLoading,
      isError,
      isFollowersLoading,
      isMe,
    ),
  )

  <>
    {showFollowersPromo
      ? <FollowersPromoBanner
          onPress={() => navigation->Navigation.navigate("FindContactsSettings")}
          onDismiss={() => setFollowersPromoDismissed(Some(true))}
        />
      : Bindings.ReactElements.falseNode}
    {followers->Array.length < 1
      ? <Lists.Placeholder
          isLoading={isDidLoading || isFollowersLoading}
          isError
          emptyType=#results
          emptyMessage={Nullable.make(
            isMe
              ? l(Lingui.msgTag`No followers yet`)
              : l(Lingui.msgTag`This user doesn't have any followers.`),
          )}
          errorMessage={Nullable.make(
            ProfileListUi.cleanError(ProfileListUi.combinedError(resolveError, error)),
          )}
          onRetry=?{isError ? Some(refetch) : None}
          sideBorders={Nullable.make(false)}
          useEmptyState=true
          emptyStateIcon={SvgIconPeopleRemove2.\"PeopleRemove2_Stroke1_Corner0_Rounded"}
          emptyStateButton={{
            label: l(Lingui.msgTag`Go back`),
            text: l(Lingui.msgTag`Go back`),
            color: #secondary,
            size: #small,
            onPress: () => navigation->Navigation.goBack,
          }}
        />
      : <ProfileListUi.List
          data=followers
          renderItem=renderItemWithContext
          keyExtractor
          refreshing=isPTRing
          onRefresh={() => onRefresh()->ignore}
          onEndReached={() => onEndReached()->ignore}
          onEndReachedThreshold=4.
          onItemSeen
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
  </>
})

let \"ProfileFollowers" = make
