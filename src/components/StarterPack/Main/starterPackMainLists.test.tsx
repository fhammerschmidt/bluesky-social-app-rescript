import {
  createRef,
  type PropsWithChildren,
  type ReactElement,
  type ReactNode,
} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages} from '#/locale/locales/en/messages'
import {type ListRef} from '#/view/com/util/List'
import {type SectionRef} from '#/screens/Profile/Sections/types'
import {type app} from '#/lexicons'
import {FeedsList} from './FeedsList'
import {PostsList} from './PostsList'
import {ProfilesList} from './ProfilesList'

const self = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'self.test',
} satisfies app.bsky.actor.defs.ProfileView
const first = {
  did: 'did:plc:abcdefghijklmnopqrstuvwa',
  handle: 'first.test',
} satisfies app.bsky.actor.defs.ProfileView
const second = {
  did: 'did:plc:abcdefghijklmnopqrstuvwb',
  handle: 'second.test',
} satisfies app.bsky.actor.defs.ProfileView
const opted = {
  did: 'did:plc:abcdefghijklmnopqrstuvwc',
  handle: 'opted.test',
} satisfies app.bsky.actor.defs.ProfileView
const blocked = {
  did: 'did:plc:abcdefghijklmnopqrstuvwd',
  handle: 'blocked.test',
  viewer: {blockedBy: true},
} satisfies app.bsky.actor.defs.ProfileView
const labeler = {
  did: 'did:plc:abcdefghijklmnopqrstuvwe',
  handle: 'labeler.test',
  associated: {labeler: true},
} satisfies app.bsky.actor.defs.ProfileView
const listUri = `at://${self.did}/app.bsky.graph.list/list` as const
const otherUri = `at://${first.did}/app.bsky.graph.list/list` as const
const row = (
  subject: app.bsky.actor.defs.ProfileView,
  index: number,
  subjectOptedOut?: true,
): app.bsky.graph.defs.ListItemView => ({
  uri: `at://${self.did}/app.bsky.graph.listitem/${index}`,
  subject,
  ...(subjectOptedOut ? {subjectOptedOut} : {}),
})
const selfRow = row(self, 1),
  firstRow = row(first, 2),
  secondRow = row(second, 3),
  optedRow = row(opted, 4, true)
const data = [
  selfRow,
  row(blocked, 5),
  firstRow,
  optedRow,
  row(labeler, 6),
  secondRow,
]
const feed = (
  name: string,
  index: number,
): app.bsky.feed.defs.GeneratorView => ({
  cid: 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
  indexedAt: '2026-01-02T03:04:05.000Z',
  uri: `at://${self.did}/app.bsky.feed.generator/${index}`,
  did: self.did,
  creator: self,
  displayName: name,
})
const feed1 = feed('Feed one', 1),
  feed2 = feed('Feed two', 2)
const moderationOpts = {} as ModerationOpts
const mockScroll = jest.fn((_params: object) => {})
// The tested components only call scrollToOffset on this native host handle.
const scrollElRef = {
  current: {scrollToOffset: mockScroll},
} as unknown as ListRef
const mockMetric = jest.fn((_name: string, _data: object) => {
  mockOrder.push('metric')
})
const mockRemove = jest.fn((_data: object) => {
  mockOrder.push('remove')
})
const mockToast = jest.fn((_message: string, _options?: object) => {})
const mockCleanError = jest.fn((_error: unknown) => 'Clean error')
const mockProfile = jest.fn(
  (_props: {
    profile: app.bsky.actor.defs.ProfileView
    moderationOpts: ModerationOpts
    logContext: string
  }) => {},
)
const mockFeed = jest.fn((_props: object) => {})
const mockFooter = jest.fn((_props: object) => {})
const mockPlaceholder = jest.fn((_props: object) => {})
const mockBottom = jest.fn((_offset: number) => 11)
let mockData: app.bsky.graph.defs.ListItemView[] | undefined
let mockError = false
let mockWeb = false
let mockPending = false
let mockOrder: string[]
let mockResolve: () => void
const mockRefetch = jest.fn(
  () =>
    new Promise<void>(resolve => {
      mockResolve = resolve
    }),
)
type Callbacks = {onSuccess: () => void; onError: (reason: unknown) => void}
let mockCallbacks: Callbacks
type ListProps = {
  data: object[]
  renderItem: (info: {
    item: object
    index: number
  }) => ReactElement<{style: unknown[]}>
  keyExtractor: (item: object) => string
  ref: ListRef
  headerOffset: number
  ListFooterComponent: ReactElement<{style: unknown}>
  showsVerticalScrollIndicator: boolean
  desktopFixedHeight: boolean
  initialNumToRender?: number
  refreshing?: boolean
  onRefresh?: () => void
}
type PostProps = {
  feed: string
  enabled: boolean
  pollInterval: number
  scrollElRef: ListRef
  renderEmptyState: () => ReactNode
  headerOffset: number
}
const mockList = jest.fn((_props: ListProps) => {})
const mockPosts = jest.fn((_props: PostProps) => {})
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_NATIVE() {
    return !mockWeb
  },
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: self}),
}))
jest.mock('#/state/queries/listMembersQueries', () => ({
  useAllListMembersQuery: () => ({
    data: mockData,
    refetch: mockRefetch,
    isError: mockError,
  }),
}))
jest.mock('#/state/queries/listMembershipsQueries', () => ({
  useListMembershipRemoveMutation: (callbacks: Callbacks) => {
    mockCallbacks = callbacks
    return {mutate: mockRemove, isPending: mockPending}
  },
}))
jest.mock('#/lib/hooks/useBottomBarOffset', () => ({
  useBottomBarOffset: (offset: number) => mockBottom(offset),
}))
jest.mock('#/lib/hooks/useInitialNumToRender', () => ({
  useInitialNumToRender: () => 17,
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (error: unknown) => mockCleanError(error),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/components/Toast', () => ({
  show: (message: string, opts?: object) => mockToast(message, opts),
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[key]: true})}),
  useTheme: () => ({atoms: {border_contrast_low: {borderColor: 'gray'}}}),
}))
jest.mock('#/view/com/util/List', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    List: (props: ListProps) => {
      'use no memo'
      mockList(props)
      return (
        <View>
          {props.data.map((item, index) => (
            <View key={props.keyExtractor(item)}>
              {props.renderItem({item, index})}
            </View>
          ))}
        </View>
      )
    },
  }
})
jest.mock('#/view/com/posts/LegacyPostFeed', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    PostFeed: (props: PostProps) => {
      'use no memo'
      mockPosts(props)
      return <View>{props.renderEmptyState()}</View>
    },
  }
})
jest.mock('#/view/com/util/EmptyState', () => {
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const mockComponentAlias = ({message}: {message: string}) => {
    'use no memo'
    return <Text>{message}</Text>
  }
  return {
    EmptyState: mockComponentAlias,
    make: mockComponentAlias,
  }
})
jest.mock('#/components/Lists', () => {
  const Footer = (props: object) => {
    'use no memo'
    mockFooter(props)
    return null
  }
  const Placeholder = (props: object) => {
    'use no memo'
    mockPlaceholder(props)
    return null
  }
  return {
    ListFooter: Footer,
    Footer: {make: Footer},
    Footer$make: Footer,
    ListMaybePlaceholder: Placeholder,
    Placeholder: {make: Placeholder},
    Placeholder$make: Placeholder,
  }
})
jest.mock('#/components/ProfileCardMain', () => {
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Default: (props: {
      profile: app.bsky.actor.defs.ProfileView
      moderationOpts: ModerationOpts
      logContext: string
    }) => {
      'use no memo'
      mockProfile(props)
      return <Text>{props.profile.handle}</Text>
    },
  }
})
jest.mock('#/components/FeedCard', () => {
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Feed = (props: {view: {displayName: string}}) => {
    'use no memo'
    mockFeed(props)
    return <Text>{props.view.displayName}</Text>
  }
  return {Default: Feed, make: Feed}
})
jest.mock('#/components/icons/SvgIconHashtag', () => ({
  HashtagWide_Stroke1_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Admonition', () => {
  const {Text, View, Pressable} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Outer = ({children}: PropsWithChildren) => {
    'use no memo'
    return <View>{children}</View>
  }
  return {
    Outer,
    Row: Outer,
    Content: Outer,
    Icon: () => null,
    Text: ({children}: PropsWithChildren) => {
      'use no memo'
      return <Text>{children}</Text>
    },
    Button: ({
      children,
      label,
      disabled,
      onPress,
    }: PropsWithChildren<{
      label: string
      disabled: boolean
      onPress: () => void
    }>) => {
      'use no memo'
      return (
        <Pressable
          accessibilityRole="button"
          accessibilityLabel={label}
          accessibilityHint=""
          accessibilityState={{disabled}}
          disabled={disabled}
          onPress={onPress}>
          {children}
        </Pressable>
      )
    },
  }
})
jest.mock('#/components/Button', () => {
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ButtonText: ({children}: PropsWithChildren) => {
      'use no memo'
      return <Text>{children}</Text>
    },
    ButtonIcon: () => null,
  }
})
jest.mock('#/components/Loader', () => ({Loader: () => null}))

function wrap(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
beforeEach(() => {
  jest.clearAllMocks()
  mockData = data
  mockError = false
  mockWeb = false
  mockPending = false
  mockOrder = []
  i18n.loadAndActivate({locale: 'en', messages})
})

test('posts preserve forwardRef and callback identity, actual poll/feed and empty state', () => {
  expect(typeof PostsList).toBe('object')
  const ref = createRef<SectionRef>()
  const ui = render(
    wrap(
      <PostsList
        ref={ref}
        scrollElRef={scrollElRef}
        listUri={listUri}
        headerHeight={31}
      />,
    ),
  )
  expect(ui.getByText('This feed is empty.')).toBeTruthy()
  expect(mockPosts).toHaveBeenLastCalledWith({
    enabled: true,
    feed: 'list|' + listUri,
    pollInterval: 60000,
    scrollElRef,
    renderEmptyState: expect.any(Function),
    headerOffset: 31,
  })
  expect(mockPosts.mock.lastCall?.[0].scrollElRef === scrollElRef).toBe(true)
  ref.current?.scrollToTop()
  expect(mockScroll).toHaveBeenLastCalledWith({animated: true, offset: -31})
  const firstCallback = ref.current?.scrollToTop
  ui.rerender(
    wrap(
      <PostsList
        ref={ref}
        scrollElRef={scrollElRef}
        listUri={listUri}
        headerHeight={31}
      />,
    ),
  )
  expect(ref.current?.scrollToTop === firstCallback).toBe(true)
  ui.rerender(
    wrap(
      <PostsList
        ref={ref}
        scrollElRef={scrollElRef}
        listUri={listUri}
        headerHeight={51}
      />,
    ),
  )
  expect(ref.current?.scrollToTop === firstCallback).toBe(false)
  ref.current?.scrollToTop()
  expect(mockScroll).toHaveBeenLastCalledWith({animated: true, offset: -51})
  ui.unmount()
  expect(ref.current).toBeNull()

  const cleanup = jest.fn()
  const callback = jest.fn((_value: SectionRef | null) => cleanup)
  const cbUi = render(
    wrap(
      <PostsList
        ref={callback}
        scrollElRef={scrollElRef}
        listUri={listUri}
        headerHeight={19}
      />,
    ),
  )
  expect(callback.mock.lastCall?.[0]).toEqual({
    scrollToTop: expect.any(Function),
  })
  cbUi.unmount()
  expect(cleanup).toHaveBeenCalledTimes(1)
})

test('feed list keeps first header height, raw rows, native/web border and scroll', () => {
  const ref = createRef<SectionRef>()
  const feeds = [feed1, feed2]
  let ui = render(
    wrap(
      <FeedsList
        ref={ref}
        feeds={feeds}
        scrollElRef={scrollElRef}
        headerHeight={30}
      />,
    ),
  )
  let p = mockList.mock.lastCall?.[0]
  expect(p?.data === feeds).toBe(true)
  expect(p?.ref === scrollElRef).toBe(true)
  expect(p?.keyExtractor(feed1)).toBe(feed1.uri)
  expect(p?.ListFooterComponent.props.style).toEqual([{height: 41}])
  expect(p?.renderItem({item: feed1, index: 0}).props.style).toEqual([
    {p_lg: true},
    false,
    {borderColor: 'gray'},
  ])
  expect(mockFeed.mock.lastCall?.[0]).toEqual({view: feed2})
  expect(mockBottom).toHaveBeenCalledWith(20)
  ref.current?.scrollToTop()
  expect(mockScroll).toHaveBeenLastCalledWith({animated: true, offset: -30})
  ui.rerender(
    wrap(
      <FeedsList
        ref={ref}
        feeds={feeds}
        scrollElRef={scrollElRef}
        headerHeight={50}
      />,
    ),
  )
  p = mockList.mock.lastCall?.[0]
  expect(p?.headerOffset).toBe(50)
  expect(p?.ListFooterComponent.props.style).toEqual([{height: 41}])
  ui.unmount()
  mockWeb = true
  ui = render(
    wrap(
      <FeedsList
        ref={ref}
        feeds={feeds}
        scrollElRef={scrollElRef}
        headerHeight={45}
      />,
    ),
  )
  p = mockList.mock.lastCall?.[0]
  expect(p?.renderItem({item: feed1, index: 0}).props.style).toEqual([
    {p_lg: true},
    {border_t: true},
    {borderColor: 'gray'},
  ])
  ref.current?.scrollToTop()
  expect(mockScroll).toHaveBeenLastCalledWith({animated: false, offset: -45})
})

test('profiles exclude blocked and labeler, reverse server order, opt-outs and owner stable sorting', () => {
  const ref = createRef<SectionRef>()
  let ui = render(
    wrap(
      <ProfilesList
        ref={ref}
        listUri={listUri}
        moderationOpts={moderationOpts}
        scrollElRef={scrollElRef}
        headerHeight={31}
      />,
    ),
  )
  let p = mockList.mock.lastCall?.[0]
  expect(p?.data).toEqual([optedRow, selfRow, secondRow, firstRow])
  expect(
    p?.data.every(
      (item, index) => item === [optedRow, selfRow, secondRow, firstRow][index],
    ),
  ).toBe(true)
  expect(data.map(x => x.subject.handle)).toEqual([
    'self.test',
    'blocked.test',
    'first.test',
    'opted.test',
    'labeler.test',
    'second.test',
  ])
  expect(p?.keyExtractor(optedRow)).toBe(optedRow.uri)
  expect(
    mockProfile.mock.calls.every(
      ([props], i) =>
        props.profile === [opted, self, second, first][i] &&
        props.moderationOpts === moderationOpts &&
        props.logContext === 'StarterPackProfilesList',
    ),
  ).toBe(true)
  expect(p?.ListFooterComponent.props.style).toEqual({
    paddingBottom: 11,
    borderTopWidth: 0,
  })
  expect(p?.initialNumToRender).toBe(17)
  expect(ui.queryByText('blocked.test')).toBeNull()
  expect(ui.queryByText('labeler.test')).toBeNull()
  expect(ui.getByText('Opted out of this Starter Pack')).toBeTruthy()
  expect(
    ui.getByRole('button', {name: 'Remove user from Starter Pack'}),
  ).toBeTruthy()
  ref.current?.scrollToTop()
  expect(mockScroll).toHaveBeenLastCalledWith({animated: true, offset: -31})
  ui.unmount()

  ui = render(
    wrap(
      <ProfilesList
        listUri={otherUri}
        moderationOpts={moderationOpts}
        scrollElRef={scrollElRef}
        headerHeight={31}
      />,
    ),
  )
  p = mockList.mock.lastCall?.[0]
  expect(p?.data).toEqual([optedRow, secondRow, firstRow, selfRow])
  expect(ui.getByText('Opted out of this Starter Pack')).toBeTruthy()
  expect(
    ui.queryByRole('button', {name: 'Remove user from Starter Pack'}),
  ).toBeNull()
})

test('owner removal retains raw mutation args, ordering, success hide and error cleanup', () => {
  let ui = render(
    wrap(
      <ProfilesList
        listUri={listUri}
        moderationOpts={moderationOpts}
        scrollElRef={scrollElRef}
        headerHeight={31}
      />,
    ),
  )
  fireEvent.press(
    ui.getByRole('button', {name: 'Remove user from Starter Pack'}),
  )
  expect(mockOrder).toEqual(['metric', 'remove'])
  expect(mockMetric).toHaveBeenCalledWith('starterPack:removeUser', {
    context: 'opt-out',
  })
  expect(mockRemove).toHaveBeenCalledWith({
    listUri,
    actorDid: opted.did,
    membershipUri: optedRow.uri,
  })
  const err = {message: 'offline'}
  mockCallbacks.onError(err)
  expect(mockCleanError.mock.lastCall?.[0] === err).toBe(true)
  expect(mockToast).toHaveBeenLastCalledWith('Clean error', {type: 'error'})
  act(() => {
    mockCallbacks.onSuccess()
  })
  expect(ui.queryByText('Opted out of this Starter Pack')).toBeNull()
  expect(mockToast).toHaveBeenLastCalledWith(
    'Removed from Starter Pack',
    undefined,
  )
  ui.unmount()

  mockPending = true
  ui = render(
    wrap(
      <ProfilesList
        listUri={listUri}
        moderationOpts={moderationOpts}
        scrollElRef={scrollElRef}
        headerHeight={31}
      />,
    ),
  )
  fireEvent.press(
    ui.getByRole('button', {name: 'Remove user from Starter Pack'}),
  )
  expect(mockRemove).toHaveBeenCalledTimes(1)
})

test('profile refresh stays pending until actual promise resolves, and missing-data error placeholder', async () => {
  let ui = render(
    wrap(
      <ProfilesList
        listUri={listUri}
        moderationOpts={moderationOpts}
        scrollElRef={scrollElRef}
        headerHeight={31}
      />,
    ),
  )
  const p = mockList.mock.lastCall?.[0]
  expect(p?.refreshing).toBe(false)
  act(() => {
    expect(p?.onRefresh?.()).toBeUndefined()
  })
  expect(mockList.mock.lastCall?.[0].refreshing).toBe(true)
  await act(async () => {
    mockResolve()
    await Promise.resolve()
  })
  expect(mockList.mock.lastCall?.[0].refreshing).toBe(false)
  ui.unmount()

  mockData = undefined
  mockError = true
  ui = render(
    wrap(
      <ProfilesList
        listUri={listUri}
        moderationOpts={moderationOpts}
        scrollElRef={scrollElRef}
        headerHeight={31}
      />,
    ),
  )
  expect(mockPlaceholder).toHaveBeenLastCalledWith({
    isLoading: true,
    isError: true,
    onRetry: mockRefetch,
  })
})
