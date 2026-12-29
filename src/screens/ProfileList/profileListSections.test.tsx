import {createRef, type PropsWithChildren, type ReactNode} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {AboutSection} from './AboutSection'
import {ErrorScreen} from './components/ErrorScreen'
import {FeedSection} from './FeedSection'

type AboutProps = Parameters<typeof AboutSection>[0]
type FeedProps = Parameters<typeof FeedSection>[0]
type MemberProps = {
  testID: string
  renderHeader: () => ReactNode
  renderEmptyState: () => ReactNode
  onScrolledDownChange: (v: boolean) => void
  list: string
  scrollElRef: AboutProps['scrollElRef']
  headerOffset: number
}
type PostProps = {
  testID: string
  renderEmptyState: () => ReactNode
  onScrolledDownChange: (v: boolean) => void
  onHasNew: (v: boolean) => void
  enabled: boolean
  feed: string
  pollInterval: number
  disablePoll: boolean
  scrollElRef: FeedProps['scrollElRef']
  headerOffset: number
}
type LatestProps = {onPress: () => void; label: string; showIndicator: boolean}
const mockMember = jest.fn((_p: MemberProps) => {})
const mockPost = jest.fn((_p: PostProps) => {})
const mockLatest = jest.fn((_p: LatestProps) => {})
const mockTrace: unknown[][] = []
const mockScroll = jest.fn((options: unknown) => {
  mockTrace.push(['scroll', options])
})
const mockReset = jest.fn((options: unknown) => {
  mockTrace.push(['reset', options])
  return Promise.resolve()
})
const mockQuery = {resetQueries: mockReset}
const mockNavState = {routeNames: ['Home']}
const mockHomeAction = {type: 'NAVIGATE', payload: {name: 'Home'}}
let mockCanBack = true
let mockOwner = true
let mockWide = false
let mockFocused = true
let mockNative = true
let mockListener: (() => void) | undefined
const mockNav = {
  canGoBack: () => mockCanBack,
  goBack: () => mockTrace.push(['back']),
  dispatch: (action: unknown) => mockTrace.push(['dispatch', action]),
  getState: () => mockNavState,
}
const mockAdd = jest.fn()
const mockList = {
  uri: 'at://did:plc:a/app.bsky.graph.list/list',
  creator: {did: 'did:plc:a'},
} as unknown as AboutProps['list']
const mockScrollRef = {
  current: {scrollToOffset: mockScroll},
} as unknown as AboutProps['scrollElRef']

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useBreakpoints: () => ({gtMobile: mockWide}),
  useTheme: () => ({atoms: {text_contrast_high: {color: 'contrast'}}}),
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockOwner ? {did: 'did:plc:a'} : null}),
}))
jest.mock('@react-navigation/native', () => ({
  useIsFocused: () => mockFocused,
  useNavigation: () => mockNav,
}))
jest.mock('#/lib/routes/NavigationActions', () => ({
  getHomeNavigationAction: (state: unknown, mode: string) => {
    mockTrace.push(['home', state, mode])
    return mockHomeAction
  },
}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockQuery}))
jest.mock('#/state/queries/LegacyPostFeedQuery', () => ({
  RQKEY: (feed: string) => ['post-feed', feed, {}],
}))
jest.mock('#/state/events', () => ({
  listenSoftReset: (callback: () => void) => {
    mockTrace.push(['subscribe'])
    mockListener = callback
    return () => {
      mockTrace.push(['cleanup'])
      mockListener = undefined
    }
  },
}))
jest.mock('#/view/com/lists/ListMembers', () => {
  const component = (props: MemberProps) => {
    'use no memo'
    mockMember(props)
    return (
      <MockView>
        {props.renderHeader()}
        {props.renderEmptyState()}
      </MockView>
    )
  }
  return {ListMembers: component, make: component}
})
jest.mock('#/view/com/posts/LegacyPostFeed', () => ({
  PostFeed: (props: PostProps) => {
    mockPost(props)
    return <MockView>{props.renderEmptyState()}</MockView>
  },
}))
jest.mock('#/view/com/util/load-latest/LoadLatestBtn', () => {
  const Component = (props: LatestProps) => {
    'use no memo'
    mockLatest(props)
    return (
      <MockPressable testID="latest" onPress={props.onPress}>
        <MockText>{props.label}</MockText>
      </MockPressable>
    )
  }
  return {LoadLatestBtn: Component, make: Component}
})
jest.mock('#/view/com/util/EmptyState', () => {
  const mockComponentAlias = ({message}: {message: string}) => (
    <MockText>{message}</MockText>
  )
  return {EmptyState: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/components/Button', () => ({
  Button: ({
    children,
    ...p
  }: PropsWithChildren<{
    onPress: () => void
    testID?: string
    label: string
    accessibilityHint?: string
  }>) => (
    <MockPressable
      {...p}
      accessibilityLabel={p.label}
      accessibilityHint={p.accessibilityHint}
      onPress={p.onPress}>
      {children}
    </MockPressable>
  ),
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: () => <MockText>icon</MockText>,
}))
jest.mock('#/components/Typography', () => ({
  Text: (p: PropsWithChildren) => <MockText {...p} />,
}))
jest.mock('#/components/icons/SvgIconPerson', () => ({
  PersonPlus_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBulletList', () => ({
  BulletList_Stroke1_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconHashtag', () => ({
  HashtagWide_Stroke1_Corner0_Rounded: () => null,
}))

beforeAll(() => i18n.load({en, de}))
beforeEach(() => {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockOwner = true
  mockWide = false
  mockFocused = true
  mockNative = true
  mockCanBack = true
})

it.each([
  {locale: 'en', owner: true, wide: false, native: true},
  {locale: 'de', owner: true, wide: true, native: false},
  {locale: 'en', owner: false, wide: false, native: true},
])(
  'preserves member header, scroll offset and action props ($locale $owner $wide)',
  async ({locale, owner, wide, native}) => {
    i18n.activate(locale)
    mockOwner = owner
    mockWide = wide
    mockNative = native
    const run = async (Section: typeof AboutSection) => {
      jest.clearAllMocks()
      mockTrace.length = 0
      const ref = createRef<{scrollToTop: () => void}>()
      const tree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Section
            ref={ref}
            list={mockList}
            onPressAddUser={mockAdd}
            scrollElRef={mockScrollRef}
            headerHeight={72}
          />
        </I18nProvider>,
      )
      const props = mockMember.mock.calls.at(-1)![0]
      expect(props.list).toBe(mockList.uri)
      expect(props.scrollElRef).toBe(mockScrollRef)
      expect(props.headerOffset).toBe(72)
      if (owner) {
        await fireEventAsync.press(tree.getByTestId('addUserBtn'))
        await fireEventAsync.press(tree.getByTestId('emptyStateAddUserBtn'))
        expect(mockAdd).toHaveBeenCalledTimes(2)
      } else {
        expect(tree.queryByTestId('addUserBtn')).toBeNull()
        expect(tree.queryByTestId('emptyStateAddUserBtn')).toBeNull()
      }
      await act(async () => {
        props.onScrolledDownChange(true)
        await Promise.resolve()
      })
      expect(mockLatest.mock.calls.at(-1)?.[0].showIndicator).toBe(false)
      expect(mockLatest.mock.calls.at(-1)?.[0].onPress).toBe(
        ref.current?.scrollToTop,
      )
      await fireEventAsync.press(tree.getByTestId('latest'))
      ref.current?.scrollToTop()
      expect(mockTrace).toEqual([
        ['scroll', {animated: native, offset: -72}],
        ['scroll', {animated: native, offset: -72}],
      ])
      await tree.unmountAsync()
      expect(ref.current).toBeNull()
    }
    await run(AboutSection)
  },
)

it.each([true, false])(
  'preserves feed poll/scroll/reset and focused effect cleanup (native=%s)',
  async native => {
    mockNative = native
    i18n.activate(native ? 'en' : 'de')
    const run = async (Section: typeof FeedSection) => {
      jest.clearAllMocks()
      mockTrace.length = 0
      mockFocused = true
      const ref = createRef<{scrollToTop: () => void}>()
      const props: FeedProps = {
        ref,
        feed: 'demo',
        headerHeight: 50,
        scrollElRef: mockScrollRef,
        isFocused: true,
        isOwner: true,
        onPressAddUser: mockAdd,
      }
      const view = (p: FeedProps) => (
        <I18nProvider i18n={i18n}>
          <Section {...p} />
        </I18nProvider>
      )
      const tree = await renderAsync(view(props))
      let feed = mockPost.mock.calls.at(-1)![0]
      expect(feed.pollInterval).toBe(60000)
      expect(feed.enabled).toBe(true)
      expect(feed.disablePoll).toBe(false)
      expect(feed.scrollElRef).toBe(mockScrollRef)
      expect(mockListener).toBe(ref.current?.scrollToTop)
      await act(async () => {
        feed.onHasNew(true)
        await Promise.resolve()
      })
      feed = mockPost.mock.calls.at(-1)![0]
      expect(feed.disablePoll).toBe(true)
      expect(mockLatest.mock.calls.at(-1)?.[0].showIndicator).toBe(true)
      await fireEventAsync.press(tree.getByTestId('latest'))
      expect(mockPost.mock.calls.at(-1)?.[0].disablePoll).toBe(false)
      expect(tree.queryByTestId('latest')).toBeNull()
      expect(mockTrace).toEqual([
        ['subscribe'],
        ['scroll', {animated: native, offset: -50}],
        ['reset', {queryKey: ['post-feed', 'demo', {}]}],
      ])
      mockFocused = false
      await tree.rerenderAsync(
        view({...props, isFocused: false, isOwner: false}),
      )
      expect(mockListener).toBeUndefined()
      expect(mockTrace.at(-1)).toEqual(['cleanup'])
      expect(mockPost.mock.calls.at(-1)?.[0].enabled).toBe(false)
      await tree.unmountAsync()
    }
    await run(FeedSection)
  },
)

it.each([true, false])(
  'retains the error view and back/home navigation (%s)',
  async canBack => {
    i18n.activate('en')
    mockCanBack = canBack
    const run = async (Screen: typeof ErrorScreen) => {
      mockTrace.length = 0
      const tree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Screen error={<MockText>error</MockText>} />
        </I18nProvider>,
      )
      await fireEventAsync.press(tree.getByLabelText('Go back'))
      expect(mockTrace).toEqual(
        canBack
          ? [['back']]
          : [
              ['home', mockNavState, 'navigate'],
              ['dispatch', mockHomeAction],
            ],
      )
      await tree.unmountAsync()
    }
    await run(ErrorScreen)
  },
)
