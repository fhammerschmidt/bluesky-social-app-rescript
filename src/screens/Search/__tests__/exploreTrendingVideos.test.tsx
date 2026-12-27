import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {AtUri} from '@atproto/syntax'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  QueryClient,
  QueryClientProvider,
  QueryObserver,
} from '@tanstack/react-query'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {VIDEO_FEED_URI} from '#/lib/constants'
import {makeCustomFeedLink} from '#/lib/routes/links'
import {messages as en} from '#/locale/locales/en/messages'
import {ExploreTrendingVideos} from '../modules/ExploreTrendingVideos'

type Item = {
  post: {uri: string; embed?: Record<string, unknown>}
  moderation: object
}
let mockData: {pages: {slices: {items: (Item | undefined)[]}[]}[]} | undefined
let mockLoading = false
let mockError: Error | null = null
const mockQuery = jest.fn(
  (_desc: string, _params: Record<string, unknown>) => ({
    data: mockData,
    isLoading: mockLoading,
    error: mockError,
  }),
)
const mockKey = jest.fn((desc: string, params: Record<string, unknown>) => [
  'post-feed',
  desc,
  params,
])
const mockFocus: Array<() => () => void> = []
const mockMetric = jest.fn()
const mockCards = jest.fn((_props: Record<string, unknown>) => {})
const mockLinks = jest.fn((_props: Record<string, unknown>) => {})
const mockPlaceholders = jest.fn()
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  tokens: {space: {sm: 8}},
  useGutters: () => ({paddingLeft: 12, paddingRight: 14}),
  useTheme: () => ({
    atoms: {bg_contrast_25: {backgroundColor: 'gray'}},
    palette: {primary_500: 'blue'},
  }),
}))
jest.mock('@react-navigation/native', () => ({
  useFocusEffect: (callback: () => () => void) => mockFocus.push(callback),
}))
jest.mock('#/state/queries/LegacyPostFeedQuery', () => ({
  usePostFeedQuery: (desc: string, params: Record<string, unknown>) =>
    mockQuery(desc, params),
  RQKEY: (desc: string, params: Record<string, unknown>) =>
    mockKey(desc, params),
}))
jest.mock('#/view/shell/BlockDrawerGesture', () => ({
  BlockDrawerGesture: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
}))
jest.mock('#/components/VideoPostCard', () => ({
  CompactVideoPostCard: (
    props: Record<string, unknown> & {
      post: Item['post']
      onInteract: () => void
    },
  ) => {
    mockCards(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={props.post.uri}
        accessibilityHint=""
        onPress={props.onInteract}
      />
    )
  },
  CompactVideoPostCardPlaceholder: () => {
    mockPlaceholders()
    return <MockView testID="placeholder" />
  },
}))
jest.mock('#/components/Link', () => ({
  Link: (
    props: Record<string, unknown> & {
      label: string
      children: (state: {pressed: boolean}) => React.ReactNode
    },
  ) => {
    mockLinks(props)
    return (
      <MockPressable
        accessibilityRole="link"
        accessibilityLabel={props.label}
        accessibilityHint="">
        {props.children({pressed: false})}
      </MockPressable>
    )
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Button', () => ({ButtonIcon: () => null}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
const i18n = setupI18n({locale: 'en', messages: {en}})
let client: QueryClient
function Wrapper({children}: PropsWithChildren) {
  return (
    <QueryClientProvider client={client}>
      <I18nProvider i18n={i18n}>{children}</I18nProvider>
    </QueryClientProvider>
  )
}
const item = (index: number, video = true): Item => ({
  post: {
    uri: 'at://did:plc:a/app.bsky.feed.post/' + String(index),
    embed: {
      $type: video ? 'app.bsky.embed.video#view' : 'app.bsky.embed.images#view',
      cid: 'cid',
      playlist: 'https://example.test/playlist.m3u8',
    },
  },
  moderation: {index},
})
beforeEach(() => {
  jest.clearAllMocks()
  mockFocus.length = 0
  mockData = undefined
  mockLoading = false
  mockError = null
  client = new QueryClient({defaultOptions: {queries: {retry: false}}})
})
afterEach(() => client.clear())
test('loading and missing data, then error hides the module', async () => {
  mockLoading = true
  const screen = await renderAsync(<ExploreTrendingVideos />, {
    wrapper: Wrapper,
  })
  expect(screen.getAllByTestId('placeholder')).toHaveLength(10)
  expect(mockQuery).toHaveBeenLastCalledWith('feedgen|' + VIDEO_FEED_URI, {
    feedCacheKey: 'explore',
  })
  mockLoading = false
  await screen.rerenderAsync(<ExploreTrendingVideos />)
  expect(
    screen.getByText('Whoops! Trending videos failed to load.'),
  ).toBeTruthy()
  mockError = new Error('offline')
  await screen.rerenderAsync(<ExploreTrendingVideos />)
  expect(
    screen.queryByText('Whoops! Trending videos failed to load.'),
  ).toBeNull()
})
test('actual lexicon predicate selects only first direct video per slice, caps at eight and keeps raw identity', async () => {
  const videos = Array.from({length: 10}, (_, i) => item(i))
  mockData = {
    pages: [
      {
        slices: [
          {items: []},
          {items: [undefined]},
          {items: [item(99, false), item(100)]},
          ...videos.slice(0, 5).map(value => ({items: [value]})),
        ],
      },
      {slices: videos.slice(5).map(value => ({items: [value]}))},
    ],
  }
  const screen = await renderAsync(<ExploreTrendingVideos />, {
    wrapper: Wrapper,
  })
  const called = mockCards.mock.calls.map(args => args[0])
  expect(called.map(props => props.post)).toEqual(
    videos.slice(0, 8).map(value => value.post),
  )
  for (let i = 0; i < 8; i++) {
    expect(called[i].post).toBe(videos[i].post)
    expect(called[i].moderation).toBe(videos[i].moderation)
  }
  expect(called[0].sourceContext).toStrictEqual({
    type: 'feedgen',
    uri: VIDEO_FEED_URI,
    sourceInterstitial: 'explore',
  })
  await fireEventAsync.press(
    screen.getByRole('button', {name: videos[0].post.uri}),
  )
  expect(mockMetric).toHaveBeenLastCalledWith('videoCard:click', {
    context: 'interstitial:explore',
  })
  const uri = new AtUri(VIDEO_FEED_URI)
  expect(mockLinks.mock.calls.at(-1)?.[0]).toMatchObject({
    label: 'View more',
    to: makeCustomFeedLink(uri.host, uri.rkey, undefined, 'explore'),
  })
})
test('focus cleanup uses real QueryClient observer count and stable feed-key params', async () => {
  const params = {feedCacheKey: 'explore'}
  const queryKey = ['post-feed', 'feedgen|' + VIDEO_FEED_URI, params]
  const queryFn = jest.fn(() => Promise.resolve({pages: []}))
  const observer1 = new QueryObserver(client, {
    queryKey,
    queryFn,
    enabled: false,
  })
  const observer2 = new QueryObserver(client, {
    queryKey,
    queryFn,
    enabled: false,
  })
  const release1 = observer1.subscribe(() => {})
  const release2 = observer2.subscribe(() => {})
  await renderAsync(<ExploreTrendingVideos />, {wrapper: Wrapper})
  const cleanup = mockFocus.at(-1)?.()
  expect(cleanup).toBeDefined()
  cleanup?.()
  expect(queryFn).not.toHaveBeenCalled()
  expect(mockKey.mock.calls.at(-1)?.[1]).toBe(mockQuery.mock.calls.at(-1)?.[1])
  release2()
  await act(async () => {
    cleanup?.()
    await Promise.resolve()
  })
  expect(queryFn).toHaveBeenCalledTimes(1)
  release1()
})
