module Style = NativeStyle
module Post = RescriptAtproto.PostView
module Video = RescriptAtproto.VideoView
module Query = ReactQuery.SelectedInfinite

module ReportMetadataProvider = {
  let make = ReportDialogMetadataContext.\"Provider"
}

module FeedItemProvider = {
  let make = FeedFeedback.\"FeedItemProvider"
}

module FeedbackProvider = {
  let make = FeedFeedback.\"FeedFeedbackProvider"
}

module Footer = {
  let make = Lists.\"ListFooter"
}

type viewAttrs = {
  uri: string,
  authorDid: string,
  isReply: bool,
  logContext: [#ImmersiveVideo],
  feedDescriptor: Nullable.t<string>,
}

@send external viewMetric: (PostUi.analytics, @as("post:view") _, viewAttrs) => unit = "metric"

let createPlayers = sources => {
  // Android typically cannot keep up with a 0.1-second interval.
  let interval = AppEnv.isAndroid ? 0.5 : 0.2
  sources->Array.map(source => {
    let player = ExpoVideo.createPlayer(source)
    ExpoVideo.setLoop(player, true)
    ExpoVideo.setTimeUpdateInterval(player, interval)
    player
  })
}

type itemProps = {
  player?: ExpoVideo.player,
  post: Post.t,
  embed: Video.t,
  active: bool,
  adjacent: bool,
  scrollGesture: GestureHandler.nativeGesture,
  moderation?: ProfileModeration.decision,
  feedContext: option<string>,
  reqId: option<string>,
}

module VideoItem = {
  @react.componentWithProps
  let make = (
    {
      ?player,
      post,
      embed,
      active,
      adjacent,
      scrollGesture,
      ?moderation,
      feedContext,
      reqId,
    }: itemProps,
  ) => {
    let analytics = PostUi.useAnalytics()
    let postShadow = PostShadow.usePostShadow(post)
    let {width, height} = NativeSafeArea.useFrame()
    let {sendInteraction, feedDescriptor} = FeedFeedback.useFeedFeedbackContext()
    let hasTrackedView = React.useRef(false)
    let hasTrackedVideoImpression = React.useRef(false)
    let uri = Post.uri(post)
    let authorDid = Post.authorDid(post)
    let presentation = Video.presentation(embed)
    ReactState.useEffect9(() => {
      if active {
        if !hasTrackedVideoImpression.current {
          hasTrackedVideoImpression.current = true
          VideoEmbedShared.impressionMetric(
            analytics,
            {
              postUri: Some(uri),
              postAuthorDid: Some(authorDid),
              context: #immersiveFeed,
              presentation: VideoEmbedShared.presentation(embed),
            },
          )
        }
        sendInteraction({
          item: Nullable.make(Post.uriString(post)),
          event: Nullable.make("app.bsky.feed.defs#interactionSeen"),
          feedContext: Nullable.fromOption(feedContext),
          reqId: Nullable.fromOption(reqId),
        })
        if !hasTrackedView.current {
          hasTrackedView.current = true
          viewMetric(
            analytics,
            {
              uri,
              authorDid,
              isReply: JsValue.isTruthy(PostPresentationUi.checkedRecord(post).reply),
              logContext: #ImmersiveVideo,
              feedDescriptor,
            },
          )
        }
      }
      None
    }, (
      analytics,
      active,
      uri,
      authorDid,
      presentation,
      feedContext,
      reqId,
      sendInteraction,
      feedDescriptor,
    ))
    // Native iOS preloads both adjacent players. Android renders only active.
    let shouldRenderVideo = active || (AppEnv.isIos && adjacent)
    let content =
      <NativeView
        style={Style.Array([
          RescriptUi.relative,
          Style.Object(
            dict{"height": JsValue.toUnknown(height), "width": JsValue.toUnknown(width)},
          ),
        ])}
      >
        {switch postShadow {
        | PostShadow.Tombstone(_) =>
          <NativeView
            style={Style.Array([
              RescriptUi.absolute,
              RescriptUi.inset0,
              RescriptUi.z20,
              RescriptUi.alignCenter,
              RescriptUi.justifyCenter,
              Style.Object(dict{"backgroundColor": JsValue.toUnknown("rgba(0, 0, 0, 0.8)")}),
            ])}
          >
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.text2xl,
                RescriptUi.fontBold,
                RescriptUi.textCenter,
                RescriptUi.leadingTight,
                RescriptUi.mxXl,
              ])}
            >
              {Lingui.trans(Lingui.msgTag`Post has been deleted`)}
            </RescriptUi.Text>
          </NativeView>
        | Post(shadow) =>
          <>
            <VideoFeedOverlay.Placeholder embed />
            {switch player {
            | Some(player) if shouldRenderVideo =>
              <VideoFeedPlayback.Item
                key={VideoFeedFeedback.getVideoMediaKey({
                  postUri: uri,
                  playlist: Video.playlist(embed),
                })}
                player
                embed
                post
                active
              />
            | _ => React.null
            }}
            {switch moderation {
            | Some(moderation) =>
              <VideoFeedOverlay
                ?player post={PostShadow.asPostView(shadow)} embed active scrollGesture moderation
              />
            | _ => ReactElements.undefined
            }}
          </>
        }}
      </NativeView>
    <ReportMetadataProvider
      key=uri
      children={Some(
        <FeedItemProvider
          value={Nullable.make(
            (
              {
                uri: Nullable.make(Post.uriString(post)),
                authorDid,
                feedContext: Nullable.fromOption(feedContext),
                reqId: Nullable.fromOption(reqId),
                via: Nullable.undefined,
              }: FeedFeedback.feedItem
            ),
          )}
        >
          {content}
        </FeedItemProvider>,
      )}
    />
  }

  let make = React.memo(make)
}

type feedItem = {
  @as("_reactKey") reactKey: string,
  moderation: ProfileModeration.decision,
  post: Post.t,
  video: Video.t,
  feedContext: option<string>,
  reqId: option<string>,
}

type selectedPage = {slices: array<FeedPostSelection.t>}
type selectedData = {pages: array<selectedPage>}

@get @return(nullable)
external legacyData: LegacyPostFeedQuery.result => option<selectedData> = "data"

@get @return(nullable) external followingData: PostFeed.result => option<selectedData> = "data"

type feedQuery = {
  data: option<selectedData>,
  error: Nullable.t<unknown>,
  hasNextPage: bool,
  isFetchingNextPage: bool,
  fetchNextPage: unit => promise<unknown>,
}

let queryView = (query, data): feedQuery => {
  data,
  error: Query.selectedError(query),
  hasNextPage: Query.selectedHasNextPage(query),
  isFetchingNextPage: Query.selectedIsFetchingNextPage(query),
  fetchNextPage: Query.selectedFetchNextPageUnknown(query),
}

let playlist = (item: option<feedItem>) =>
  item
  ->Option.flatMap(item =>
    LexiconBindings.asType(LexiconBindings.typedVideoView, Post.embed(item.post))
    ->Nullable.toOption
    ->Option.map(Video.playlist)
  )
  ->Option.filter(source => source !== "")

let selectVideos = (data, initialPostUri) => {
  let videos = data->Option.mapOr([], data =>
    data.pages->Array.flatMap(page => {
      let items = []
      for slice of Array.asIterable(page.slices) {
        switch slice.items->Array.find(item => item.uri === slice.feedPostUri) {
        | Some(item) =>
          switch LexiconBindings.asType(LexiconBindings.typedVideoView, Post.embed(item.post)) {
          | Nullable.Value(video) =>
            Array.push(
              items,
              {
                reactKey: item.reactKey,
                moderation: item.moderation,
                post: item.post,
                video,
                feedContext: slice.feedContext,
                reqId: slice.reqId,
              },
            )->ignore
          | _ => ()
          }
        | None => ()
        }
      }
      items
    })
  )
  let start = videos->Array.findIndex(video => Some(Post.uri(video.post)) === initialPostUri)
  start > 0 ? videos->Array.slice(~start) : videos
}

type viewableItem = {index: Nullable.t<int>}
type viewableItems = {viewableItems: array<viewableItem>}
type listItem = {item: feedItem, index: int}
type viewabilityConfig = {itemVisiblePercentThreshold: float, minimumViewTime: float}
let viewabilityConfig = {itemVisiblePercentThreshold: 100., minimumViewTime: 0.}

module List = {
  type props = {
    disableTabletLayout: bool,
    data: array<feedItem>,
    renderItem: listItem => React.element,
    keyExtractor: feedItem => string,
    initialNumToRender: float,
    maxToRenderPerBatch: float,
    windowSize: float,
    pagingEnabled: bool,
    @as("ListFooterComponent") footer: React.element,
    onEndReached: unit => unit,
    showsVerticalScrollIndicator: bool,
    onViewableItemsChanged: viewableItems => unit,
    viewabilityConfig: viewabilityConfig,
  }

  @module("#/view/com/util/List") external make: React.component<props> = "List"
}

@module("#/lib/strings/errors") external cleanError: Nullable.t<unknown> => string = "cleanError"
let keyExtractor = (item: feedItem) => item.reactKey

let feedDescriptor = params => {
  // Route arguments arrive from native navigation, not just typed constructors.
  switch VideoFeedSource.kind(params) {
  | "feedgen" | "author" =>
    switch params {
    | Feedgen({uri}) => `feedgen|${uri}`
    | Author({did, filter}) => `author|${did}|${(filter :> string)}`
    }
  | _ =>
    JsExn.throw(
      JsError.make(`Invalid video feed params ${JsObject.stringify(JsValue.toUnknown(params))}`),
    )
  }
}

module Feed = {
  @react.component
  let make = () => {
    let {params}: ReactNavigation.route<VideoFeedSource.t> = ReactNavigation.useRoute()
    let isFocused = ReactNavigation.useIsFocused()
    let {hasSession} = SessionContexts.useSession()
    let {height} = NativeSafeArea.useFrame()
    let feedDesc = React.useMemo1(() => feedDescriptor(params), [params])
    let feedUri = switch params {
    | Feedgen({uri}) => Some(uri)
    | Author(_) => None
    }
    let rawFeedInfo =
      ReactQuery.fullData(FeedQueries.useFeedInfo(feedUri))->Option.getOr(Nullable.undefined)
    let feedback = FeedFeedback.useFeedFeedback(
      rawFeedInfo->Nullable.toOption->Nullable.fromOption,
      hasSession,
      #feed,
    )
    let cacheKey = switch params {
    | Feedgen(_) =>
      switch VideoFeedSource.sourceInterstitial(params) {
      | Some(#none) => None
      | Some(#discover) => Some(Some(#discover))
      | Some(#explore) => Some(Some(#explore))
      | None => Some(None)
      }
    | Author(_) => None
    }
    let isFollowingV2 = switch params {
    | Feedgen({?followingV2}) => followingV2 === Some(true)
    | Author(_) => false
    }
    let legacyParams =
      cacheKey->Option.map((key): LegacyPostFeedTypes.params => {feedCacheKey: ?key})
    let v2Params = cacheKey->Option.map((key): V2PostFeedTypes.params => {feedCacheKey: ?key})
    let legacy = LegacyPostFeedQuery.usePostFeedQuery(
      feedDesc,
      legacyParams,
      Some({enabled: !isFollowingV2}),
    )
    let v2 = PostFeed.usePostFeedQuery(feedDesc, v2Params, Some({enabled: isFollowingV2}))
    let selected = if isFollowingV2 {
      queryView(v2, followingData(v2))
    } else {
      queryView(legacy, legacyData(legacy))
    }
    let {data, error, hasNextPage, isFetchingNextPage, fetchNextPage} = selected
    let initialPostUri = switch params {
    | Feedgen({?initialPostUri}) | Author({?initialPostUri}) => initialPostUri
    }
    let videos = React.useMemo2(() => selectVideos(data, initialPostUri), (data, initialPostUri))
    let (currentSources, setCurrentSources) = ReactState.useArrayState([None, None, None])
    let (players, setPlayers) = ReactState.useOptionalDataState(None)
    let (currentIndex, setCurrentIndex) = ReactState.useIntState(0)
    let scrollGesture = GestureHandler.useNativeGesture()
    let renderItem = React.useCallback5(({item, index}: listItem) => {
      let slot = Int.mod(index, 3)
      let player = players->Option.map(players => players->Array.getUnsafe(slot))
      let source = currentSources->Array.getUnsafe(slot)
      <VideoItem
        ?player
        post=item.post
        embed=item.video
        active={isFocused && index === currentIndex && source === Some(Video.playlist(item.video))}
        adjacent={index === currentIndex - 1 || index === currentIndex + 1}
        moderation=item.moderation
        scrollGesture
        feedContext=item.feedContext
        reqId=item.reqId
      />
    }, (players, currentIndex, isFocused, currentSources, scrollGesture))
    let updateVideoState = React.useCallback3(index => {
      if videos->Array.length > 0 {
        let prev = videos->JsArray.at(index - 1)
        let curr = videos->JsArray.at(index)
        let next = videos->JsArray.at(index + 1)
        let prevVideo = playlist(prev)
        let currVideo = playlist(curr)
        let nextVideo = playlist(next)
        let prevSlot = Int.mod(index + 2, 3)
        let currSlot = Int.mod(index, 3)
        let nextSlot = Int.mod(index + 1, 3)
        let prevSource = currentSources->Array.getUnsafe(prevSlot)
        let currSource = currentSources->Array.getUnsafe(currSlot)
        let nextSource = currentSources->Array.getUnsafe(nextSlot)
        switch players {
        | None =>
          let sources = ["", "", ""]
          prevVideo->Option.forEach(source => sources->Array.setUnsafe(prevSlot, source))
          currVideo->Option.forEach(source => sources->Array.setUnsafe(currSlot, source))
          nextVideo->Option.forEach(source => sources->Array.setUnsafe(nextSlot, source))
          let players = createPlayers(sources)
          setPlayers(Some(players))
          if currVideo->Option.isSome {
            ExpoVideo.play(players->Array.getUnsafe(currSlot))
          }
        | Some(players) =>
          let prevPlayer = players->Array.getUnsafe(prevSlot)
          let currPlayer = players->Array.getUnsafe(currSlot)
          let nextPlayer = players->Array.getUnsafe(nextSlot)
          switch prevVideo {
          | Some(source) if prevVideo !== prevSource => ExpoVideo.replace(prevPlayer, source)
          | _ => ()
          }
          ExpoVideo.pause(prevPlayer)
          switch currVideo {
          | Some(source) =>
            if currVideo !== currSource {
              ExpoVideo.replace(currPlayer, source)
            }
            let hidden = switch curr {
            | Some(item) =>
              ProfileModeration.blur(ProfileModeration.ui(item.moderation, "contentView")) ||
              ProfileModeration.blur(ProfileModeration.ui(item.moderation, "contentMedia"))
            | None => false
            }
            if hidden {
              ExpoVideo.pause(currPlayer)
            } else {
              ExpoVideo.play(currPlayer)
            }
          | None => ()
          }
          switch nextVideo {
          | Some(source) if nextVideo !== nextSource => ExpoVideo.replace(nextPlayer, source)
          | _ => ()
          }
          ExpoVideo.pause(nextPlayer)
        }
        let updated = Array.copy(currentSources)
        for entry of Array.asIterable([
          (prevSlot, prevVideo),
          (currSlot, currVideo),
          (nextSlot, nextVideo),
        ]) {
          let (slot, source) = entry
          if source->Option.isSome && source !== currentSources->Array.getUnsafe(slot) {
            updated->Array.setUnsafe(slot, source)
          }
        }
        if (
          [0, 1, 2]->Array.some(slot =>
            updated->Array.getUnsafe(slot) !== currentSources->Array.getUnsafe(slot)
          )
        ) {
          setCurrentSources(updated)
        }
      }
    }, (videos, currentSources, players))
    let updateInitially = FeedRootUi.useNonReactiveCallback(() => updateVideoState(currentIndex))
    ReactNavigation.useFocusEffectCleanup(React.useCallback2(() => {
        if players->Option.isNone {
          updateInitially()
        }
        () =>
          switch players {
          | Some(players) =>
            players->Array.forEach(ExpoVideo.release)
            setPlayers(None)
          | None => ()
          }
      }, (players, updateInitially)))
    let onViewableItemsChanged = React.useCallback1(({viewableItems}: viewableItems) =>
      switch viewableItems->Array.get(0) {
      | Some({index: Nullable.Value(index)}) =>
        setCurrentIndex(index)
        updateVideoState(index)
      | _ => ()
      }
    , [updateVideoState])
    let renderEndMessage = React.useCallback0(() => <VideoFeedOverlay.EndMessageView />)
    <FeedbackProvider value=feedback>
      <GestureHandler.NativeDetector gesture=scrollGesture>
        <List
          disableTabletLayout=true
          data=videos
          renderItem
          keyExtractor
          initialNumToRender=3.
          maxToRenderPerBatch=3.
          windowSize=6.
          pagingEnabled=true
          footer={<Footer
            hasNextPage
            isFetchingNextPage
            error={Nullable.make(cleanError(error))}
            onRetry=fetchNextPage
            height={Nullable.make(height)}
            showEndMessage=true
            renderEndMessage
            style={Style.Array([RescriptUi.justifyCenter, RescriptUi.border0])}
          />}
          onEndReached={() =>
            if hasNextPage && !isFetchingNextPage {
              fetchNextPage()->ignore
            }}
          showsVerticalScrollIndicator=false
          onViewableItemsChanged
          viewabilityConfig
        />
      </GestureHandler.NativeDetector>
    </FeedbackProvider>
  }
}

@react.component
let make = () => {
  let {top} = NativeSafeArea.useInsets()
  let {params}: ReactNavigation.route<VideoFeedSource.t> = ReactNavigation.useRoute()
  let theme = RescriptUi.useTheme()
  ReactNavigation.useFocusEffectCleanup(React.useCallback1(() => {
      RescriptUi.setSystemUITheme(#lightbox, theme)
      () => RescriptUi.setSystemUITheme(#theme, theme)
    }, [theme]))
  let isFocused = ReactNavigation.useIsFocused()
  LightStatusBar.useSetLightStatusBar(isFocused)
  <RescriptUi.ThemeProvider theme=#dark>
    <LayoutHeaderUi.Screen
      minimalShell=true
      fullBleed=true
      noInsetTop=true
      style={Style.Object(dict{"backgroundColor": JsValue.toUnknown("black")})}
    >
      <KeepAwake />
      <NativeView
        style={Style.Array([
          RescriptUi.absolute,
          RescriptUi.z50,
          Style.Object(
            dict{
              "top": JsValue.toUnknown(0),
              "left": JsValue.toUnknown(0),
              "right": JsValue.toUnknown(0),
              "paddingTop": JsValue.toUnknown(top),
            },
          ),
        ])}
      >
        <VideoFeedHeader sourceContext=params />
      </NativeView>
      <Feed />
    </LayoutHeaderUi.Screen>
  </RescriptUi.ThemeProvider>
}

let \"VideoFeed" = make
