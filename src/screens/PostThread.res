module Style = NativeStyle
module PostView = RescriptAtproto.PostView

let parentChunkSize = PostThreadUi.isNative ? 5.0 : 20.0
let childrenChunkSize = 50.0

type mobileComposeProps = {onPressReply: unit => unit}

let \"MobileComposePrompt" = React.component(({onPressReply}: mobileComposeProps) => {
  let {footerHeight} = AppQrCardUi.useShellLayout()
  let animatedStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{"bottom": JsValue.toUnknown(Reanimated.get(footerHeight))},
  ))
  <Reanimated.View
    style={Style.Array([RescriptUi.fixed, RescriptUi.left0, RescriptUi.right0, animatedStyle])}
  >
    <ThreadComposePrompt onPressCompose=onPressReply />
  </Reanimated.View>
})

module MobileComposePrompt = {
  let make = \"MobileComposePrompt"
}

type props = {uri: string}

let \"PostThread" = React.component(@directive("'use no memo'") ({uri}: props) => {
  let analytics = PostUi.useAnalytics()
  let features = PostUi.features(analytics)
  let showViewCount = PostUi.enabled(
    features,
    ContentAndMediaSettings.postViewCountsEnable(features),
  )
  let {gtMobile} = RescriptUi.useBreakpoints()
  let {hasSession} = BadgeUi.useSession()
  let initialNumToRender = ProfileListUi.useInitialNumToRender()
  let {height: windowHeight} = NativeDimensions.useWindowDimensions()
  let anchorPostSource = PostSource.usePostSource(uri)
  // Only the tapped anchor is a feed item for feedback; the other rows get the feed.
  let anchorFeedItem = React.useMemo1(() =>
    switch anchorPostSource {
    | Some(source) if JsValue.isTruthy(source) =>
      Nullable.make(PostThreadUi.feedItemFromPostSource(source))
    | _ => Nullable.undefined
    }
  , [anchorPostSource])
  let feedFeedback = FeedFeedback.useFeedFeedback(
    switch anchorPostSource {
    | Some(source) if JsValue.isTruthy(source) => PostThreadUi.sourceInfo(source)
    | _ => Nullable.undefined
    },
    hasSession,
    #thread,
  )
  let thread = PostThreadModel.usePostThread({anchor: uri})
  let {?anchor, hasParents} = React.useMemo1(
    () => ThreadPaging.selectAnchor(Array.asIterable(thread.data.items)),
    [thread.data.items],
  )
  let anchorPost = switch anchor {
  | Some(item) => Nullable.make(ThreadRows.asPost(item).value.post)
  | None => Nullable.undefined
  }
  PostThreadUi.useSetPostTitle(
    switch anchorPost {
    | Nullable.Value(post) => Nullable.make(PostModeration.author(post))
    | _ => Nullable.undefined
    },
  )
  let seenPostUriRef = React.useRef(Nullable.null)
  React.useEffect3(() => {
    switch anchor {
    | Some(item) if item.kind == "threadPost" =>
      let post = ThreadRows.asPost(item).value.post
      let postUri = PostView.uri(post)
      if Nullable.make(postUri) !== seenPostUriRef.current {
        seenPostUriRef.current = Nullable.make(postUri)
        PostThreadUi.viewMetric(
          analytics,
          {
            uri: postUri,
            authorDid: PostView.authorDid(post),
            isReply: JsValue.isTruthy(PostPresentationUi.checkedRecord(post).reply),
            logContext: #Post,
            feedDescriptor: feedFeedback.feedDescriptor,
          },
        )
      }
    | _ => ()
    }
    None
  }, (analytics, anchor, feedFeedback.feedDescriptor))
  let trackThreadItemView = PostThreadUi.usePostViewTracking(#PostThreadItem)
  let openComposer = ThreadPostPresentation.composerValue(ThreadPostPresentation.useOpenComposer())
  let optimisticOnPostReply = PostThreadUi.useNonReactiveCallback((
    payload: option<ThreadPostPresentation.successData>,
  ) => {
    switch payload {
    | Some(payload) if JsValue.isTruthy(payload) =>
      switch payload.replyToUri {
      | Some(uri) if JsValue.isTruthy(uri) && JsArray.rawLength(payload.posts) != 0.0 =>
        PostThreadModel.insertRepliesResult(thread.actions, uri, payload.posts)->ignore
      | _ => ()
      }
    | _ => ()
    }
  })
  let onReplyToAnchor = PostThreadUi.useNonReactiveCallback(() => {
    switch anchor {
    | Some(item) if item.kind == "threadPost" =>
      let anchor = ThreadRows.asPost(item)
      switch PostShadow.getShadowedPost(anchor.value.post) {
      | PostShadow.Tombstone(_) => ()
      | PostShadow.Post(shadow) =>
        let post = PostShadow.asPostView(shadow)
        let record = PostShadow.getShadowedPostRecord(
          shadow,
          PostPresentationUi.checkedRecord(anchor.value.post),
        )
        openComposer({
          replyTo: {
            uri: anchor.uri,
            cid: PostView.cid(post),
            text: record.text,
            author: PostModeration.author(post),
            embed: PostView.embed(post),
            moderation: anchor.moderation,
            langs: record.langs,
          },
          onPostSuccess: Nullable.make(optimisticOnPostReply),
          logContext: #PostReply,
        })->ignore
        switch anchorFeedItem {
        | Nullable.Value(item) =>
          PostThreadUi.sendInteractionResult(
            feedFeedback,
            {
              item: item.uri,
              event: Nullable.make("app.bsky.feed.defs#interactionReply"),
              feedContext: item.feedContext,
              reqId: item.reqId,
            },
          )->ignore
        | _ => ()
        }
      }
    | _ => ()
    }
  })
  let isRoot = switch anchorPost {
  | Nullable.Value(post) => PostPresentationUi.checkedRecord(post).reply === Nullable.undefined
  | _ => false
  }
  let canReply = switch anchorPost {
  | Nullable.Value(post) =>
    switch PostView.viewer(post) {
    | Nullable.Value(viewer) => !JsValue.isTruthy(PostView.replyDisabled(viewer))
    | _ => true
    }
  | _ => true
  }
  let (maxParentCount, setMaxParentCount) = ReactState.FloatUpdate.useState(parentChunkSize)
  let (maxChildrenCount, setMaxChildrenCount) = ReactState.FloatUpdate.useState(childrenChunkSize)
  let totalParentCount = React.useRef(0.0)
  let totalChildrenCount = React.useRef(JsArray.rawLength(thread.data.items))
  let listRef: React.ref<Nullable.t<PostThreadUi.listMethods>> = React.useRef(Nullable.null)
  let anchorRef: React.ref<Nullable.t<NativeView.node>> = React.useRef(Nullable.null)
  let headerRef: React.ref<Nullable.t<NativeView.node>> = React.useRef(Nullable.null)
  // On cold load and parameter changes the anchor appears first, then parents.
  let (deferParents, setDeferParents) = ReactState.useBoolState(true)
  let shouldHandleScroll = React.useRef(true)
  let onContentSizeChangeWebOnly = PostThreadUi.webCallback(() => {
    switch (listRef.current, anchorRef.current, headerRef.current) {
    | (Nullable.Value(list), Nullable.Value(anchor), Nullable.Value(header))
      if shouldHandleScroll.current =>
      let anchorOffsetTop = NativeView.getBoundingClientRectWithTop(anchor).top
      let headerHeight = NativeView.getBoundingClientRectWithTop(header).height
      let offset = anchorOffsetTop - headerHeight
      PostThreadUi.scrollToOffset(list, {offset: offset})

      // Stop after a positive adjustment, or immediately at a root post.
      if offset > 0.0 || isRoot {
        shouldHandleScroll.current = false
      }
    | _ => ()
    }
  })
  let onContentSizeChangeNativeOnly = PostThreadUi.nativeCallback(() => {
    switch (listRef.current, anchorRef.current) {
    | (Nullable.Value(list), Nullable.Value(_)) if shouldHandleScroll.current =>
      // Native maintains the anchor position after prepending parents.
      PostThreadUi.scrollToNativeOffset(list, {animated: false, offset: 0.0})
      shouldHandleScroll.current = false
    | _ => ()
    }
  })
  let prepareForParamsUpdate = React.useCallback2(() => {
    setDeferParents(true)
    setMaxChildrenCount(ReactState.FloatUpdate.Set(childrenChunkSize))
    shouldHandleScroll.current = true
  }, (setDeferParents, setMaxChildrenCount))
  let setSortWrapped = React.useCallback2(sort => {
    prepareForParamsUpdate()
    PostThreadModel.setSortResult(thread.actions, sort)->ignore
  }, (thread, prepareForParamsUpdate))
  let setViewWrapped = React.useCallback2(view => {
    prepareForParamsUpdate()
    PostThreadModel.setViewResult(thread.actions, view)->ignore
  }, (thread, prepareForParamsUpdate))
  let onStartReached = () => {
    if !thread.state.isFetching && !deferParents && maxParentCount < totalParentCount.current {
      setMaxParentCount(ReactState.FloatUpdate.Modify(n => n + parentChunkSize))
    }
  }
  let onEndReached = () => {
    if !thread.state.isFetching && !deferParents && maxChildrenCount < totalChildrenCount.current {
      setMaxChildrenCount(ReactState.FloatUpdate.Modify(n => n + childrenChunkSize))
    }
  }
  let slices = React.useMemo4(
    () =>
      ThreadPaging.sliceItems(
        thread.data.items,
        deferParents,
        maxParentCount,
        maxChildrenCount,
        totalParentCount,
        totalChildrenCount,
      ),
    (thread, deferParents, maxParentCount, maxChildrenCount),
  )
  let (showReplySkeletons, setShowReplySkeletons) = ReactState.useBoolState(false)
  React.useEffect2(() => {
    if thread.state.isPlaceholderData && !showReplySkeletons {
      React.startTransition(() => setShowReplySkeletons(true))
    }
    None
  }, (thread.state.isPlaceholderData, showReplySkeletons))
  let deferredSlices = React.useMemo2(
    () => ThreadPaging.deferReplySkeletons(slices, showReplySkeletons),
    (slices, showReplySkeletons),
  )
  let isTombstoneView = React.useMemo1(
    () => ThreadPaging.isTombstoneView(deferredSlices),
    [deferredSlices],
  )
  let renderItem = React.useCallback6(
    row =>
      ThreadRows.renderItem(
        row,
        thread,
        optimisticOnPostReply,
        onReplyToAnchor,
        gtMobile,
        anchorFeedItem,
        showViewCount,
        anchorRef,
        setDeferParents,
      ),
    (thread, optimisticOnPostReply, onReplyToAnchor, gtMobile, anchorFeedItem, showViewCount),
  )
  let defaultListFooterHeight = hasParents
    ? Nullable.make(windowHeight - 200.0)
    : Nullable.undefined
  <PostThreadModel.ContextProvider context=thread.context>
    <LayoutHeaderUi.Outer headerRef>
      <LayoutHeaderUi.BackButton />
      <LayoutHeaderUi.Content>
        <LayoutHeaderUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "Post", context: "description"}))}
        </LayoutHeaderUi.TitleText>
      </LayoutHeaderUi.Content>
      <LayoutHeaderUi.Slot>
        {React.jsx(
          HeaderDropdown.make,
          PostThreadUi.headerDropdownProps(
            ~sort=thread.state.sort,
            ~setSort=setSortWrapped,
            ~view=thread.state.view,
            ~setView=setViewWrapped,
          ),
        )}
      </LayoutHeaderUi.Slot>
    </LayoutHeaderUi.Outer>
    {JsValue.isTruthy(thread.state.error)
      ? React.jsx(
          ThreadError.make,
          PostThreadUi.threadErrorProps(
            ~error=Nullable.getUnsafe(thread.state.error),
            ~onRetry=thread.actions.refetch,
          ),
        )
      : React.jsx(
          FeedFeedback.\"FeedFeedbackProvider",
          {
            value: feedFeedback,
            children: <PostThreadUi.List
              ref=listRef
              data=deferredSlices
              renderItem
              keyExtractor=ThreadPaging.keyExtractor
              onContentSizeChange={PostThreadUi.platformCallbacks({
                web: onContentSizeChangeWebOnly,
                default_: onContentSizeChangeNativeOnly,
              })}
              onStartReached
              onEndReached
              onEndReachedThreshold=4.0
              onStartReachedThreshold=1.0
              onItemSeen={item => {
                if item.ThreadPaging.kind == "threadPost" && ThreadPaging.depth(item) != 0.0 {
                  trackThreadItemView(ThreadRows.asPost(item).value.post)->ignore
                }
              }}
              maintainVisibleContentPosition={{minIndexForVisible: 0.0}}
              disableVirtualization=PostThreadUi.isWeb
              desktopFixedHeight=true
              sideBorders=false
              listFooterComponent={<PostThreadUi.ListFooter
                height={PostThreadUi.platformHeight({
                  web: defaultListFooterHeight,
                  default_: deferParents
                    ? Nullable.make(windowHeight * 2.0)
                    : defaultListFooterHeight,
                })}
                style={isTombstoneView
                  ? Style.Object(dict{"borderTopWidth": JsValue.toUnknown(0)})
                  : Style.Undefined}
              />}
              initialNumToRender
              windowSize={thread.state.isPlaceholderData ? 1.0 : 7.0}
              maxToRenderPerBatch=5.0
              updateCellsBatchingPeriod=100.0
            />,
          },
        )}
    {!gtMobile && canReply && hasSession
      ? <MobileComposePrompt onPressReply=onReplyToAnchor />
      : ReactElements.falseNode}
  </PostThreadModel.ContextProvider>
})

let make = \"PostThread"
