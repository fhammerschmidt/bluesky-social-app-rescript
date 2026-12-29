import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {RichText} from '@bsky/sdk/richtext'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  fireEventAsync,
  renderAsync,
  renderHookAsync,
} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import {
  ExploreTrendingTopics,
  TrendRow,
  useCategoryDisplayName,
} from '../modules/ExploreTrendingTopics'

type Trend = app.bsky.unspecced.defs.TrendView
let mockEnabled = true
let mockDisabled = false
let mockCount = 2
let mockData: {trends?: Trend[]; recId?: string} | undefined
let mockLoading = false
let mockRefetching = false
let mockError: Error | null = null
let mockModeration = true
const mockQuery = jest.fn((_params: Record<string, unknown>) => ({
  data: mockData,
  error: mockError,
  isLoading: mockLoading,
  isRefetching: mockRefetching,
}))
const mockEvents: unknown[][] = []
const mockMetric = jest.fn((name: string, payload: Record<string, unknown>) => {
  mockEvents.push([name, payload])
})
const mockSetDisabled = jest.fn((disabled: boolean) => {
  mockEvents.push(['disabled', disabled])
})
const mockOpen = jest.fn()
const mockControl = {open: mockOpen}
const mockFeature = jest.fn((_key: string, _default: number) => mockCount)
const mockSeen = jest.fn<
  void,
  [string, string | undefined, number, string | undefined]
>()
const mockModerate = jest.fn(
  (actor: {did: string; filter?: boolean; blur?: boolean}) => ({
    ui: mockUi(actor),
  }),
)
const mockUi = (actor: {did: string; filter?: boolean; blur?: boolean}) =>
  jest.fn((_key: string) => ({filter: actor.filter, blur: actor.blur}))
const mockAvatar = jest.fn((_props: Record<string, unknown>) => {})
const mockDescription = jest.fn((_props: Record<string, unknown>) => {})
const mockLink = jest.fn((_props: Record<string, unknown>) => {})
const mockPlaceholder = jest.fn((_props: Record<string, unknown>) => {})
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => ({
    atoms: {
      bg: {backgroundColor: 'black'},
      border_contrast_low: {borderColor: 'grey'},
      text_contrast_low: {color: 'gray'},
      text_contrast_medium: {color: 'silver'},
      text: {color: 'white'},
    },
  }),
  useAlf: () => ({fonts: {scaleMultiplier: 1.2}}),
  useGutters: () => ({paddingHorizontal: 12}),
  native: (value: unknown) => value,
}))
jest.mock('#/alf/util/dimensions', () => ({useNativeFontScale: () => 1.5}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: mockMetric,
    features: {
      TrendingExploreTopicsCountValue: 'topic-count',
      getValue: mockFeature,
    },
  }),
}))
jest.mock('#/state/serviceConfigProvider', () => ({
  useTrendingConfig: () => ({enabled: mockEnabled}),
}))
jest.mock('#/state/preferences/TrendingPreferences', () => ({
  useTrendingSettings: () => ({trendingDisabled: mockDisabled}),
  useTrendingSettingsApi: () => ({setTrendingDisabled: mockSetDisabled}),
}))
jest.mock('#/state/queries/trending/useGetTrendsQuery', () => ({
  DEFAULT_LIMIT: 10,
  DEFAULT_FETCH_LIMIT: 20,
  useGetTrendsQuery: (params: Record<string, unknown>) => mockQuery(params),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => (mockModeration ? {} : undefined),
}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateProfile: (actor: {did: string; filter?: boolean; blur?: boolean}) =>
    mockModerate(actor),
}))
jest.mock('#/components/Prompt', () => ({usePromptControl: () => mockControl}))
jest.mock('#/components/TrendingTopics', () => {
  const actual = jest.requireActual<
    typeof import('#/components/TrendingTopics')
  >('#/components/TrendingTopics')
  return {
    getTrendingTopicFeedUri: actual.getTrendingTopicFeedUri,
    useTrendingTopicSeen: (
      ...args: [string, string | undefined, number, string | undefined]
    ) => mockSeen(...args),
    TrendingTopicsPrompt: ({onConfirm}: {onConfirm: () => void}) => (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel="hide trends"
        accessibilityHint=""
        onPress={onConfirm}
      />
    ),
  }
})
jest.mock('#/components/Link', () => ({
  Link: (
    props: Record<string, unknown> & {
      label: string
      testID?: string
      onPress?: () => void
      children: (state: {hovered: boolean; pressed: boolean}) => React.ReactNode
    },
  ) => {
    mockLink(props)
    return (
      <MockPressable
        testID={props.testID}
        accessibilityRole="link"
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {props.children({hovered: false, pressed: false})}
      </MockPressable>
    )
  },
}))
jest.mock('#/components/SubtleHover', () => ({SubtleHover: () => null}))
jest.mock('#/components/AvatarStack', () => {
  const AvatarStack = (props: Record<string, unknown>) => {
    mockAvatar(props)
    return null
  }
  return {AvatarStack, make: AvatarStack}
})
jest.mock('#/components/RichText', () => ({
  RichText: (props: {value: RichText} & Record<string, unknown>) => {
    mockDescription(props)
    return <MockText>{props.value.text}</MockText>
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/view/com/util/LoadingPlaceholder', () => ({
  LoadingPlaceholder: (props: Record<string, unknown>) => {
    mockPlaceholder(props)
    return <MockView testID="placeholder" />
  },
}))
jest.mock('#/components/icons/SvgIconTrending', () => ({
  Trending3_Stroke2_Corner1_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconDotGrid', () => ({
  DotGrid3x1_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconMagnifyingGlass', () => ({
  MagnifyingGlass_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/common', () => ({sizes: {md: 20, lg: 24}}))
jest.mock('#/lib/custom-animations/PressableScale', () => ({
  PressableScale: () => null,
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    children,
    label,
    onPress,
  }: PropsWithChildren<{label: string; onPress: () => void}>) => (
    <MockPressable
      accessibilityRole="button"
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonIcon: () => null,
}))
jest.mock('#/view/com/util/UserAvatar', () => ({UserAvatar: () => null}))
jest.mock('#/components/FeedCard', () => ({SaveButton: () => null}))
const people = [
  {did: 'did:plc:a', filter: true},
  {did: 'did:plc:b', blur: true},
  {did: 'did:plc:c'},
  {did: 'did:plc:d'},
  {did: 'did:plc:e'},
  {did: 'did:plc:f'},
]
const trend = {
  link: '/profile/did%3Aplc%3Aowner/feed/trend',
  displayName: 'Topic',
  topic: 'Topic',
  description: 'Read https://example.test',
  postCount: 1,
  actors: people,
} as unknown as Trend
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function Wrapper({children}: PropsWithChildren) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockEnabled = true
  mockDisabled = false
  mockCount = 2
  mockData = undefined
  mockLoading = false
  mockRefetching = false
  mockError = null
  mockModeration = true
  i18n.activate('en')
})
test('feature gating and loading skeleton count, including loading despite an error', async () => {
  mockEnabled = false
  const shell = await renderAsync(<ExploreTrendingTopics />, {wrapper: Wrapper})
  expect(mockQuery).not.toHaveBeenCalled()
  mockEnabled = true
  mockDisabled = true
  await shell.rerenderAsync(<ExploreTrendingTopics />)
  expect(mockQuery).not.toHaveBeenCalled()
  mockDisabled = false
  await shell.rerenderAsync(<ExploreTrendingTopics />)
  expect(mockFeature).toHaveBeenLastCalledWith('topic-count', 10)
  expect(mockQuery).toHaveBeenLastCalledWith({fetchLimit: 4, limit: 2})
  expect(shell.queryByText('Trending')).toBeNull()
  mockLoading = true
  mockError = new Error('offline')
  await shell.unmountAsync()
  const loading = await renderAsync(<ExploreTrendingTopics />, {
    wrapper: Wrapper,
  })
  expect(loading.getByText('Trending')).toBeTruthy()
  expect(loading.getAllByTestId('placeholder')).toHaveLength(20)
})
test('actual feed URI, moderation order and top-three actors, descriptions and analytics order', async () => {
  mockCount = 15
  mockData = {trends: [trend], recId: 'receipt'}
  const shell = await renderAsync(<ExploreTrendingTopics />, {wrapper: Wrapper})
  expect(mockQuery).toHaveBeenLastCalledWith({fetchLimit: 20, limit: 15})
  expect(shell.getByText('1.')).toBeTruthy()
  expect(shell.getByText('1 post')).toBeTruthy()
  expect(mockSeen).toHaveBeenLastCalledWith(
    'explore',
    'at://did:plc:owner/app.bsky.feed.generator/trend',
    1,
    'receipt',
  )
  expect(mockModerate.mock.calls.map(args => args[0])).toEqual(people)
  const first = mockModerate.mock.results[0]
  const second = mockModerate.mock.results[1]
  if (first.type !== 'return' || second.type !== 'return')
    throw new Error('Expected moderation decisions')
  expect(first.value.ui).toHaveBeenCalledTimes(1)
  expect(second.value.ui).toHaveBeenCalledTimes(2)
  expect(mockAvatar.mock.calls.at(-1)?.[0].profiles).toEqual(people.slice(2, 5))
  const description = mockDescription.mock.calls.at(-1)?.[0].value
  expect(description).toBeInstanceOf(RichText)
  expect((description as RichText).text).toBe(trend.description)
  expect((description as RichText).facets?.length).toBeGreaterThan(0)
  await fireEventAsync.press(
    shell.getByRole('link', {name: 'Browse topic Topic'}),
  )
  expect(mockEvents).toEqual([
    [
      'trendingTopic:click',
      {
        context: 'explore',
        feedUri: 'at://did:plc:owner/app.bsky.feed.generator/trend',
        rank: 1,
        recId: 'receipt',
      },
    ],
  ])
  await fireEventAsync.press(
    shell.getByRole('button', {name: 'Trending options'}),
  )
  expect(mockOpen).toHaveBeenCalledTimes(1)
  await fireEventAsync.press(shell.getByRole('button', {name: 'hide trends'}))
  expect(mockEvents.slice(-2)).toEqual([
    ['trendingTopics:hide', {context: 'explore:trending'}],
    ['disabled', true],
  ])
})
test('plural counts and category labels, absent moderation and description, non-feed link', async () => {
  mockModeration = false
  const row = {
    ...trend,
    link: '/search?q=foo',
    postCount: 1200,
    description: undefined,
  }
  const shell = await renderAsync(
    <TrendRow trend={row} rank={2}>
      <MockText>extra</MockText>
    </TrendRow>,
    {wrapper: Wrapper},
  )
  expect(shell.getByText('2.')).toBeTruthy()
  expect(shell.getByText('1.2K posts')).toBeTruthy()
  expect(shell.getByText('extra')).toBeTruthy()
  expect(mockAvatar).not.toHaveBeenCalled()
  expect(mockDescription).not.toHaveBeenCalled()
  expect(mockSeen).toHaveBeenLastCalledWith('explore', undefined, 2, undefined)
  const {result, rerenderAsync} = await renderHookAsync(
    ({category}: {category: Trend['category']}) =>
      useCategoryDisplayName(category),
    {initialProps: {category: 'sports'}, wrapper: Wrapper},
  )
  expect(result.current).toBe('Sports')
  await rerenderAsync({category: 'video-games'})
  expect(result.current).toBe('Video Games')
  await rerenderAsync({category: 'other'})
  expect(result.current).toBeNull()
})

test('actual German catalog retains the combined count/plural message', async () => {
  i18n.activate('de')
  mockModeration = false
  const shell = await renderAsync(
    <TrendRow trend={{...trend, postCount: 2}} rank={3} />,
    {wrapper: Wrapper},
  )
  expect(shell.getByText('3.')).toBeTruthy()
  expect(shell.getByText('2 Posts')).toBeTruthy()
})
