import {
  type ComponentType,
  type PropsWithChildren,
  type ReactElement,
  type ReactNode,
  useState as mockUseState,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type LiveEventFeed, type LiveEventFeedMetricContext} from '../types'
import {DiscoverFeedLiveEventFeedsAndTrendingBanner} from './DiscoverFeedLiveEventFeedsAndTrendingBanner'
import {SidebarLiveEventFeedsBanner} from './SidebarLiveEventFeedsBanner'

type Action = {type: 'hideFeed' | 'unhideFeed'; id: string; __canUndo?: boolean}
type MutationProps = {
  feed: LiveEventFeed
  metricContext: LiveEventFeedMetricContext
  onUpdateSuccess: (result: {undoAction: Action | null}) => void
}
type DismissButtonProps = {
  label: string
  style: unknown
  size: string
  shape: string
  onPress: () => void
  children: (state: {hovered: boolean; pressed: boolean}) => ReactNode
}
const mockMutation = jest.fn((_props: MutationProps, _generation: number) => {})
const mockUpdates = jest.fn((_action: Action, _generation: number) => {})
const mockToasts = jest.fn(
  (_node: ReactElement, _options: {type: string}) => {},
)
const mockCards = jest.fn(
  (_props: {feed: LiveEventFeed; metricContext: string}, _kind: string) => {},
)
const mockButtons = jest.fn(
  (_props: Omit<DismissButtonProps, 'onPress' | 'children'>) => {},
)
const mockIcon = jest.fn((_props: Record<string, unknown>) => {})
const mockVariables = new Map<string, Action>()
let mockGeneration = 0
let mockFeeds: LiveEventFeed[] = []
let mockRightNavVisible = false
let mockHovered = false
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  useLayoutBreakpoints: () => ({rightNavVisible: mockRightNavVisible}),
}))
jest.mock('#/features/liveEvents/LiveEventContext', () => ({
  useUserPreferencedLiveEvents: () => ({feeds: mockFeeds}),
}))
jest.mock('#/features/liveEvents/LiveEventPreferences', () => ({
  useUpdateLiveEventPreferences: (props: MutationProps) => {
    'use no memo'
    const [variables, setVariables] = mockUseState(
      mockVariables.get(props.feed.id),
    )
    const generation = ++mockGeneration
    mockMutation(props, generation)
    return {
      mutate: (action: Action) => {
        mockUpdates(action, generation)
        setVariables(action)
      },
      variables,
    }
  },
}))
jest.mock('#/features/liveEvents/components/LiveEventFeedCardWide', () => {
  const Card = (props: {feed: LiveEventFeed; metricContext: string}) => {
    'use no memo'
    mockCards(props, 'wide')
    return <MockText>{props.feed.title}</MockText>
  }
  return {LiveEventFeedCardWide: Card, make: Card}
})
jest.mock('#/features/liveEvents/components/LiveEventFeedCardCompact', () => {
  const Card = (props: {feed: LiveEventFeed; metricContext: string}) => {
    'use no memo'
    mockCards(props, 'compact')
    return <MockText>{props.feed.title}</MockText>
  }
  return {LiveEventFeedCardCompact: Card, make: Card}
})
jest.mock('#/components/Button', () => ({
  Button: ({children, onPress, ...props}: DismissButtonProps) => {
    'use no memo'
    mockButtons(props)
    return (
      <MockPressable
        testID="dismiss-live-event"
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={onPress}>
        {children({hovered: mockHovered, pressed: false})}
      </MockPressable>
    )
  },
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: (props: Record<string, unknown>) => {
    mockIcon(props)
    return null
  },
}))
jest.mock('#/components/Toast', () => ({
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Icon: () => null,
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  Action: ({
    label,
    onPress,
    children,
  }: PropsWithChildren<{label: string; onPress: () => void}>) => (
    <MockPressable
      testID="undo-live-event"
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  show: (node: ReactElement, options: {type: string}) =>
    mockToasts(node, options),
}))

const feed: LiveEventFeed = {
  id: 'feed1',
  preview: false,
  title: 'Test event',
  url: 'https://bsky.app/profile/alice.example/feed/f',
  layouts: {
    wide: {
      title: 'Wide',
      overlayColor: '#124578',
      textColor: '#ffffff',
      image: 'wide',
      blurhash: 'wide',
    },
    compact: {
      title: 'Compact',
      overlayColor: '#876543',
      textColor: '#ddaa33',
      image: 'compact',
      blurhash: 'compact',
    },
  },
}
const second = {...feed, id: 'feed2', title: 'Second event'}
function clear() {
  jest.clearAllMocks()
  mockGeneration = 0
  mockVariables.clear()
  mockRightNavVisible = false
  mockHovered = false
  mockFeeds = [feed, second]
}
function wrapper(node: ReactNode) {
  return <I18nProvider i18n={i18n}>{node}</I18nProvider>
}
function activate(locale: 'en' | 'de') {
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
}
async function run(Banner: ComponentType, context: 'discover' | 'sidebar') {
  clear()
  activate('en')
  const tree = await renderAsync(wrapper(<Banner />))
  expect(tree.getAllByTestId('dismiss-live-event')).toHaveLength(2)
  expect(
    mockCards.mock.calls.map(([p, kind]) => [p.feed.id, p.metricContext, kind]),
  ).toEqual(
    mockFeeds.map(f => [
      f.id,
      context,
      context === 'discover' ? 'wide' : 'compact',
    ]),
  )
  expect(mockIcon.mock.calls[0][0]).toMatchObject({
    fill: feed.layouts.wide.textColor,
    size: 'xs',
  })
  const [oldProps, oldGeneration] = mockMutation.mock.calls.find(
    ([p]) => p.feed.id === 'feed1',
  )!
  await fireEventAsync.press(tree.getAllByTestId('dismiss-live-event')[0])
  expect(mockUpdates.mock.calls[0]).toStrictEqual([
    {type: 'hideFeed', id: 'feed1'},
    oldGeneration,
  ])
  mockVariables.set('feed1', {type: 'hideFeed', id: 'feed1'})
  mockHovered = true
  await tree.rerenderAsync(wrapper(<Banner />))
  expect(tree.getAllByTestId('dismiss-live-event')).toHaveLength(1)
  expect(mockMutation.mock.calls.at(-1)![1]).not.toBe(oldGeneration)
  // The actual SDK undo object, including its private flag, must be forwarded
  // intact to the mutator from the callback's originating render.
  const undo = Object.assign(
    {type: 'unhideFeed' as const, id: 'feed1', __canUndo: false},
    {[Symbol('opaque')]: true},
  )
  oldProps.onUpdateSuccess({undoAction: undo})
  const [hiddenToast, options] = mockToasts.mock.calls.at(-1)!
  expect(options).toEqual({type: 'success'})
  activate('de')
  const toast = await renderAsync(wrapper(hiddenToast))
  expect(toast.toJSON()).not.toBeNull()
  await fireEventAsync.press(toast.getByTestId('undo-live-event'))
  expect(mockUpdates.mock.calls.at(-1)![0] === undo).toBe(true)
  expect(mockUpdates.mock.calls.at(-1)![1]).toBe(oldGeneration)
  await toast.unmountAsync()
  oldProps.onUpdateSuccess({undoAction: null})
  const done = await renderAsync(wrapper(mockToasts.mock.calls.at(-1)![0]))
  expect(done.queryByTestId('undo-live-event')).toBeNull()
  expect(done.toJSON()).not.toBeNull()
  await done.unmountAsync()
  await tree.unmountAsync()
}
it('preserves both live-event dismiss banners, exact mutation capture, and localized undo toasts', async () => {
  await run(DiscoverFeedLiveEventFeedsAndTrendingBanner, 'discover')
  await run(SidebarLiveEventFeedsBanner, 'sidebar')
})

it('only shows discover banners when the sidebar is hidden and feeds exist', async () => {
  for (const Banner of [DiscoverFeedLiveEventFeedsAndTrendingBanner]) {
    clear()
    activate('en')
    mockRightNavVisible = true
    const tree = await renderAsync(wrapper(<Banner />))
    expect(tree.toJSON()).toBeNull()
    expect(mockMutation).not.toHaveBeenCalled()
    mockRightNavVisible = false
    mockFeeds = []
    await tree.rerenderAsync(wrapper(<Banner />))
    expect(tree.toJSON()).toBeNull()
    expect(mockMutation).not.toHaveBeenCalled()
    await tree.unmountAsync()
  }
})
