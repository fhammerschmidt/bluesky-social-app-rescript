import {memo, useCallback, useEffect, useMemo, useRef, useState} from 'react'
import {type ListRenderItem, View} from 'react-native'
import {
  GestureDetector,
  type NativeGesture,
  useNativeGesture,
} from 'react-native-gesture-handler'
import {
  useSafeAreaFrame,
  useSafeAreaInsets,
} from 'react-native-safe-area-context'
import {createVideoPlayer, type VideoPlayer} from 'expo-video'
import {type ModerationDecision} from '@bsky/sdk/moderation'
import {Trans} from '@lingui/react/macro'
import {
  type ListViewToken as ViewToken,
  type ViewabilityConfig,
} from '@react-native/virtualized-lists'
import {
  type RouteProp,
  useFocusEffect,
  useIsFocused,
  useRoute,
} from '@react-navigation/native'
import {type NativeStackScreenProps} from '@react-navigation/native-stack'

import {useNonReactiveCallback} from '#/lib/hooks/useNonReactiveCallback'
import {getVideoMediaKey} from '#/lib/media/video/videoFeedFeedback'
import {type CommonNavigatorParams} from '#/lib/routes/types'
import {cleanError} from '#/lib/strings/errors'
import {POST_TOMBSTONE, usePostShadow} from '#/state/cache/postShadow'
import {useFeedInfo} from '#/state/queries/feedQueries'
import {
  type FeedPostSliceItem,
  usePostFeedQuery,
} from '#/state/queries/LegacyPostFeedQuery'
import {useSession} from '#/state/session'
import {useSetLightStatusBar} from '#/state/shell/lightStatusBar'
import {List} from '#/view/com/util/List'
import {Header} from '#/screens/VideoFeed/components/VideoFeedHeader'
import {atoms as a, ios, platform, ThemeProvider, useTheme} from '#/alf'
import {setSystemUITheme} from '#/alf/util/systemUI'
import {KeepAwake} from '#/components/KeepAwake'
import * as Layout from '#/components/Layout'
import {ListFooter} from '#/components/Lists'
import * as ReportDialogMetadataContext from '#/components/moderation/ReportDialog/ReportDialogMetadataContext'
import {Text} from '#/components/Typography'
import {useAnalytics} from '#/analytics'
import {
  FeedFeedbackProvider,
  FeedItemProvider,
  useFeedFeedback,
  useFeedFeedbackContext,
} from '#/features/feedFeedback/FeedFeedback'
import {usePostFeedQuery as useFollowingV2PostFeedQuery} from '#/features/followingV2/home/queries/postFeed'
import {app} from '#/lexicons'
import * as bsky from '#/types/bsky'
import {
  EndMessage,
  Overlay,
  VideoItemPlaceholder,
} from './components/VideoFeedOverlay'
import {VideoItemInner} from './components/VideoFeedPlayback'

function createThreeVideoPlayers(
  sources?: [string, string, string],
): [VideoPlayer, VideoPlayer, VideoPlayer] {
  // android is typically slower and can't keep up with a 0.1 interval
  const eventInterval = platform({
    ios: 0.2,
    android: 0.5,
    default: 0.2,
  })
  const p1 = createVideoPlayer(sources?.[0] ?? '')
  p1.loop = true
  p1.timeUpdateEventInterval = eventInterval
  const p2 = createVideoPlayer(sources?.[1] ?? '')
  p2.loop = true
  p2.timeUpdateEventInterval = eventInterval
  const p3 = createVideoPlayer(sources?.[2] ?? '')
  p3.loop = true
  p3.timeUpdateEventInterval = eventInterval
  return [p1, p2, p3]
}

export function VideoFeed({}: NativeStackScreenProps<
  CommonNavigatorParams,
  'VideoFeed'
>) {
  const {top} = useSafeAreaInsets()
  const {params} = useRoute<RouteProp<CommonNavigatorParams, 'VideoFeed'>>()

  const t = useTheme()
  useFocusEffect(
    useCallback(() => {
      setSystemUITheme('lightbox', t)
      return () => {
        setSystemUITheme('theme', t)
      }
    }, [t]),
  )

  const isFocused = useIsFocused()
  useSetLightStatusBar(isFocused)

  return (
    <ThemeProvider theme="dark">
      <Layout.Screen
        minimalShell
        fullBleed
        noInsetTop
        style={{backgroundColor: 'black'}}>
        <KeepAwake />
        <View
          style={[
            a.absolute,
            a.z_50,
            {top: 0, left: 0, right: 0, paddingTop: top},
          ]}>
          <Header sourceContext={params} />
        </View>
        <Feed />
      </Layout.Screen>
    </ThemeProvider>
  )
}

const viewabilityConfig = {
  itemVisiblePercentThreshold: 100,
  minimumViewTime: 0,
} satisfies ViewabilityConfig

type CurrentSource = {
  source: string
} | null

type VideoItem = {
  moderation: ModerationDecision
  post: app.bsky.feed.defs.PostView
  video: app.bsky.embed.video.View
  feedContext: string | undefined
  reqId: string | undefined
}

function Feed() {
  const {params} = useRoute<RouteProp<CommonNavigatorParams, 'VideoFeed'>>()
  const isFocused = useIsFocused()
  const {hasSession} = useSession()
  const {height} = useSafeAreaFrame()

  const feedDesc = useMemo(() => {
    switch (params.type) {
      case 'feedgen':
        return `feedgen|${params.uri}` as const
      case 'author':
        return `author|${params.did}|${params.filter}` as const
      default:
        throw new Error(`Invalid video feed params ${JSON.stringify(params)}`)
    }
  }, [params])
  const feedUri = params.type === 'feedgen' ? params.uri : undefined
  const {data: feedInfo} = useFeedInfo(feedUri)
  const feedFeedback = useFeedFeedback(
    feedInfo ?? undefined,
    hasSession,
    'feed',
  )
  const feedParams =
    params.type === 'feedgen' && params.sourceInterstitial !== 'none'
      ? {feedCacheKey: params.sourceInterstitial}
      : undefined
  /*
   * Opened from the Following v2 fork of Home, the grid's pages are under the
   * fork's query key, so read them from there to keep the starting post and
   * the pages already loaded.
   */
  const isFollowingV2 = params.type === 'feedgen' && params.followingV2 === true
  const legacyQuery = usePostFeedQuery(feedDesc, feedParams, {
    enabled: !isFollowingV2,
  })
  const followingV2Query = useFollowingV2PostFeedQuery(feedDesc, feedParams, {
    enabled: isFollowingV2,
  })
  const {data, error, hasNextPage, isFetchingNextPage, fetchNextPage} =
    isFollowingV2 ? followingV2Query : legacyQuery

  const videos = useMemo(() => {
    let vids =
      data?.pages.flatMap(page => {
        const items: {
          _reactKey: string
          moderation: ModerationDecision
          post: app.bsky.feed.defs.PostView
          video: app.bsky.embed.video.View
          feedContext: string | undefined
          reqId: string | undefined
        }[] = []
        for (const slice of page.slices) {
          const feedPost = slice.items.find(
            item => item.uri === slice.feedPostUri,
          )
          if (
            feedPost &&
            bsky.isType(app.bsky.embed.video.view, feedPost.post.embed)
          ) {
            items.push({
              _reactKey: feedPost._reactKey,
              moderation: feedPost.moderation,
              post: feedPost.post,
              video: feedPost.post.embed,
              feedContext: slice.feedContext,
              reqId: slice.reqId,
            })
          }
        }
        return items
      }) ?? []
    const startingVideoIndex = vids?.findIndex(video => {
      return video.post.uri === params.initialPostUri
    })
    if (vids && startingVideoIndex && startingVideoIndex > -1) {
      vids = vids.slice(startingVideoIndex)
    }
    return vids
  }, [data, params.initialPostUri])

  const [currentSources, setCurrentSources] = useState<
    [CurrentSource, CurrentSource, CurrentSource]
  >([null, null, null])

  const [players, setPlayers] = useState<
    [VideoPlayer, VideoPlayer, VideoPlayer] | null
  >(null)

  const [currentIndex, setCurrentIndex] = useState(0)

  const scrollGesture = useNativeGesture()

  const renderItem: ListRenderItem<VideoItem> = useCallback(
    ({item, index}) => {
      const {post, video} = item
      const player = players?.[index % 3]
      const currentSource = currentSources[index % 3]

      return (
        <VideoItem
          player={player}
          post={post}
          embed={video}
          active={
            isFocused &&
            index === currentIndex &&
            currentSource?.source === video.playlist
          }
          adjacent={index === currentIndex - 1 || index === currentIndex + 1}
          moderation={item.moderation}
          scrollGesture={scrollGesture}
          feedContext={item.feedContext}
          reqId={item.reqId}
        />
      )
    },
    [players, currentIndex, isFocused, currentSources, scrollGesture],
  )

  const updateVideoState = useCallback(
    (index: number) => {
      if (!videos.length) return

      const prevSlice = videos.at(index - 1)
      const prevPost = prevSlice?.post
      const prevEmbed = prevPost?.embed
      const prevVideo =
        prevEmbed && bsky.isType(app.bsky.embed.video.view, prevEmbed)
          ? prevEmbed.playlist
          : null
      const currSlice = videos.at(index)
      const currPost = currSlice?.post
      const currEmbed = currPost?.embed
      const currVideo =
        currEmbed && bsky.isType(app.bsky.embed.video.view, currEmbed)
          ? currEmbed.playlist
          : null
      const currVideoModeration = currSlice?.moderation
      const nextSlice = videos.at(index + 1)
      const nextPost = nextSlice?.post
      const nextEmbed = nextPost?.embed
      const nextVideo =
        nextEmbed && bsky.isType(app.bsky.embed.video.view, nextEmbed)
          ? nextEmbed.playlist
          : null

      const prevPlayerCurrentSource = currentSources[(index + 2) % 3]
      const currPlayerCurrentSource = currentSources[index % 3]
      const nextPlayerCurrentSource = currentSources[(index + 1) % 3]

      if (!players) {
        const args = ['', '', ''] satisfies [string, string, string]
        if (prevVideo) args[(index + 2) % 3] = prevVideo
        if (currVideo) args[index % 3] = currVideo
        if (nextVideo) args[(index + 1) % 3] = nextVideo
        const [player1, player2, player3] = createThreeVideoPlayers(args)

        setPlayers([player1, player2, player3])

        if (currVideo) {
          const currPlayer = [player1, player2, player3][index % 3]
          currPlayer.play()
        }
      } else {
        const [player1, player2, player3] = players

        const prevPlayer = [player1, player2, player3][(index + 2) % 3]
        const currPlayer = [player1, player2, player3][index % 3]
        const nextPlayer = [player1, player2, player3][(index + 1) % 3]

        if (prevVideo && prevVideo !== prevPlayerCurrentSource?.source) {
          prevPlayer.replace(prevVideo)
        }
        prevPlayer.pause()

        if (currVideo) {
          if (currVideo !== currPlayerCurrentSource?.source) {
            currPlayer.replace(currVideo)
          }
          if (
            currVideoModeration &&
            (currVideoModeration.ui('contentView').blur ||
              currVideoModeration.ui('contentMedia').blur)
          ) {
            currPlayer.pause()
          } else {
            currPlayer.play()
          }
        }

        if (nextVideo && nextVideo !== nextPlayerCurrentSource?.source) {
          nextPlayer.replace(nextVideo)
        }
        nextPlayer.pause()
      }

      const updatedSources: [CurrentSource, CurrentSource, CurrentSource] = [
        ...currentSources,
      ]
      if (prevVideo && prevVideo !== prevPlayerCurrentSource?.source) {
        updatedSources[(index + 2) % 3] = {
          source: prevVideo,
        }
      }
      if (currVideo && currVideo !== currPlayerCurrentSource?.source) {
        updatedSources[index % 3] = {
          source: currVideo,
        }
      }
      if (nextVideo && nextVideo !== nextPlayerCurrentSource?.source) {
        updatedSources[(index + 1) % 3] = {
          source: nextVideo,
        }
      }

      const sourcesChanged = [0, 1, 2].some(
        i => updatedSources[i]?.source !== currentSources[i]?.source,
      )
      if (sourcesChanged) {
        setCurrentSources(updatedSources)
      }
    },
    [videos, currentSources, players],
  )

  const updateVideoStateInitially = useNonReactiveCallback(() => {
    updateVideoState(currentIndex)
  })

  useFocusEffect(
    useCallback(() => {
      if (!players) {
        // create players, set sources, start playing
        updateVideoStateInitially()
      }
      return () => {
        if (players) {
          // manually release players when offscreen
          players.forEach(p => p.release())
          setPlayers(null)
        }
      }
    }, [players, updateVideoStateInitially]),
  )

  const onViewableItemsChanged = useCallback(
    ({viewableItems}: {viewableItems: ViewToken[]; changed: ViewToken[]}) => {
      if (viewableItems[0]?.index != null) {
        const newIndex = viewableItems[0].index
        setCurrentIndex(newIndex)
        updateVideoState(newIndex)
      }
    },
    [updateVideoState],
  )

  const renderEndMessage = useCallback(() => <EndMessage />, [])

  return (
    <FeedFeedbackProvider value={feedFeedback}>
      <GestureDetector gesture={scrollGesture}>
        <List
          disableTabletLayout
          data={videos}
          renderItem={renderItem}
          keyExtractor={keyExtractor}
          initialNumToRender={3}
          maxToRenderPerBatch={3}
          windowSize={6}
          pagingEnabled={true}
          ListFooterComponent={
            <ListFooter
              hasNextPage={hasNextPage}
              isFetchingNextPage={isFetchingNextPage}
              error={cleanError(error)}
              onRetry={fetchNextPage}
              height={height}
              showEndMessage
              renderEndMessage={renderEndMessage}
              style={[a.justify_center, a.border_0]}
            />
          }
          onEndReached={() => {
            if (hasNextPage && !isFetchingNextPage) {
              void fetchNextPage()
            }
          }}
          showsVerticalScrollIndicator={false}
          onViewableItemsChanged={onViewableItemsChanged}
          viewabilityConfig={viewabilityConfig}
        />
      </GestureDetector>
    </FeedFeedbackProvider>
  )
}

function keyExtractor(item: FeedPostSliceItem) {
  return item._reactKey
}

let VideoItem = ({
  player,
  post,
  embed,
  active,
  adjacent,
  scrollGesture,
  moderation,
  feedContext,
  reqId,
}: {
  player?: VideoPlayer
  post: app.bsky.feed.defs.PostView
  embed: app.bsky.embed.video.View
  active: boolean
  adjacent: boolean
  scrollGesture: NativeGesture
  moderation?: ModerationDecision
  feedContext: string | undefined
  reqId: string | undefined
}): React.ReactNode => {
  const ax = useAnalytics()
  const postShadow = usePostShadow(post)
  const {width, height} = useSafeAreaFrame()
  const {sendInteraction, feedDescriptor} = useFeedFeedbackContext()
  const hasTrackedView = useRef(false)
  const hasTrackedVideoImpression = useRef(false)

  useEffect(() => {
    if (active) {
      if (!hasTrackedVideoImpression.current) {
        hasTrackedVideoImpression.current = true
        ax.metric('video:impression', {
          postUri: post.uri,
          postAuthorDid: post.author.did,
          context: 'immersiveFeed',
          presentation: embed.presentation === 'gif' ? 'gif' : 'video',
        })
      }
      sendInteraction({
        item: post.uri,
        event: 'app.bsky.feed.defs#interactionSeen',
        feedContext,
        reqId,
      })

      // Track post:view event
      if (!hasTrackedView.current) {
        hasTrackedView.current = true
        ax.metric('post:view', {
          uri: post.uri,
          authorDid: post.author.did,
          isReply: !!post.record.reply,
          logContext: 'ImmersiveVideo',
          feedDescriptor,
        })
      }
    }
  }, [
    ax,
    active,
    post.uri,
    post.author.did,
    embed.presentation,
    feedContext,
    reqId,
    sendInteraction,
    feedDescriptor,
  ])

  // TODO: high-performance android phones should also
  // be capable of rendering 3 video players, but currently
  // we can't distinguish between them
  const shouldRenderVideo = active || ios(adjacent)

  const content = (
    <View style={[a.relative, {height, width}]}>
      {postShadow === POST_TOMBSTONE ? (
        <View
          style={[
            a.absolute,
            a.inset_0,
            a.z_20,
            a.align_center,
            a.justify_center,
            {backgroundColor: 'rgba(0, 0, 0, 0.8)'},
          ]}>
          <Text
            style={[
              a.text_2xl,
              a.font_bold,
              a.text_center,
              a.leading_tight,
              a.mx_xl,
            ]}>
            <Trans>Post has been deleted</Trans>
          </Text>
        </View>
      ) : (
        <>
          <VideoItemPlaceholder embed={embed} />
          {shouldRenderVideo && player && (
            <VideoItemInner
              key={getVideoMediaKey({
                postUri: post.uri,
                playlist: embed.playlist,
              })}
              player={player}
              embed={embed}
              post={post}
              active={active}
            />
          )}
          {moderation && (
            <Overlay
              player={player}
              post={postShadow}
              embed={embed}
              active={active}
              scrollGesture={scrollGesture}
              moderation={moderation}
            />
          )}
        </>
      )}
    </View>
  )

  return (
    <ReportDialogMetadataContext.Provider key={post.uri}>
      <FeedItemProvider
        value={{
          uri: post.uri,
          authorDid: post.author.did,
          feedContext,
          reqId,
          via: undefined,
        }}>
        {content}
      </FeedItemProvider>
    </ReportDialogMetadataContext.Provider>
  )
}
VideoItem = memo(VideoItem)
