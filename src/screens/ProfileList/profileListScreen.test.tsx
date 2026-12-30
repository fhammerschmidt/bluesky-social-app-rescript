import {
  type PropsWithChildren,
  useImperativeHandle as mockUseImperativeHandle,
} from 'react'
import {
  Pressable as MockPressable,
  type StyleProp,
  Text as MockText,
  View as MockView,
  type ViewStyle,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ProfileListScreen} from './ProfileListScreen'

type Props = Parameters<typeof ProfileListScreen>[0]
type Section = {scrollToTop: () => void}
type PagerChildProps = {
  headerHeight: number
  scrollElRef: object
  isFocused: boolean
}
type PagerProps = {
  items: string[]
  isHeaderReady: boolean
  renderHeader: () => React.ReactNode
  onCurrentPageSelected: (index: number) => void
  children: ((p: PagerChildProps) => React.ReactNode)[]
}
type SectionProps = {
  ref?: React.Ref<Section>
  headerHeight: number
  scrollElRef: object
  onPressAddUser: () => void
  isFocused?: boolean
  isOwner?: boolean
  feed?: string
  list?: object
}
type HeaderProps = {rkey: string; list: object; preferences: object}
type DialogProps = {control: object; list: object; onChange: () => void}
type CenterProps = PropsWithChildren<{
  onLayout: (evt: {nativeEvent: {layout: {height: number}}}) => void
  style: unknown
}>
const mockResolve = jest.fn((_uri: string) => {})
const mockListQuery = jest.fn((_uri: string | undefined) => {})
const mockTitle = jest.fn((_title: string) => {})
const mockHeader = jest.fn((_p: HeaderProps) => {})
const mockAbout = jest.fn((_p: SectionProps) => {})
const mockFeed = jest.fn((_p: SectionProps) => {})
const mockPager = jest.fn((_p: PagerProps) => {})
const mockCenter = jest.fn((_p: CenterProps) => {})
const mockDialog = jest.fn((_p: DialogProps) => {})
const mockHider = jest.fn((_p: {modui: object; allowOverride: boolean}) => {})
const mockScrollFeed = jest.fn(() => {})
const mockScrollAbout = jest.fn(() => {})
const mockOpen = jest.fn(() => {})
const mockCompose = jest.fn((_p: object) => {})
const mockControl = {open: mockOpen}
const mockPagerRef = {current: {}}
const mockAnimatedRef = {current: {}}
const mockPrefs = {}
const mockModeration = {}
const mockModUI = {}
const mockClient = {}
const mockUi = jest.fn((_kind: string) => mockModUI)
const mockModerate = jest.fn((_list: object, _moderation: object) => ({
  ui: mockUi,
}))
const mockTruncate = jest.fn((_client: object, _key: unknown) =>
  Promise.resolve(),
)
const mockClean = jest.fn((_err: unknown) => 'cleaned')
const mockBaseList = {
  uri: 'at://did:plc:a/app.bsky.graph.list/list',
  creator: {did: 'did:plc:a', handle: 'owner.test'},
  name: 'Named list',
  purpose: 'app.bsky.graph.defs#curatelist',
}
let mockList: (typeof mockBaseList & {labels?: {val: string}[]}) | undefined
let mockResolved: {uri: string} | undefined
let mockResolveError: unknown
let mockListError: unknown
let mockHasPrefs = true
let mockHasModeration = true
let mockSelf = true
let mockWeb = false
let mockScreenFocused = true

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => ({
    atoms: {
      bg: {backgroundColor: 'bg'},
      border_contrast_low: {borderColor: 'low'},
    },
    palette: {white: '#fff'},
  }),
  native: (v: unknown) => (mockWeb ? undefined : v),
  platform: (p: {web: unknown; native: unknown}) =>
    mockWeb ? p.web : p.native,
}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('@react-navigation/native', () => ({
  useIsFocused: () => mockScreenFocused,
}))
jest.mock('@tanstack/react-query', () => ({
  useQueryClient: () => mockClient,
}))
jest.mock('react-native-reanimated', () => ({
  useAnimatedRef: () => mockAnimatedRef,
}))
jest.mock('#/state/queries/resolveUri', () => ({
  useResolveUriQuery: (uri: string) => {
    mockResolve(uri)
    return {data: mockResolved, error: mockResolveError}
  },
}))
jest.mock('#/state/queries/listQueries', () => ({
  useListQuery: (uri: string | undefined) => {
    mockListQuery(uri)
    return {data: mockList, error: mockListError}
  },
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: mockHasPrefs ? mockPrefs : undefined}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => (mockHasModeration ? mockModeration : null),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockSelf ? {did: 'did:plc:a'} : null}),
}))
jest.mock('#/lib/hooks/useOpenComposer', () => ({
  useOpenComposer: () => ({openComposer: mockCompose}),
}))
jest.mock('#/lib/hooks/useSetTitle', () => ({
  useSetTitle: (v: string) => mockTitle(v),
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (e: unknown) => mockClean(e),
}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateUserList: (list: object, options: object) =>
    mockModerate(list, options),
}))
jest.mock('#/state/queries/LegacyPostFeedQuery', () => ({
  RQKEY: (feed: string) => ['post-feed', feed, {}],
}))
jest.mock('#/state/queries/StructuredQueryKey', () => {
  const original = jest.requireMock<typeof import('#/state/queries/util')>(
    '#/state/queries/util',
  )
  return {
    ...jest.requireActual<typeof import('#/state/queries/StructuredQueryKey')>(
      '#/state/queries/StructuredQueryKey',
    ),
    truncateAndInvalidate: original.truncateAndInvalidate,
  }
})
jest.mock('#/state/queries/util', () => ({
  truncateAndInvalidate: (client: object, key: unknown) =>
    mockTruncate(client, key),
}))
jest.mock('#/components/Layout', () => ({
  Screen: ({children, testID}: PropsWithChildren<{testID: string}>) => (
    <MockView testID={testID}>{children}</MockView>
  ),
  Header: {
    Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
    BackButton: () => <MockText>back</MockText>,
    Content: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
    TitleText: ({children}: PropsWithChildren) => (
      <MockText>{children}</MockText>
    ),
    Slot: () => <MockText>slot</MockText>,
  },
  Content: ({
    children,
    contentContainerStyle,
  }: PropsWithChildren<{contentContainerStyle?: StyleProp<ViewStyle>}>) => (
    <MockView testID="content" style={contentContainerStyle}>
      {children}
    </MockView>
  ),
  Center: (p: CenterProps) => {
    mockCenter(p)
    return <MockView>{p.children}</MockView>
  },
}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockText>loader</MockText>,
}))
jest.mock('#/components/moderation/Hider', () => ({
  Outer: ({
    children,
    ...p
  }: PropsWithChildren<{modui: object; allowOverride: boolean}>) => {
    mockHider(p)
    return <MockView>{children}</MockView>
  },
  Mask: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Content: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
}))
jest.mock('#/screens/List/ListHiddenScreen', () => {
  const component = () => <MockText>mask</MockText>
  return {ListHiddenScreen: component, make: component}
})
jest.mock('#/screens/ProfileList/components/ProfileListHeader', () => {
  const component = (p: HeaderProps) => {
    'use no memo'
    mockHeader(p)
    return <MockText>header</MockText>
  }
  return {Header: component, make: component}
})
jest.mock('#/screens/ProfileList/components/ErrorScreen', () => {
  const component = ({error}: {error: React.ReactNode}) => (
    <MockText>{error}</MockText>
  )
  return {ErrorScreen: component, make: component}
})
jest.mock('#/screens/ProfileList/AboutSection', () => {
  const component = (p: SectionProps) => {
    'use no memo'
    mockAbout(p)
    mockUseImperativeHandle(p.ref, () => ({scrollToTop: mockScrollAbout}))
    return <MockText>about</MockText>
  }
  return {AboutSection: component, make: component}
})
jest.mock('#/screens/ProfileList/FeedSection', () => {
  const component = (p: SectionProps) => {
    'use no memo'
    mockFeed(p)
    mockUseImperativeHandle(p.ref, () => ({scrollToTop: mockScrollFeed}))
    return <MockText>feed</MockText>
  }
  return {FeedSection: component, make: component}
})
jest.mock('#/view/com/pager/PagerWithHeader', () => ({
  PagerWithHeader: (p: PagerProps) => {
    mockPager(p)
    return (
      <MockView>
        {p.renderHeader()}
        {p.children[0]({
          headerHeight: 65,
          scrollElRef: mockPagerRef,
          isFocused: true,
        })}
        {p.children[1]({
          headerHeight: 65,
          scrollElRef: mockPagerRef,
          isFocused: false,
        })}
      </MockView>
    )
  },
}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/components/dialogs/lists/ListAddRemoveUsersDialog', () => {
  const component = (p: DialogProps) => {
    'use no memo'
    mockDialog(p)
    return <MockText>dialog</MockText>
  }
  return {ListAddRemoveUsersDialog: component, make: component}
})
jest.mock('#/components/icons/SvgIconEditBig', () => ({
  EditBig_Stroke2_Corner2_Rounded: () => <MockText>edit</MockText>,
}))
jest.mock('#/view/com/util/fab/FAB', () => {
  const mockComponent = ({onPress}: {onPress: () => void}) => (
    <MockPressable testID="fab" onPress={onPress}>
      <MockText>fab</MockText>
    </MockPressable>
  )
  return {FAB: mockComponent, make: mockComponent}
})

const props = {
  route: {params: {name: 'owner.test', rkey: 'list'}},
} as unknown as Props
beforeAll(() => i18n.load({en, de}))
beforeEach(() => {
  jest.clearAllMocks()
  mockList = {...mockBaseList, labels: []}
  mockResolved = {uri: mockBaseList.uri}
  mockResolveError = undefined
  mockListError = undefined
  mockHasPrefs = true
  mockHasModeration = true
  mockSelf = true
  mockWeb = false
  mockScreenFocused = true
})
const render = (Screen: typeof ProfileListScreen) =>
  renderAsync(
    <I18nProvider i18n={i18n}>
      <Screen {...props} />
    </I18nProvider>,
  )

it.each(['resolve', 'list', 'loading'] as const)(
  'preserves %s error/loading precedence and actual URI construction',
  async mode => {
    i18n.activate('en')
    const err = new Error('test')
    mockResolveError = mode === 'resolve' ? err : undefined
    mockListError = mode === 'resolve' || mode === 'list' ? err : undefined
    if (mode === 'loading') {
      mockResolved = undefined
      mockList = undefined
      mockHasModeration = false
    }
    const run = async (Screen: typeof ProfileListScreen) => {
      jest.clearAllMocks()
      const tree = await render(Screen)
      expect(mockResolve).toHaveBeenCalledWith(
        'at://owner.test/app.bsky.graph.list/list',
      )
      expect(mockListQuery).toHaveBeenCalledWith(mockResolved?.uri)
      expect(mockModerate).not.toHaveBeenCalled()
      expect(mockClean.mock.calls).toEqual(mode === 'list' ? [[err]] : [])
      if (mode === 'loading') expect(tree.getByText('loader')).toBeTruthy()
      if (mode === 'list') expect(tree.getByText('cleaned')).toBeTruthy()
      if (mode === 'resolve')
        expect(tree.getByText(/unable to resolve this list/)).toBeTruthy()
      await tree.unmountAsync()
    }
    await run(ProfileListScreen)
  },
)

it.each([
  {
    web: false,
    purpose: 'app.bsky.graph.defs#curatelist',
    self: true,
    focused: true,
    labels: [],
  },
  {
    web: true,
    purpose: 'app.bsky.graph.defs#curatelist',
    self: false,
    focused: false,
    labels: undefined,
  },
  {
    web: false,
    purpose: 'app.bsky.graph.defs#modlist',
    self: true,
    focused: true,
    labels: [{val: '!hide'}],
  },
  {
    web: true,
    purpose: 'app.bsky.graph.defs#modlist',
    self: false,
    focused: true,
    labels: [],
  },
])(
  'preserves loaded tab/header/ownership/navigation state ($purpose $web $self)',
  async ({web, purpose, self, focused, labels}) => {
    i18n.activate(web ? 'de' : 'en')
    mockWeb = web
    mockSelf = self
    mockScreenFocused = focused
    mockList = {...mockBaseList, purpose, labels}
    const curate = purpose.endsWith('#curatelist')
    const run = async (Screen: typeof ProfileListScreen) => {
      jest.clearAllMocks()
      const tree = await render(Screen)
      expect(mockModerate).toHaveBeenCalledWith(mockList, mockModeration)
      expect(mockUi).toHaveBeenCalledWith('contentView')
      expect(mockHider.mock.calls.at(-1)?.[0]).toEqual({
        modui: mockModUI,
        allowOverride: self,
      })
      const hidden = labels === undefined || labels.some(l => l.val === '!hide')
      const title = mockTitle.mock.calls.at(-1)?.[0]
      expect(title === mockBaseList.name).toBe(!hidden)
      if (curate) {
        expect(mockPager.mock.calls.at(-1)?.[0].isHeaderReady).toBe(true)
        const feed = mockFeed.mock.calls.at(-1)?.[0]
        expect(feed?.feed).toBe('list|' + mockBaseList.uri)
        expect(feed?.isFocused).toBe(focused)
        expect(feed?.isOwner).toBe(self)
        expect(feed?.scrollElRef).toBe(mockPagerRef)
        const pager = mockPager.mock.calls.at(-1)?.[0]
        pager?.onCurrentPageSelected(0)
        pager?.onCurrentPageSelected(1)
        pager?.onCurrentPageSelected(2)
        expect(mockScrollFeed).toHaveBeenCalledTimes(1)
        expect(mockScrollAbout).toHaveBeenCalledTimes(1)
      } else {
        expect(mockPager).not.toHaveBeenCalled()
        expect(mockAbout).not.toHaveBeenCalled()
        const center = mockCenter.mock.calls.at(-1)?.[0]
        await act(async () => {
          center?.onLayout({nativeEvent: {layout: {height: 72}}})
          await Promise.resolve()
        })
      }
      const about = mockAbout.mock.calls.at(-1)?.[0]
      expect(about?.list).toBe(mockList)
      expect(about?.scrollElRef).toBe(curate ? mockPagerRef : mockAnimatedRef)
      expect(about?.headerHeight).toBe(curate ? 65 : web ? 0 : 72)
      expect(about?.onPressAddUser).toBe(mockOpen)
      await fireEventAsync.press(tree.getByTestId('fab'))
      expect(mockCompose).toHaveBeenCalledWith({logContext: 'Fab'})
      const dialog = mockDialog.mock.calls.at(-1)?.[0]
      expect(dialog?.control).toBe(mockControl)
      expect(dialog?.list).toBe(mockList)
      dialog?.onChange()
      expect(mockTruncate.mock.calls).toEqual(
        curate
          ? [[mockClient, ['post-feed', 'list|' + mockBaseList.uri, {}]]]
          : [],
      )
      const header = mockHeader.mock.calls.at(-1)?.[0]
      expect(header?.list).toBe(mockList)
      expect(header?.preferences).toBe(mockPrefs)
      await tree.unmountAsync()
    }
    await run(ProfileListScreen)
  },
)
