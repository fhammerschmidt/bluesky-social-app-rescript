import {
  memo,
  useCallback,
  useEffect,
  useImperativeHandle,
  useMemo,
  useRef,
  useState,
} from 'react'
import {
  AppState,
  Dimensions,
  LayoutAnimation,
  type ListRenderItemInfo,
  type StyleProp,
  View,
  type ViewStyle,
} from 'react-native'
import {useSharedValue} from 'react-native-reanimated'
import {type RichText as RichTextType} from '@bsky/sdk/richtext'
import {useLingui} from '@lingui/react'
import {useQueryClient} from '@tanstack/react-query'

import {DISCOVER_FEED_URI} from '#/lib/constants'
import {useBottomBarOffset} from '#/lib/hooks/useBottomBarOffset'
import {useInitialNumToRender} from '#/lib/hooks/useInitialNumToRender'
import {useNonReactiveCallback} from '#/lib/hooks/useNonReactiveCallback'
import {ScrollProvider} from '#/lib/ScrollContext'
import {isNetworkError} from '#/lib/strings/errors'
import {logger} from '#/logger'
import {usePostAuthorShadowFilter} from '#/state/cache/profileShadow'
import {listenPostCreated} from '#/state/events'
import {useTrendingSettings} from '#/state/preferences/TrendingPreferences'
import {STALE} from '#/state/queries'
import {truncateAndInvalidate} from '#/state/queries/util'
import {useSession} from '#/state/session'
import {useProgressGuide} from '#/state/shell/progressGuide'
import {useSelectedFeed} from '#/state/shell/selectedFeed'
import {track} from '#/view/com/posts/postFeedImpressions'
import {renderFooter} from '#/view/com/posts/PostFeedRender'
import {
  getItemsForFeedback as feedbackItems,
  getPostPosition as feedPostPosition,
  isThreadChildAt as threadChildAt,
  isThreadParentAt as threadParentAt,
} from '#/view/com/posts/postFeedRows'
import {List, type ListRef} from '#/view/com/util/List'
import {useBreakpoints, useLayoutBreakpoints, useTheme} from '#/alf'
import {useInternalState as useAgeAssuranceBannerState} from '#/components/ageAssurance/AgeAssuranceDismissibleFeedBanner'
import {useAnalytics} from '#/analytics'
import {IS_IOS, IS_NATIVE} from '#/env'
import {useFeedFeedbackContext} from '#/features/feedFeedback/FeedFeedback'
import {isFollowingV2Eligible} from '#/features/followingV2/eligibility'
import {useLiveNowConfig} from '#/features/liveNow'
import {type app} from '#/lexicons'
import {renderFollowingV2} from './FollowingV2FeedRender'
import {plan as planFollowingV2} from './followingV2PostFeedRows'
import {mixSamples} from './mixSamples'
import {PrependPill} from './PrependPill'
import {
  type AuthorFilter,
  type FeedDescriptor,
  type FeedParams,
  type FeedPostSlice,
  type FeedPostSliceItem,
  hasUnseenPosts,
  pollLatest,
  RQKEY,
  usePostFeedFetcher,
  usePostFeedGapFill,
  usePostFeedPrepend,
  usePostFeedQuery,
  usePostFeedRefresh,
} from './queries/postFeed'
import {useSavedFeedSamples} from './queries/savedFeedSamples'
import {useAnchorCorrectionScrollHandlers} from './useAnchorCorrectionScrollHandlers'
import {useListRest} from './useListRest'
import {useNewPostsCheck} from './useNewPostsCheck'
import {usePrependPill} from './usePrependPill'
import {useSettleAtTop} from './useSettleAtTop'
import {useSettleScrollHandlers} from './useSettleScrollHandlers'

export type FeedRow =
  | {
      type: 'loading'
      key: string
    }
  | {
      type: 'empty'
      key: string
    }
  | {
      type: 'error'
      key: string
    }
  | {
      type: 'loadMoreError'
      key: string
    }
  | {
      type: 'refreshError'
      key: string
      error: Error
    }
  | {
      type: 'feedShutdownMsg'
      key: string
    }
  | {
      type: 'fallbackMarker'
      key: string
    }
  | {
      type: 'description'
      key: string
      value: RichTextType
    }
  | {
      type: 'sliceItem'
      key: string
      slice: FeedPostSlice
      indexInSlice: number
      showReplyTo: boolean
    }
  | {
      type: 'videoGridRowPlaceholder'
      key: string
    }
  | {
      type: 'videoGridRow'
      key: string
      items: FeedPostSliceItem[]
      sourceFeedUri: string
      feedContexts: (string | undefined)[]
      reqIds: (string | undefined)[]
    }
  | {
      type: 'sliceViewFullThread'
      key: string
      uri: string
    }
  | {
      type: 'interstitialFollows'
      key: string
    }
  | {
      type: 'interstitialProgressGuide'
      key: string
    }
  | {
      type: 'interstitialFeedTrendingTopics'
      key: string
      feedSliceIndex: number
    }
  | {
      type: 'interstitialTrendingVideos'
      key: string
    }
  | {
      type: 'showLessFollowup'
      key: string
    }
  | {
      type: 'ageAssuranceBanner'
      key: string
    }
  | {
      type: 'composerPrompt'
      key: string
    }
  | {
      type: 'liveEventFeedsAndTrendingBanner'
      key: string
    }
  | {
      type: 'gap'
      key: string
      /** The cursor of the page above the gap. */
      cursor: string
      isOpen: boolean
    }

export function getItemsForFeedback(feedRow: FeedRow): {
  item: FeedPostSliceItem
  feedContext: string | undefined
  reqId: string | undefined
}[] {
  return feedbackItems(feedRow)
}

export type PostFeedRef = {
  /** Refreshes the feed in one write. Callers log their own metric. */
  refresh: () => Promise<void>
}

// DISABLED need to check if this is causing random feed refreshes -prf
// const REFRESH_AFTER = STALE.HOURS.ONE
const CHECK_LATEST_AFTER = STALE.SECONDS.THIRTY

/**
 * Rows that show posts. The rows above the first of them are headers, which
 * `maintainVisibleContentPosition` mustn't anchor on.
 */
const POST_ROW_TYPES: ReadonlySet<FeedRow['type']> = new Set([
  'sliceItem',
  'sliceViewFullThread',
  'showLessFollowup',
  'videoGridRow',
  'fallbackMarker',
  'gap',
])

let PostFeed = ({
  feed,
  description,
  feedParams,
  ignoreFilterFor,
  style,
  enabled,
  isActive = false,
  pollInterval,
  disablePoll,
  scrollElRef,
  onScrolledDownChange,
  onHasNew,
  renderEmptyState,
  renderEndOfFeed,
  testID,
  headerOffset = 0,
  progressViewOffset,
  desktopFixedHeightOffset,
  ListHeaderComponent,
  extraData,
  savedFeedConfig,
  initialNumToRender: initialNumToRenderOverride,
  isVideoFeed = false,
  ref,
}: {
  feed: FeedDescriptor
  description?: RichTextType
  feedParams?: FeedParams
  ignoreFilterFor?: string
  style?: StyleProp<ViewStyle>
  enabled?: boolean
  /**
   * Whether this is the feed on screen: the focused page of a focused Home.
   * Only then does anchored Following check for new posts, and offer the
   * posts it put on top with the pill.
   */
  isActive?: boolean
  pollInterval?: number
  disablePoll?: boolean
  scrollElRef?: ListRef
  onHasNew?: (v: boolean) => void
  onScrolledDownChange?: (isScrolledDown: boolean) => void
  renderEmptyState: () => React.ReactElement
  renderEndOfFeed?: () => React.ReactElement
  testID?: string
  headerOffset?: number
  progressViewOffset?: number
  desktopFixedHeightOffset?: number
  ListHeaderComponent?: () => React.ReactElement
  extraData?: Record<string, unknown>
  savedFeedConfig?: app.bsky.actor.defs.SavedFeed
  initialNumToRender?: number
  isVideoFeed?: boolean
  lastFetchDate?: () => number
  ref?: React.Ref<PostFeedRef>
}): React.ReactNode => {
  const ax = useAnalytics()
  const t = useTheme()
  const {_: l} = useLingui()
  const queryClient = useQueryClient()
  const {currentAccount, hasSession} = useSession()
  const initialNumToRender = useInitialNumToRender()
  const feedFeedback = useFeedFeedbackContext()
  const [isPTRing, setIsPTRing] = useState(false)
  // eslint-disable-next-line react-hooks/purity
  const lastFetchRef = useRef<number>(Date.now())
  const [feedType, feedUriOrActorDid, feedTab] = feed.split('|')
  const {gtMobile} = useBreakpoints()
  const {rightNavVisible} = useLayoutBreakpoints()
  const areVideoFeedsEnabled = IS_NATIVE

  const trendingIndices = ax.features.getValue(
    ax.features.TrendingDiscoverValues,
    {
      topics: 5,
      accounts: 15,
      videos: 30,
    },
  )

  const [hasPressedShowLessUris, setHasPressedShowLessUris] = useState(
    () => new Set<string>(),
  )
  const onPressShowLess = useCallback(
    (interaction: app.bsky.feed.defs.Interaction) => {
      if (interaction.item) {
        const uri = interaction.item
        setHasPressedShowLessUris(prev => new Set([...prev, uri]))
        LayoutAnimation.configureNext(LayoutAnimation.Presets.easeInEaseOut)
      }
    },
    [],
  )

  const feedCacheKey = feedParams?.feedCacheKey
  const opts = useMemo(
    () => ({enabled, ignoreFilterFor}),
    [enabled, ignoreFilterFor],
  )
  const {
    data: feedData,
    isFetching,
    isFetched,
    isError,
    error,
    hasNextPage,
    isPageFillLimited,
    isFetchingNextPage,
    fetchNextPage,
  } = usePostFeedQuery(feed, feedParams, opts)
  const {createFeedApi} = usePostFeedFetcher(feed)
  const {
    refresh,
    error: refreshError,
    isRefreshing,
    isPending: isRefreshPending,
  } = usePostFeedRefresh(feed, feedParams)
  const samples = useSavedFeedSamples({
    enabled: enabled !== false && feed === 'following',
    pages: feedData?.pages,
  })
  const data =
    feedData && samples
      ? {...feedData, pages: mixSamples(feedData.pages, samples)}
      : feedData
  const lastFetchedAt = data?.pages[0].fetchedAt
  const isEmpty = useMemo(
    () => !isFetching && !data?.pages?.some(page => page.slices.length),
    [isFetching, data],
  )

  /**
   * Whether the list holds on to the row the reader is on when posts are put
   * above it, as Following v2 does on Home's Following feed, on native. The
   * rows that would sit above the posts are left out, as they'd take the
   * anchor from them.
   */
  const isAnchored = feed === 'following' && isFollowingV2Eligible(ax)
  /**
   * When the list is at rest, for prepends to wait for. Its scroll handlers
   * take the corrections anchoring makes to the offset out of what the Home
   * header sees, so they can't hide or show it.
   */
  const listRest = useListRest(
    useAnchorCorrectionScrollHandlers(isAnchored),
    isAnchored,
  )
  const prepend = usePostFeedPrepend(feed, feedParams, {
    enabled: isAnchored && enabled !== false,
    topFetchedAt: lastFetchedAt,
    listAtRest: listRest.atRest,
    isRefreshing: isRefreshPending,
  })
  const fillGap = usePostFeedGapFill(feed, feedParams)
  /*
   * Pressing "Show more posts" below the posts staged on top, the reader has
   * reached them.
   */
  const onFillGap = useNonReactiveCallback((cursor: string) => {
    if (cursor === feedData?.pages[0]?.cursor) {
      prepend.markRead()
    }
    return fillGap(cursor)
  })
  const settleAtTop = useSettleAtTop(feed, feedParams, {
    enabled: isAnchored && enabled !== false,
    // At the newest post, nothing is new to the reader any more.
    onRestAtTop: () => onHasNew?.(false),
  })
  /** The list's scroll offset, which its scroll handlers keep. */
  const listOffsetY = useSharedValue(0)

  /**
   * The top page a refresh from this view wrote, to take the reader up to once
   * it has rendered: anchored, the list would otherwise hold on to the row
   * they're on, below the new posts. Not animated, as that can be a long way.
   */
  const revealTopRef = useRef<number>(undefined)
  const revealTop = useNonReactiveCallback(() => {
    scrollElRef?.current?.scrollToOffset({
      animated: false,
      offset: -headerOffset,
    })
  })
  const refreshToTop = async () => {
    const page = await refresh()
    if (!page || !isAnchored) {
      return
    }
    if (lastFetchRef.current === page.fetchedAt) {
      revealTop()
    } else {
      revealTopRef.current = page.fetchedAt
    }
  }

  useEffect(() => {
    if (lastFetchedAt) {
      lastFetchRef.current = lastFetchedAt
      if (lastFetchedAt === revealTopRef.current) {
        revealTopRef.current = undefined
        revealTop()
      }
    }
  }, [lastFetchedAt, revealTop])

  const checkForNew = useNonReactiveCallback(async () => {
    if (
      !data?.pages[0] ||
      isFetching ||
      isRefreshing ||
      /*
       * An empty feed with a cursor is still being topped up by
       * `useAutoPagination`. Refreshing it here would throw those pages away,
       * and the empty result would trigger another check, looping forever.
       */
      (isEmpty && hasNextPage) ||
      // Anchored Following checks with useNewPostsCheck instead, below.
      isAnchored ||
      !onHasNew ||
      !enabled ||
      disablePoll
    ) {
      return
    }

    // Discover always has fresh content
    if (feedUriOrActorDid === DISCOVER_FEED_URI) {
      return onHasNew(true)
    }

    try {
      if (await pollLatest(data.pages[0], createFeedApi())) {
        if (isEmpty) {
          void refreshToTop()
        } else {
          onHasNew(true)
        }
      }
    } catch (e) {
      if (!isNetworkError(e)) {
        logger.warn('Poll latest failed', {feed, message: String(e)})
      }
    }
  })

  /*
   * Anchored Following's checks, made by the view on screen only. Each one
   * that finds newer posts stages them above the reader at rest (see
   * `usePostFeedPrepend`) and lights the Home dot. Only a return to the app
   * offers them with the pill. With no boundary to fetch above, as for an
   * empty feed, it peeks for the Home dot instead, as other feeds do.
   */
  useNewPostsCheck({
    topFetchedAt: lastFetchedAt,
    isEmpty,
    isActive: isAnchored && isActive,
    // A refetch from the top is about to show what a check would find.
    isBusy: isRefreshing || (isFetching && !isFetchingNextPage),
    /*
     * Not paused while the Home dot is lit, as `disablePoll` is, since each
     * check replaces what's staged with the newest posts.
     */
    interval: pollInterval,
    check: async trigger => {
      const staging = prepend.check(trigger)
      if (!staging) {
        return pollLatest(feedData?.pages[0], createFeedApi())
      }
      const page = await staging
      if (page && hasUnseenPosts(feedData?.pages[0], page.feed)) {
        onHasNew?.(true)
      }
      return undefined
    },
    onFound: () => {
      if (isEmpty) {
        void refreshToTop()
      } else {
        onHasNew?.(true)
      }
    },
  })

  const isScrolledDownRef = useRef(false)
  const handleScrolledDownChange = (isScrolledDown: boolean) => {
    isScrolledDownRef.current = isScrolledDown
    onScrolledDownChange?.(isScrolledDown)
  }

  const myDid = currentAccount?.did || ''
  const onPostCreated = useCallback(() => {
    // NOTE
    // only invalidate if at the top of the feed
    // changing content when scrolled can trigger some UI freakouts on iOS and android
    // -sfn
    if (
      !isScrolledDownRef.current &&
      (feed === 'following' ||
        feed === `author|${myDid}|posts_and_author_threads`)
    ) {
      /*
       * A disabled feed isn't shown, so it can refetch once it's enabled.
       * Truncating first means that refetch is one page, not every page it
       * had loaded.
       */
      if (enabled) {
        void refreshToTop()
      } else {
        void truncateAndInvalidate(queryClient, RQKEY(feed))
      }
    }
  }, [queryClient, feed, myDid, enabled, refreshToTop])
  useEffect(() => {
    return listenPostCreated(onPostCreated)
  }, [onPostCreated])

  useEffect(() => {
    if (enabled && !disablePoll) {
      const timeSinceFirstLoad = Date.now() - lastFetchRef.current
      if (isEmpty || timeSinceFirstLoad > CHECK_LATEST_AFTER) {
        // check for new on enable (aka on focus)
        void checkForNew()
      }
    }
  }, [enabled, isEmpty, disablePoll, checkForNew])

  useEffect(() => {
    let cleanup1: () => void | undefined, cleanup2: () => void | undefined
    const subscription = AppState.addEventListener('change', nextAppState => {
      // check for new on app foreground
      if (nextAppState === 'active') {
        void checkForNew()
      }
    })
    cleanup1 = () => subscription.remove()
    if (pollInterval) {
      // check for new on interval
      const i = setInterval(() => {
        void checkForNew()
      }, pollInterval)
      cleanup2 = () => clearInterval(i)
    }
    return () => {
      cleanup1?.()
      cleanup2?.()
    }
  }, [pollInterval, checkForNew])

  const followProgressGuide = useProgressGuide('follow-10')
  const followAndLikeProgressGuide = useProgressGuide('like-10-and-follow-7')

  const showProgressInterstitial =
    (followProgressGuide || followAndLikeProgressGuide) && !rightNavVisible

  const {trendingVideoDisabled} = useTrendingSettings()

  const ageAssuranceBannerState = useAgeAssuranceBannerState()
  const selectedFeed = useSelectedFeed()
  /**
   * Cached value of whether the current feed was selected at startup. We don't
   * want this to update when user swipes.
   */
  // oxlint-disable-next-line react/hook-use-state
  const [isCurrentFeedAtStartupSelected] = useState(selectedFeed === feed)

  const blockedOrMutedAuthors = usePostAuthorShadowFilter(
    // author feeds have their own handling
    feed.startsWith('author|') ? undefined : data?.pages,
  )

  /**
   * A refresh leaves the query's own error in place, so while one retries an
   * errored empty feed, the loading row stands in for the error row.
   */
  const isRetryingError = isRefreshing && isError && isEmpty

  const feedItems: FeedRow[] = useMemo(
    () =>
      planFollowingV2({
        common: {
          description,
          isFetched,
          isError,
          isEmpty,
          lastFetchedAt,
          data,
          feed,
          feedType,
          feedUriOrActorDid,
          feedTab,
          hasSession,
          showProgressInterstitial,
          trendingVideoDisabled,
          videoGridColumns: gtMobile ? 3 : 2,
          isVideoFeed,
          areVideoFeedsEnabled,
          hasPressedShowLessUris,
          ageAssuranceBannerState,
          isCurrentFeedAtStartupSelected,
          blockedOrMutedAuthors,
          trendingIndices,
        },
        isAnchored,
        isRetryingError,
        refreshError,
      }),
    [
      isAnchored,
      refreshError,
      isRetryingError,
      description,
      isFetched,
      isError,
      isEmpty,
      lastFetchedAt,
      data,
      feed,
      feedType,
      feedUriOrActorDid,
      feedTab,
      hasSession,
      showProgressInterstitial,
      trendingVideoDisabled,
      gtMobile,
      isVideoFeed,
      areVideoFeedsEnabled,
      hasPressedShowLessUris,
      ageAssuranceBannerState,
      isCurrentFeedAtStartupSelected,
      blockedOrMutedAuthors,
      trendingIndices,
    ],
  )

  const pill = usePrependPill({
    enabled: isAnchored,
    isActive,
    staged: prepend.staged,
    rows: feedItems,
    // Without samples, which the pill never offers.
    pages: feedData?.pages,
    offsetY: listOffsetY,
    scrollToTop: () => {
      scrollElRef?.current?.scrollToOffset({
        animated: true,
        offset: -headerOffset,
      })
    },
    onRead: prepend.markRead,
  })
  /** Tells the prepend the reader saw a row, if it's from the top page. */
  const onTopRowSeen = useNonReactiveCallback((row: FeedRow) => {
    const top = data?.pages[0]
    if (
      prepend.staged &&
      top &&
      ((row.type === 'sliceItem' && top.slices.includes(row.slice)) ||
        (row.type === 'gap' && row.cursor === top.cursor))
    ) {
      prepend.onPageSeen(top.fetchedAt)
    }
  })
  /**
   * The list's scroll handlers. Settling, staging and the pill judge the
   * offset as the list reports it, as they have to know where the list really
   * is. The Home
   * header sees it with the corrections anchoring makes taken out, so they
   * can't hide or show it.
   */
  const scrollHandlers = useSettleScrollHandlers(
    listRest.scrollHandlers,
    isAnchored
      ? {
          ...settleAtTop,
          onBeginDrag: () => {
            settleAtTop.onBeginDrag()
            prepend.onBeginDrag()
          },
          // At the top, the reader has passed everything staged above them.
          onReachTop: prepend.markRead,
        }
      : undefined,
    listOffsetY,
  )

  // events
  // =
  //

  const onRefresh = async () => {
    setIsPTRing(true)
    if (enabled) {
      ax.metric('feed:refresh', {
        feedType: feedType,
        feedUrl: feed,
        reason: 'pull-to-refresh',
      })
      await refreshToTop()
      onHasNew?.(false)
    }
    setIsPTRing(false)
  }

  useImperativeHandle(ref, () => ({refresh: refreshToTop}))

  const onEndReached = useCallback(async () => {
    if (isFetching || !hasNextPage || isError) return

    ax.metric('feed:endReached', {
      feedType: feedType,
      feedUrl: feed,
      itemCount: feedItems.length,
    })
    try {
      await fetchNextPage()
    } catch (err) {
      logger.error('Failed to load more posts', {message: err})
    }
  }, [
    ax,
    isFetching,
    hasNextPage,
    isError,
    fetchNextPage,
    feed,
    feedType,
    feedItems.length,
  ])

  const onPressTryAgain = useCallback(() => {
    void refreshToTop()
    onHasNew?.(false)
  }, [refreshToTop, onHasNew])

  const onPressRetryLoadMore = useCallback(() => {
    void fetchNextPage()
  }, [fetchNextPage])

  // rendering
  // =

  const renderItem = useCallback(
    ({item: row, index: rowIndex}: ListRenderItemInfo<FeedRow>) => {
      return renderFollowingV2(
        {
          renderEmptyState,
          isPageFillLimited,
          feed,
          error: refreshError ?? error ?? undefined,
          onPressTryAgain,
          savedFeedConfig,
          translate: l,
          onPressRetryLoadMore,
          feedType,
          feedUriOrActorDid,
          feedTab: feedTab as AuthorFilter,
          feedCacheKey,
          onPressShowLess,
          theme: t,
        },
        onFillGap,
        row,
        rowIndex,
      )
    },
    [
      renderEmptyState,
      isPageFillLimited,
      feed,
      error,
      refreshError,
      onPressTryAgain,
      savedFeedConfig,
      l,
      onPressRetryLoadMore,
      feedType,
      feedUriOrActorDid,
      feedTab,
      feedCacheKey,
      onPressShowLess,
      onFillGap,
      t,
    ],
  )

  /*
   * The rows above the first post, which the anchor must skip: anchored on a
   * header row, the list holds that row in place and lets the posts below it
   * move.
   */
  let leadingRowCount = feedItems.findIndex(row => POST_ROW_TYPES.has(row.type))
  if (leadingRowCount === -1) {
    leadingRowCount = feedItems.length
  }

  const shouldRenderPageFillLimit =
    isPageFillLimited && !isEmpty && !isFetching && !isError
  const shouldRenderEndOfFeed =
    !hasNextPage &&
    !isPageFillLimited &&
    !isEmpty &&
    !isFetching &&
    !isError &&
    !!renderEndOfFeed
  const bottomBarOffset = useBottomBarOffset()
  const FeedFooter = useCallback(() => {
    return renderFooter({
      isFetchingNextPage,
      shouldRenderPageFillLimit,
      shouldRenderEndOfFeed,
      renderEndOfFeed,
      headerOffset,
      bottomBarOffset,
    })
  }, [
    isFetchingNextPage,
    shouldRenderPageFillLimit,
    shouldRenderEndOfFeed,
    renderEndOfFeed,
    headerOffset,
    bottomBarOffset,
  ])

  const liveNowConfig = useLiveNowConfig()

  const seenActorWithStatusRef = useRef<Set<string>>(new Set())
  const seenPostUrisRef = useRef<Set<string>>(new Set())
  // Tracks every post we've seen so we can fire per-post events exactly once,
  // regardless of the post's position within its slice.
  const seenPerPostUrisRef = useRef<Set<string>>(new Set())

  // Helper to calculate position in feed (count only root posts, not interstitials or thread replies)
  const getPostPosition = useNonReactiveCallback(
    (_type: FeedRow['type'], key: string) => feedPostPosition(feedItems, key),
  )

  const onItemSeen = useCallback(
    (item: FeedRow) => {
      feedFeedback.onItemSeen(item)
      onTopRowSeen(item)
      track(
        {
          feedFeedback,
          feed,
          liveNowConfig,
          getPostPosition,
          ax,
          seenActorWithStatusRef,
          seenPostUrisRef,
          seenPerPostUrisRef,
        },
        item,
      )
    },
    [feedFeedback, onTopRowSeen, feed, liveNowConfig, getPostPosition, ax],
  )

  return (
    <View testID={testID} style={style}>
      <ScrollProvider {...scrollHandlers}>
        <List
          testID={testID ? `${testID}-flatlist` : undefined}
          ref={scrollElRef}
          data={feedItems}
          keyExtractor={(item: FeedRow) => item.key}
          renderItem={renderItem}
          ListFooterComponent={FeedFooter}
          ListHeaderComponent={ListHeaderComponent}
          refreshing={isPTRing}
          onRefresh={() => void onRefresh()}
          headerOffset={headerOffset}
          progressViewOffset={progressViewOffset}
          contentContainerStyle={{
            minHeight: Dimensions.get('window').height * 1.5,
          }}
          onScrolledDownChange={handleScrolledDownChange}
          onEndReached={() => void onEndReached()}
          onEndReachedThreshold={2} // screen heights from the end, not posts
          removeClippedSubviews={true}
          extraData={extraData}
          desktopFixedHeight={
            desktopFixedHeightOffset ? desktopFixedHeightOffset : true
          }
          initialNumToRender={initialNumToRenderOverride ?? initialNumToRender}
          windowSize={9}
          maxToRenderPerBatch={IS_IOS ? 5 : 1}
          updateCellsBatchingPeriod={40}
          onItemSeen={onItemSeen}
          maintainVisibleContentPosition={
            isAnchored ? {minIndexForVisible: leadingRowCount} : undefined
          }
          onLayout={isAnchored ? listRest.onLayout : undefined}
        />
      </ScrollProvider>
      {isAnchored && (
        <PrependPill
          visible={pill.visible}
          count={pill.count}
          authors={pill.authors}
          onPress={pill.onPress}
        />
      )}
    </View>
  )
}
PostFeed = memo(PostFeed)
export {PostFeed}

export function isThreadParentAt<T>(arr: Array<T>, i: number) {
  return threadParentAt(arr, i)
}

export function isThreadChildAt<T>(arr: Array<T>, i: number) {
  return threadChildAt(arr, i)
}
