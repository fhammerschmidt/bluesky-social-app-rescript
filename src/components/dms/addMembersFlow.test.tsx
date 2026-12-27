import {
  createContext,
  createElement as mockCreateElement,
  type PropsWithChildren,
  type ReactNode,
  useContext as mockUseContext,
  useLayoutEffect as mockUseLayoutEffect,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {canBeAddedToGroup, parseConvoView} from '#/components/dms/util'
import type * as bsky from '#/types/bsky'
import {AddMembersFlow} from './AddMembersFlow'
type Profile = bsky.profile.AnyProfileView
const date = '2026-01-01T00:00:00.000Z'
const mockViewer = {
  did: 'did:plc:viewer' as const,
  handle: 'viewer.test' as const,
  kind: {
    $type: 'chat.bsky.actor.defs#groupConvoMember' as const,
    role: 'owner' as const,
  },
}
const member = {
  did: 'did:plc:member' as const,
  handle: 'member.test' as const,
  kind: {
    $type: 'chat.bsky.actor.defs#groupConvoMember' as const,
    role: 'standard' as const,
  },
  associated: {
    chat: {allowIncoming: 'all' as const, allowGroupInvites: 'all' as const},
  },
}
const alice = {
  did: 'did:plc:alice' as const,
  handle: 'alice.test' as const,
  displayName: 'Alice',
  associated: {
    chat: {allowIncoming: 'all' as const, allowGroupInvites: 'all' as const},
  },
}
const bob = {
  did: 'did:plc:bob' as const,
  handle: 'bob.test' as const,
  displayName: 'Bob',
  associated: {
    chat: {allowIncoming: 'all' as const, allowGroupInvites: 'all' as const},
  },
}
const blocked = {
  ...alice,
  did: 'did:plc:blocked' as const,
  handle: 'blocked.test' as const,
  displayName: 'Blocked',
  viewer: {blockedBy: true},
}
const mockOpts: ModerationOpts = {
  userDid: mockViewer.did,
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
function group(limit = 5) {
  const result = parseConvoView(
    {
      id: 'g',
      rev: 'r',
      members: [mockViewer, member],
      muted: false,
      unreadCount: 0,
      kind: {
        $type: 'chat.bsky.convo.defs#groupConvo',
        name: 'Group',
        createdAt: date,
        lockStatus: 'unlocked',
        memberCount: 2,
        memberLimit: limit,
        lockStatusModerationOverride: false,
      },
    },
    mockViewer.did,
  )
  if (result?.kind !== 'group') throw new Error('test group')
  return result
}
const convo = group()
type Input = {
  memberData?: Profile[]
  memberPending: boolean
  autocomplete?: Profile[]
  fetching: boolean
  error: boolean
  follows?: {pages: Array<{follows: Profile[]}>}
}
const initial: Input = {
  memberData: [mockViewer, member],
  memberPending: false,
  autocomplete: undefined,
  fetching: false,
  error: false,
  follows: undefined,
}
const mockContext = createContext<Input>(initial)
const mockClose = jest.fn()
const mockControl: DialogControlProps = {
  id: 'members',
  ref: {current: null},
  open: jest.fn(),
  close: mockClose,
}
const mockAdd = jest.fn((_dids: string[], _profiles: Profile[]) => {})
const mockQuery = jest.fn(
  (_text: string, _maintain: boolean, _limit: number) => {},
)
const mockMembersQuery = jest.fn((_params: unknown) => {})
const mockScrollToOffset = jest.fn((_params: unknown) => {})
const mockFocus = jest.fn()
const mockSearch = jest.fn(
  (_props: {
    value: string
    onChangeText: (text: string) => void
    onEscape: () => void
    inputRef: {current: unknown}
  }) => {},
)
const mockTabs = jest.fn(
  (_props: {profiles: Profile[]; onRemove: (did: string) => void}) => {},
)
const mockToggle = jest.fn(
  (_props: {
    values: string[]
    onChange: (dids: string[]) => void
    maxSelections: number
  }) => {},
)
type Item = {type: string; key: string; profile?: Profile; message?: string}
const mockList = jest.fn(
  (_props: {
    data: Item[]
    ref: {current: unknown}
    renderItem: (input: {item: Item}) => ReactNode
    ListHeaderComponent: ReactNode
    ListEmptyComponent?: ReactNode
    footer?: ReactNode
    webInnerContentContainerStyle?: unknown
    scrollIndicatorInsets?: {top: number; bottom: number}
  }) => {},
)
let mockWeb = false
const mockFooter = jest.fn(
  (_props: {
    onLayout: (event: {nativeEvent: {layout: {height: number}}}) => void
  }) => {},
)
const mockTheme = {
  atoms: {
    bg: {backgroundColor: '#fff'},
    border_contrast_low: {borderColor: '#bbb'},
    text_contrast_high: {color: '#111'},
  },
}
jest.mock('#/alf', () => ({
  atoms: {rounded_md: {borderRadius: 8}},
  platform: (p: {default: unknown}) => p.default,
  useTheme: () => mockTheme,
  web: (p: unknown) => (mockWeb ? p : undefined),
  native: (p: unknown) => (mockWeb ? undefined : p),
  android: (p: unknown) => (mockWeb ? undefined : p),
}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_NATIVE() {
    return !mockWeb
  },
  get IS_ANDROID() {
    return !mockWeb
  },
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockViewer}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockOpts,
}))
jest.mock('#/state/queries/actor-autocomplete', () => ({
  useActorAutocompleteQuery: (
    text: string,
    maintain: boolean,
    limit: number,
  ) => {
    mockQuery(text, maintain, limit)
    const {autocomplete, fetching, error} = mockUseContext(mockContext)
    return {data: autocomplete, isError: error, isFetching: fetching}
  },
}))
jest.mock('#/state/queries/ProfileFollowsQueries', () => ({
  useProfileFollowsQuery: () => ({data: mockUseContext(mockContext).follows}),
}))
jest.mock('#/state/queries/messages/listConvoMembers', () => ({
  useListConvoMembersQuery: (params: unknown) => {
    mockMembersQuery(params)
    const {memberData, memberPending} = mockUseContext(mockContext)
    return {data: memberData, isPending: memberPending}
  },
}))
jest.mock('#/components/Dialog', () => ({
  useDialogContext: () => mockControl,
  InnerFlatList: (props: Parameters<typeof mockList>[0]) => {
    mockList(props)
    mockUseLayoutEffect(() => {
      props.ref.current = {scrollToOffset: mockScrollToOffset}
      return () => {
        props.ref.current = null
      }
    }, [props.ref])
    return mockCreateElement(
      MockView,
      null,
      props.ListHeaderComponent,
      props.data.length === 0
        ? props.ListEmptyComponent
        : props.data.map(item =>
            mockCreateElement(
              MockView,
              {key: item.key},
              props.renderItem({item}),
            ),
          ),
      props.footer,
    )
  },
  FlatListFooter: (
    props: PropsWithChildren<Parameters<typeof mockFooter>[0]>,
  ) => {
    mockFooter(props)
    return props.children
  },
}))
jest.mock('#/components/forms/Toggle', () => ({
  Group: (props: PropsWithChildren<Parameters<typeof mockToggle>[0]>) => {
    mockToggle(props)
    return props.children
  },
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    children,
    disabled,
  }: PropsWithChildren<{
    label: string
    onPress: () => void
    disabled?: boolean
  }>) =>
    mockCreateElement(
      MockPressable,
      {accessibilityLabel: label, onPress, disabled},
      children,
    ),
  ButtonIcon: () => null,
  ButtonText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Loader', () => ({
  Loader: ({size}: {size: string}) =>
    mockCreateElement(MockText, null, `loading ${size}`),
}))
jest.mock('./components/UserSearchInput', () => ({
  UserSearchInput: (props: Parameters<typeof mockSearch>[0]) => {
    mockSearch(props)
    mockUseLayoutEffect(() => {
      props.inputRef.current = {focus: mockFocus}
      return () => {
        props.inputRef.current = null
      }
    }, [props.inputRef])
    return mockCreateElement(MockText, null, props.value || 'search empty')
  },
}))
jest.mock('./components/GroupChatProfileCard', () => ({
  GroupChatProfileCard: ({profile}: {profile: Profile}) =>
    mockCreateElement(MockText, null, profile.handle),
}))
jest.mock('./components/ProfileCardSkeleton', () => ({
  ProfileCardSkeleton: () => mockCreateElement(MockText, null, 'placeholder'),
}))
jest.mock('./components/UserLabel', () => ({
  UserLabel: ({message}: {message: string}) =>
    mockCreateElement(MockText, null, message),
}))
jest.mock('./components/EmptyMemberList', () => ({
  EmptyMemberList: ({message}: {message: string}) =>
    mockCreateElement(MockText, null, message),
}))
jest.mock('./ChatProfileTabs', () => ({
  ChatProfileTabs: (props: Parameters<typeof mockTabs>[0]) => {
    mockTabs(props)
    return mockCreateElement(
      MockView,
      null,
      props.profiles.map(profile =>
        mockCreateElement(
          MockText,
          {key: profile.did},
          `selected:${profile.handle}`,
        ),
      ),
    )
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(input: Input, chat = convo) {
  return (
    <I18nProvider i18n={i18n}>
      <mockContext.Provider value={input}>
        <AddMembersFlow
          convo={chat}
          title="Add people"
          onAddMembers={mockAdd}
        />
      </mockContext.Provider>
    </I18nProvider>
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockWeb = false
  i18n.activate('en')
  globalI18n.load({en, de})
  globalI18n.activate('en')
})

const items = () => mockList.mock.lastCall?.[0].data ?? []
const change = (text: string) =>
  act(() => mockSearch.mock.lastCall?.[0].onChangeText(text))
const select = (dids: string[]) =>
  act(() => mockToggle.mock.lastCall?.[0].onChange(dids))

test('loads members before filtering and preserves suggested placeholders, exact follows and search ordering', async () => {
  const result = await renderAsync(wrap({...initial, memberPending: true}))
  expect(items()).toEqual([])
  expect(result.getByText('loading xl')).toBeTruthy()
  await result.rerenderAsync(wrap(initial))
  expect(items().map(item => item.type)).toEqual([
    'label',
    ...Array.from({length: 10}, () => 'placeholder'),
  ])
  expect(result.getByText('Suggested')).toBeTruthy()
  const follows = {
    pages: [{follows: [member, alice, blocked]}, {follows: [bob]}],
  }
  await result.rerenderAsync(wrap({...initial, follows}))
  expect(items().map(item => item.key)).toEqual([
    'suggested',
    member.did,
    alice.did,
    bob.did,
  ])
  expect(mockMembersQuery.mock.lastCall?.[0]).toMatchObject({
    convoId: 'g',
    placeholderData: convo.members,
  })
  expect(mockToggle.mock.lastCall?.[0].maxSelections).toBe(3)
  change('a')
  expect(mockQuery.mock.lastCall).toEqual(['a', true, 12])
  expect(mockScrollToOffset).toHaveBeenLastCalledWith({
    offset: 0,
    animated: false,
  })
  const autocomplete = [mockViewer, member, alice, blocked, bob]
  await result.rerenderAsync(wrap({...initial, autocomplete, fetching: true}))
  // This is the original native one-argument comparator, including ties.
  const expected = [alice, blocked, bob].sort(profile =>
    canBeAddedToGroup(profile) ? -1 : 1,
  )
  expect(
    items()
      .slice(0, -1)
      .map(item => item.profile),
  ).toEqual(expected)
  expect(items().at(-1)).toEqual({type: 'loading', key: 'loading'})
  await result.rerenderAsync(
    wrap({...initial, autocomplete: [mockViewer, member]}),
  )
  expect(result.getByText('No results')).toBeTruthy()
  await result.rerenderAsync(wrap({...initial, error: true}))
  expect(
    result.getByText('We’re having network issues, try again'),
  ).toBeTruthy()
})

test('members selection retains raw object order, remove and add callbacks, remaining limit and escape identity', async () => {
  const input = {...initial, follows: {pages: [{follows: [alice, bob]}]}}
  const result = await renderAsync(wrap(input))
  select([bob.did, alice.did])
  expect(mockToggle.mock.lastCall?.[0].values).toEqual([bob.did, alice.did])
  expect(mockTabs.mock.lastCall?.[0].profiles).toEqual([bob, alice])
  expect(mockTabs.mock.lastCall?.[0].profiles[0]).toBe(bob)
  expect(mockSearch.mock.lastCall?.[0].value).toBe('')
  expect(result.getByText('selected:bob.test')).toBeTruthy()
  fireEvent.press(result.getByLabelText('Continue to group name'))
  expect(mockAdd).toHaveBeenCalledWith([bob.did, alice.did], [bob, alice])
  act(() => mockTabs.mock.lastCall?.[0].onRemove(bob.did))
  expect(mockToggle.mock.lastCall?.[0].values).toEqual([alice.did])
  select([bob.did, alice.did])
  expect(mockToggle.mock.lastCall?.[0].values).toEqual([alice.did, bob.did])
  expect(mockTabs.mock.lastCall?.[0].profiles).toEqual([alice, bob])
  expect(mockSearch.mock.lastCall?.[0].onEscape).toBe(mockClose)
  mockSearch.mock.lastCall?.[0].onEscape()
  expect(mockClose).toHaveBeenCalledTimes(1)
  await result.rerenderAsync(wrap(input, group(1)))
  expect(mockToggle.mock.lastCall?.[0].maxSelections).toBe(0)
  act(() => {
    i18n.activate('de')
    globalI18n.activate('de')
  })
  await result.rerenderAsync(wrap(input))
  expect(result.queryByText('Suggested')).toBeNull()
})

test('web add flow uses footer, deferred focus and exact scroll indicator height updates', async () => {
  mockWeb = true
  const result = await renderAsync(
    wrap({...initial, follows: {pages: [{follows: [alice, bob]}]}}),
  )
  await act(async () => {
    await new Promise<void>(resolve => setImmediate(resolve))
  })
  expect(mockFocus).toHaveBeenCalled()
  expect(result.getByLabelText('Close')).toBeTruthy()
  expect(result.getByLabelText('Back')).toBeTruthy()
  expect(result.getByText('Next')).toBeTruthy()
  expect(result.getByLabelText('Continue to group name').props).toMatchObject({
    accessibilityState: {disabled: true},
  })
  const header = result
    .UNSAFE_getAllByType(MockView)
    .find(view => typeof view.props.onLayout === 'function')
  expect(header).toBeDefined()
  fireEvent(header!, 'layout', {nativeEvent: {layout: {height: 120}}})
  act(() =>
    mockFooter.mock.lastCall?.[0].onLayout({
      nativeEvent: {layout: {height: 56}},
    }),
  )
  expect(mockList.mock.lastCall?.[0].scrollIndicatorInsets).toEqual({
    top: 120,
    bottom: 56,
  })
  select([alice.did])
  fireEvent.press(result.getByLabelText('Continue to group name'))
  expect(mockAdd).toHaveBeenCalledWith([alice.did], [alice])
  fireEvent.press(result.getByLabelText('Close'))
  expect(mockClose).toHaveBeenCalledTimes(1)
})
