import {type ComponentType, type PropsWithChildren, type ReactNode} from 'react'
import {Pressable as MockPressable, Text as MockText} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type LiveEventFeed} from '../types'
import {ExploreScreenLiveEventFeedsBanner} from './ExploreScreenLiveEventFeedsBanner'
import {LiveEventFeedCardCompact} from './LiveEventFeedCardCompact'
import {LiveEventFeedCardWide} from './LiveEventFeedCardWide'

type CardProps = Parameters<typeof LiveEventFeedCardWide>[0]
type LinkProps = {
  to: string
  label: string
  style: unknown
  onPress: () => void
  children: (state: {hovered: boolean; pressed: boolean}) => ReactNode
}
const mockMetric = jest.fn()
const mockAx = {metric: mockMetric}
const mockLink = jest.fn(
  (_props: Omit<LinkProps, 'children' | 'onPress'>) => {},
)
const mockGradient = jest.fn((_props: Record<string, unknown>) => {})
const mockImage = jest.fn((_props: Record<string, unknown>) => {})
const mockIcon = jest.fn((_props: Record<string, unknown>) => {})
const mockTheme = {atoms: {border_contrast_low: {borderColor: '#ddd'}}}
let mockGtPhone = false
let mockHovered = false
let mockPressed = false
let mockFeeds: LiveEventFeed[] = []
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  useTheme: () => mockTheme,
  useBreakpoints: () => ({gtPhone: mockGtPhone}),
  utils: {alpha: (color: string, a: number) => `${color}:${a}`},
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/features/liveEvents/LiveEventContext', () => ({
  useLiveEvents: () => ({feeds: mockFeeds}),
}))
jest.mock('#/components/Link', () => ({
  Link: ({children, onPress, ...props}: LinkProps) => {
    'use no memo'
    mockLink(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={onPress}
        testID="event-link">
        {children({hovered: mockHovered, pressed: mockPressed})}
      </MockPressable>
    )
  },
}))
jest.mock('expo-image', () => ({
  Image: (props: Record<string, unknown>) => {
    mockImage(props)
    return null
  },
}))
jest.mock('expo-linear-gradient', () => ({
  LinearGradient: (props: Record<string, unknown>) => {
    mockGradient(props)
    return null
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children, ...props}: PropsWithChildren) => (
    <MockText {...props}>{children}</MockText>
  ),
}))
jest.mock('#/components/icons/SvgIconLive', () => ({
  Live_Stroke2_Corner0_Rounded: (props: Record<string, unknown>) => {
    mockIcon(props)
    return null
  },
}))

const feed: LiveEventFeed = {
  id: 'feed1',
  preview: true,
  title: 'Test event',
  url: 'https://bsky.app/profile/alice.example/feed/f?x=y',
  layouts: {
    wide: {
      title: 'Wide event',
      overlayColor: '#124578',
      textColor: '#ffffff',
      image: 'https://example.invalid/wide.webp',
      blurhash: 'wide-hash',
    },
    compact: {
      title: 'Compact event',
      overlayColor: '#876543',
      textColor: '#ddaa33',
      image: 'https://example.invalid/compact.webp',
      blurhash: 'compact-hash',
    },
  },
}
function clear() {
  mockMetric.mockClear()
  mockLink.mockClear()
  mockGradient.mockClear()
  mockImage.mockClear()
  mockIcon.mockClear()
}
beforeEach(() => {
  clear()
  mockHovered = false
  mockPressed = false
  mockGtPhone = false
  mockFeeds = []
})
async function run(
  Card: ComponentType<CardProps>,
  locale: 'en' | 'de',
  compact: boolean,
) {
  clear()
  mockHovered = false
  mockPressed = false
  mockGtPhone = false
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
  const tree = await renderAsync(
    <I18nProvider i18n={i18n}>
      <Card feed={feed} metricContext="discover" />
    </I18nProvider>,
  )
  expect(mockLink.mock.calls.at(-1)![0].to).toBe(
    '/profile/alice.example/feed/f',
  )
  expect(mockMetric.mock.calls).toEqual([
    ['liveEvents:feedBanner:seen', {feed: feed.url, context: 'discover'}],
  ])
  expect(mockImage.mock.calls.at(-1)![0]).toMatchObject({
    source: {
      uri: compact ? feed.layouts.compact.image : feed.layouts.wide.image,
    },
    placeholder: {blurhash: compact ? 'compact-hash' : 'wide-hash'},
    contentFit: 'cover',
    placeholderContentFit: 'cover',
    useAppleWebpCodec: true,
  })
  expect(tree.toJSON()).not.toBeNull()
  await fireEventAsync.press(tree.getByTestId('event-link'))
  const next = {
    ...feed,
    preview: false,
    url: 'https://example.invalid/profile/alice.example/feed/f',
    title: 'Another event',
  }
  mockHovered = true
  mockGtPhone = true
  await tree.rerenderAsync(
    <I18nProvider i18n={i18n}>
      <Card feed={next} metricContext="settings" />
    </I18nProvider>,
  )
  expect(mockLink.mock.calls.at(-1)![0].to).toBe('/')
  expect(mockGradient.mock.calls.at(-2)![0]).toMatchObject({
    style: expect.arrayContaining([
      {transitionDuration: '200ms', opacity: 0.6},
    ]),
  })
  await fireEventAsync.press(tree.getByTestId('event-link'))
  expect(mockMetric.mock.calls).toEqual([
    ['liveEvents:feedBanner:seen', {feed: feed.url, context: 'discover'}],
    ['liveEvents:feedBanner:click', {feed: feed.url, context: 'discover'}],
    ['liveEvents:feedBanner:click', {feed: next.url, context: 'settings'}],
  ])
  await tree.unmountAsync()
}
it.each(['en', 'de'] as const)(
  'preserves both live feed card render paths and impression/click timing (%s)',
  async locale => {
    await run(LiveEventFeedCardWide, locale, false)
    await run(LiveEventFeedCardCompact, locale, true)
  },
)

it('preserves Explore ordering, per-feed impression and click contexts', async () => {
  i18n.loadAndActivate({locale: 'en', messages: en})
  mockFeeds = [
    feed,
    {
      ...feed,
      id: 'feed2',
      url: 'https://bsky.app/profile/bob.example/feed/g',
      title: 'Second event',
    },
  ]
  async function explore(Component: ComponentType) {
    clear()
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <Component />
      </I18nProvider>,
    )
    expect(tree.getAllByTestId('event-link')).toHaveLength(2)
    expect(mockMetric.mock.calls).toEqual(
      mockFeeds.map(f => [
        'liveEvents:feedBanner:seen',
        {feed: f.url, context: 'explore'},
      ]),
    )
    await fireEventAsync.press(tree.getAllByTestId('event-link')[1])
    expect(mockMetric.mock.calls.at(-1)).toEqual([
      'liveEvents:feedBanner:click',
      {feed: mockFeeds[1].url, context: 'explore'},
    ])
    await tree.unmountAsync()
  }
  await explore(ExploreScreenLiveEventFeedsBanner)
})
