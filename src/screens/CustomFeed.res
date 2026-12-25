module Lingui = Bindings.Lingui

// The SDK info is forwarded unchanged to both header and feedback; the
// resolved URI determines the feed route just as in the original.
type scrollOptions = {animated: bool, offset: float}

type innerProps = {
  preferences: ProfileListScreenUi.preferences,
  feedInfo: FeedSourceInfo.t,
  feedParams: option<CustomFeedUi.feedParams>,
}

let \"CustomFeedScreenInner" = React.component(({feedInfo, feedParams}: innerProps) => {
  let {translate: l} = Lingui.useLingui()
  let {hasSession} = StarterPackHeaderUi.useSession()
  let {openComposer} = ProfileListScreenUi.useOpenComposer()
  let isScreenFocused = Bindings.ReactNavigation.useIsFocused()
  let t = RescriptUi.useTheme()
  ProfileListScreenUi.useSetTitle(FeedSourceInfo.displayName(feedInfo))
  let feed = "feedgen|" ++ FeedSourceInfo.uri(feedInfo)
  let (hasNew, setHasNew) = Bindings.ReactState.useBoolState(false)
  let (isScrolledDown, setIsScrolledDown) = Bindings.ReactState.useBoolState(false)
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let feedFeedback = CustomFeedUi.useFeedFeedback(feedInfo, hasSession, #feed)
  let scrollElRef: ProfileSectionUi.listRef = Bindings.Reanimated.useAnimatedNodeRef()
  let onScrollToTop = React.useCallback4(() => {
    switch scrollElRef.current {
    | Nullable.Value(list) =>
      let options: scrollOptions = {animated: AccountSecurityUi.isNative, offset: 0.}
      AddMembersFlowUi.scrollToOffset(list, options :> AddMembersFlowUi.scrollToOffset)
    | _ => ()
    }
    ProfileSectionUi.truncateAndInvalidate(queryClient, ProfileSectionUi.feedKey(feed))->ignore
    setHasNew(false)
  }, (scrollElRef, queryClient, feed, setHasNew))
  React.useEffect2(
    () => isScreenFocused ? Some(SearchShellUi.listenSoftReset(onScrollToTop)) : None,
    (onScrollToTop, isScreenFocused),
  )
  let renderPostsEmpty = React.useCallback1(
    () =>
      <StarterPackMainUi.EmptyState
        icon={EmptyStateUi.componentIcon(SvgIconHashtag.\"HashtagWide_Stroke1_Corner0_Rounded")}
        iconSize=#"2xl"
        message={l(Lingui.msgTag`This feed is empty.`)}
      />,
    [l],
  )
  let isVideoFeed = React.useMemo1(() => {
    let isBskyVideoFeed = CustomFeedUi.videoFeedUris->Array.includes(FeedSourceInfo.uri(feedInfo))
    let feedIsVideoMode =
      CustomFeedUi.contentMode(feedInfo) === Nullable.make(CustomFeedUi.contentModeVideo)
    AccountSecurityUi.isNative && (isBskyVideoFeed || feedIsVideoMode)
  }, [feedInfo])
  let isTrending =
    FeedSourceInfo.creatorDid(feedInfo)->String.toLowerCase == CustomFeedUi.trendingDid ||
      FeedSourceInfo.creatorHandle(feedInfo)->String.toLowerCase == CustomFeedUi.trendingHandle
  <>
    <CustomFeedUi.Header info=feedInfo isTrending />
    <CustomFeedUi.FeedbackProvider value=feedFeedback>
      <CustomFeedUi.PostFeed
        enabled=true
        description={isTrending ? FeedSourceInfo.description(feedInfo) : Nullable.undefined}
        feed
        feedParams
        pollInterval=60000.
        disablePoll=hasNew
        onHasNew=setHasNew
        scrollElRef
        onScrolledDownChange=setIsScrolledDown
        renderEmptyState=renderPostsEmpty
        isVideoFeed
      />
    </CustomFeedUi.FeedbackProvider>
    {isScrolledDown || hasNew
      ? <ProfileSectionUi.LoadLatestBtn
          onPress=onScrollToTop label={l(Lingui.msgTag`Load new posts`)} showIndicator=hasNew
        />
      : Bindings.ReactElements.falseNode}
    {hasSession
      ? <ProfileListScreenUi.Fab
          testID="composeFAB"
          onPress={() => openComposer({logContext: #Fab})}
          icon={React.jsx(
            SvgIconEditBig.\"EditBig_Stroke2_Corner2_Rounded",
            dict{
              "size": Bindings.JsValue.toUnknown("lg"),
              "fill": Bindings.JsValue.toUnknown(t.palette->RescriptUi.white),
            },
          )}
          accessibilityRole=#button
          accessibilityLabel={l(Lingui.msgTag`New post`)}
          accessibilityHint=""
        />
      : Bindings.ReactElements.falseNode}
  </>
})

type intermediateProps = {feedUri: string, feedParams: option<CustomFeedUi.feedParams>}

let intermediate = React.component(({feedUri, feedParams}: intermediateProps) => {
  let {data: preferences} = ProfileListScreenUi.usePreferencesQuery()
  let {data: info} = FeedSourceInfo.useFeedSourceInfoQuery({uri: feedUri})
  switch (preferences, info) {
  | (Nullable.Value(preferences), Nullable.Value(feedInfo))
    if Bindings.JsValue.isTruthy(preferences) && Bindings.JsValue.isTruthy(feedInfo) =>
    React.jsx(\"CustomFeedScreenInner", {preferences, feedInfo, feedParams})
  | _ =>
    <CustomFeedUi.Content>
      <CustomFeedUi.HeaderSkeleton />
      <CustomFeedUi.PostFeedSkeleton />
    </CustomFeedUi.Content>
  }
})

let \"CustomFeedScreen" = React.component(({route}: CustomFeedUi.screenProps) => {
  let params = route.params
  let rkey = params.rkey
  let handleOrDid = params.name
  let feedCacheKey = route.params.feedCacheKey
  // The original TS React Compiler memoizes this object by the route key.
  let feedParams: option<CustomFeedUi.feedParams> = React.useMemo1(() =>
    if Bindings.JsValue.isTruthy(feedCacheKey) {
      Some({CustomFeedUi.feedCacheKey: feedCacheKey})
    } else {
      None
    }
  , [feedCacheKey])
  let {translate: l} = Lingui.useLingui()
  let uri = React.useMemo2(
    () =>
      UrlHelpers.makeRecordUri(
        handleOrDid,
        "app.bsky.feed.generator",
        rkey,
      )->RescriptAtproto.AtUri.uriStringToString,
    (rkey, handleOrDid),
  )
  let query = ResolveUri.useResolveUriQuery(Nullable.make(uri))
  let error = Bindings.ReactQuery.observedError(query)
  let resolvedUri = Bindings.ReactQuery.observedDataNullable(query)
  let refetch = Bindings.ReactQuery.observedRefetch(query)
  let isRefetching = Bindings.ReactQuery.isRefetchingObserved(query)
  if Bindings.JsValue.isTruthy(error) && !isRefetching {
    <LayoutHeaderUi.Screen testID="customFeedScreenError">
      <CustomFeedUi.ErrorScreen
        showHeader=true
        title={l(Lingui.msgTag`Could not load feed`)}
        message={ProfileListUi.cleanError(error)}
        onPressTryAgain={() => refetch()->ignore}
      />
    </LayoutHeaderUi.Screen>
  } else {
    switch resolvedUri {
    | Nullable.Value(resolvedUri) if Bindings.JsValue.isTruthy(resolvedUri) =>
      <LayoutHeaderUi.Screen testID="customFeedScreen">
        {React.jsx(
          intermediate,
          {feedUri: resolvedUri.uri->RescriptAtproto.AtUri.uriStringToString, feedParams},
        )}
      </LayoutHeaderUi.Screen>
    | _ =>
      <LayoutHeaderUi.Screen testID="customFeedScreen">
        <CustomFeedUi.HeaderSkeleton />
        <CustomFeedUi.Content>
          <CustomFeedUi.PostFeedSkeleton />
        </CustomFeedUi.Content>
      </LayoutHeaderUi.Screen>
    }
  }
})

let make = \"CustomFeedScreen"
