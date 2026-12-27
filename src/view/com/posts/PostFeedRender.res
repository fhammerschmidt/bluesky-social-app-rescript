module Style = NativeStyle

// Both feed roots share the exact cached item/row representations. These
// app-local projections narrow the SDK-owned payload to existing render props
// without reconstructing records or their nested objects.
@get external presentationRecord: FeedPostTypes.item => PostPresentationUi.postRecord = "record"

@get
external presentationParent: FeedPostTypes.item => Nullable.t<PostRepliedTo.profile> =
  "parentAuthor"

// Feed numbering has both values; the shared thread renderer also accepts
// partial numbering. Pass the original complete object unchanged.
@get
external presentationNumbering: FeedPostTypes.item => option<ThreadItemPostNumber.numbering> =
  "postNumbering"

module SuggestedFollows = {
  let make = FeedInterstitials.\"SuggestedFollows"
}

module ProgressGuide = {
  let make = FeedInterstitials.\"ProgressGuide"
}

module LiveBanner = {
  let make = DiscoverFeedLiveEventFeedsAndTrendingBanner.\"DiscoverFeedLiveEventFeedsAndTrendingBanner"
}

module TrendingTopics = {
  let make = FeedTrendingTopics.\"FeedTrendingTopicsInterstitial"
}

type mode = Legacy | FollowingV2

type context = {
  renderEmptyState: unit => React.element,
  isPageFillLimited: bool,
  feed: string,
  error?: JsPromise.reason,
  onPressTryAgain: unit => unit,
  savedFeedConfig?: RescriptAtproto.SavedFeed.t,
  translate: Lingui.descriptor => string,
  onPressRetryLoadMore: unit => unit,
  feedType: string,
  feedUriOrActorDid?: string,
  feedTab?: VideoFeedSource.authorFilter,
  feedCacheKey?: [#discover | #explore],
  onPressShowLess: FeedFeedbackQueue.interaction => unit,
  theme: RescriptUi.theme,
}

let render = (mode, context: context, row: PostFeedRows.row, rowIndex: float) =>
  switch row {
  | PostFeedRows.EmptyRow(_) =>
    if context.isPageFillLimited {
      <RepliesFeedLimited />
    } else {
      context.renderEmptyState()
    }
  | Error(_) =>
    <PostFeedErrorMessage
      feedDesc=context.feed
      error=?context.error
      onPressTryAgain=context.onPressTryAgain
      savedFeedConfig=?context.savedFeedConfig
    />
  | RefreshError(_) => React.null
  | LoadMoreError(_) =>
    <LoadMoreRetryBtn
      label={context.translate(
        Lingui.msgTag`There was an issue fetching posts. Tap here to try again.`,
      )}
      onPress=context.onPressRetryLoadMore
    />
  | Loading(_) => <PostFeedSkeleton />
  | FeedShutdownMsg(_) => <FeedShutdownMsg feedUri={context.feedUriOrActorDid->Option.getUnsafe} />
  | Description({value}) =>
    <RichText
      value={SdkRichText.valueOfRichText(value)}
      style={Style.Array([
        RescriptUi.marginMd,
        RescriptUi.textMd,
        RescriptUi.leadingSnug,
        Style.Object(context.theme.atoms.text_contrast_high),
      ])}
    />
  | InterstitialFollows(_) => <SuggestedFollows feed=context.feed />
  | InterstitialProgressGuide(_) => <ProgressGuide />
  | AgeAssuranceBanner(_) => <AgeAssuranceDismissibleFeedBanner />
  | InterstitialFeedTrendingTopics({feedSliceIndex}) => <TrendingTopics feedSliceIndex />
  | LiveEventFeedsAndTrendingBanner(_) => <LiveBanner />
  | ComposerPrompt(_) => <ComposerPrompt />
  | InterstitialTrendingVideos(_) => <TrendingVideos />
  | FallbackMarker(_) => <DiscoverFallbackHeader />
  | SliceItem({slice, indexInSlice, showReplyTo}) =>
    let item = JsArray.getAtNumber(slice.items, indexInSlice)
    <PostFeedItem
      post=item.post
      record={presentationRecord(item)}
      postNumbering=?{presentationNumbering(item)}
      reason={indexInSlice === 0. ? Nullable.fromOption(slice.reason) : Nullable.undefined}
      feedContext={Nullable.fromOption(slice.feedContext)}
      reqId={Nullable.fromOption(slice.reqId)}
      moderation=item.moderation
      parentAuthor={presentationParent(item)}
      showReplyTo
      isThreadParent={PostFeedRows.isThreadParentAt(slice.items, indexInSlice)}
      isThreadChild={PostFeedRows.isThreadChildAt(slice.items, indexInSlice)}
      isThreadLastChild={PostFeedRows.isThreadChildAt(slice.items, indexInSlice) &&
      Int.toFloat(slice.items->Array.length) === indexInSlice + 1.}
      isParentBlocked=item.isParentBlocked
      isParentNotFound=item.isParentNotFound
      hideTopBorder={rowIndex === 0. && indexInSlice === 0.}
      rootPost={(slice.items->Array.getUnsafe(0)).post}
      onShowLess=context.onPressShowLess
    />
  | SliceViewFullThread({uri}) => <ViewFullThread uri />
  | VideoGridRowPlaceholder(_) =>
    <NativeView>
      <PostFeedVideoGridRow.RowPlaceholder />
      <PostFeedVideoGridRow.RowPlaceholder />
      <PostFeedVideoGridRow.RowPlaceholder />
    </NativeView>
  | VideoGridRow({items, sourceFeedUri}) =>
    let sourceContext = if context.feedType === "author" {
      VideoFeedSource.Author({
        did: context.feedUriOrActorDid->Option.getUnsafe,
        filter: context.feedTab->Option.getUnsafe,
      })
    } else {
      let uri = sourceFeedUri->Nullable.getUnsafe
      let sourceInterstitial = switch context.feedCacheKey {
      | Some(#discover) => #discover
      | Some(#explore) => #explore
      | None => #none
      }
      switch mode {
      | Legacy => VideoFeedSource.Feedgen({uri, sourceInterstitial})
      | FollowingV2 => VideoFeedSource.Feedgen({uri, sourceInterstitial, followingV2: true})
      }
    }
    <PostFeedVideoGridRow items sourceContext />
  | ShowLessFollowup(_) => <ShowLessFollowup />
  | Gap(_) => React.null
  }

let renderLegacy = (context, row, rowIndex) => render(Legacy, context, row, rowIndex)

type footerPhase = Fetching | PageFillLimit | EndOfFeed(unit => React.element) | Padding

type footerProps = {
  isFetchingNextPage: bool,
  shouldRenderPageFillLimit: bool,
  shouldRenderEndOfFeed: bool,
  renderEndOfFeed?: unit => React.element,
  headerOffset: float,
  bottomBarOffset: float,
}

let styles = NativeApi.StyleSheet.create({
  "feedFooter": Style.Object(dict{"paddingTop": JsValue.toUnknown(20.)}),
})

let renderFooter = (
  {
    isFetchingNextPage,
    shouldRenderPageFillLimit,
    shouldRenderEndOfFeed,
    ?renderEndOfFeed,
    headerOffset,
    bottomBarOffset,
  }: footerProps,
) => {
  // Clear the native tab bar or the fixed mobile-web bottom bar.
  let offset =
    Math.max(headerOffset, 32.) * (AppEnv.isWeb ? 1. : 2.) + (AppEnv.isWeb ? bottomBarOffset : 0.)
  let phase = if isFetchingNextPage {
    Fetching
  } else if shouldRenderPageFillLimit {
    PageFillLimit
  } else {
    switch renderEndOfFeed {
    | Some(render) if shouldRenderEndOfFeed => EndOfFeed(render)
    | _ => Padding
    }
  }
  switch phase {
  | Fetching =>
    <NativeView style={Style.Array([styles["feedFooter"]])}>
      <NativeControls.BareActivityIndicator />
      <NativeView style={Style.Object(dict{"height": JsValue.toUnknown(offset)})} />
    </NativeView>
  | PageFillLimit =>
    <NativeView style={Style.Object(dict{"minHeight": JsValue.toUnknown(offset)})}>
      <RepliesFeedLimited hasPosts=true />
    </NativeView>
  | EndOfFeed(render) =>
    <NativeView style={Style.Object(dict{"minHeight": JsValue.toUnknown(offset)})}>
      {render()}
    </NativeView>
  | Padding => <NativeView style={Style.Object(dict{"height": JsValue.toUnknown(offset)})} />
  }
}
