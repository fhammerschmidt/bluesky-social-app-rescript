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
import {parseConvoView} from '#/components/dms/util'
import type * as bsky from '#/types/bsky'
import {InitiateChatFlow} from './InitiateChatFlow'
import {type ConvoWithDetails} from './util'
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
  associated: {
    chat: {allowIncoming: 'none' as const, allowGroupInvites: 'all' as const},
  },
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
const direct = parseConvoView(
  {
    id: 'dm',
    rev: 'r',
    members: [mockViewer, alice],
    muted: false,
    unreadCount: 0,
    kind: {$type: 'chat.bsky.convo.defs#directConvo' as const},
  },
  mockViewer.did,
)
if (!direct || direct.kind !== 'direct') throw new Error('test direct')
type Input = {
  convos?: {pages: Array<{convos: Array<ConvoWithDetails['view']>}>}
  convoError?: boolean
  groupChatDisabled?: boolean
  canCreateGroups?: boolean
  groupMemberLimit?: number
  isPlaceholderData?: boolean
  groups?: ConvoWithDetails[]
  isLoadingGroups?: boolean
  autocomplete?: Profile[]
  fetching: boolean
  error: boolean
  follows?: {pages: Array<{follows: Profile[]}>}
}
const initial: Input = {
  groupMemberLimit: 5,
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
const mockAdd = jest.fn((_dids: string[], _name: string) => {})
const mockSelect = jest.fn((_did: string) => {})
const mockExisting = jest.fn((_id: string) => {})
const mockNewPrompt = jest.fn()
const mockPromptControl = {...mockControl, open: mockNewPrompt}
const mockConvosQuery = jest.fn((_params: unknown) => {})
const mockGroupSearch = jest.fn((_params: unknown) => {})
const mockNameInput = jest.fn(
  (_props: {
    value: string
    onChangeText: (value: string) => void
    onSubmitEditing?: () => void
  }) => {},
)
const mockQuery = jest.fn(
  (_text: string, _maintain: boolean, _limit: number) => {},
)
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
    maxSelections?: number
  }) => {},
)
type Item = {
  type: string
  key: string
  profile?: Profile
  message?: string
  convo?: ConvoWithDetails
}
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
    bg_contrast_25: {backgroundColor: '#eee'},
    text: {color: '#000'},
    text_contrast_medium: {color: '#999'},
    border_contrast_low: {borderColor: '#bbb'},
    text_contrast_high: {color: '#111'},
  },
  palette: {contrast_50: '#eee', contrast_1000: '#000', negative_400: '#d00'},
  scheme: 'light',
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
    const {autocomplete, fetching, error, isPlaceholderData} =
      mockUseContext(mockContext)
    return {
      data: autocomplete,
      isError: error,
      isFetching: fetching,
      isPlaceholderData: !!isPlaceholderData,
    }
  },
}))
jest.mock('#/state/queries/ProfileFollowsQueries', () => ({
  useProfileFollowsQuery: () => ({data: mockUseContext(mockContext).follows}),
}))
jest.mock('#/state/queries/messages/listConversations', () => ({
  useListConvosQuery: (params: unknown) => {
    mockConvosQuery(params)
    const {convos, convoError} = mockUseContext(mockContext)
    return {data: convos, isError: !!convoError}
  },
}))
jest.mock('#/state/queries/messages/getChatStatus', () => ({
  useChatActorStatusQuery: () => {
    const {canCreateGroups, groupMemberLimit} = mockUseContext(mockContext)
    return {data: {canCreateGroups, groupMemberLimit}}
  },
}))
jest.mock('#/ageAssurance', () => ({
  useAgeAssurance: () => ({
    flags: {groupChatDisabled: !!mockUseContext(mockContext).groupChatDisabled},
  }),
}))
jest.mock('./useGroupChatSearch', () => ({
  useGroupChatSearch: (params: unknown) => {
    mockGroupSearch(params)
    const {groups, isLoadingGroups} = mockUseContext(mockContext)
    return {groups: groups ?? [], isLoading: !!isLoadingGroups}
  },
}))
jest.mock('#/components/Dialog', () => ({
  useDialogContext: () => mockControl,
  useDialogControl: () => mockPromptControl,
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
  }: {
    children:
      | ReactNode
      | ((state: {
          pressed: boolean
          focused: boolean
          hovered: boolean
        }) => ReactNode)
    label: string
    onPress: () => void
    disabled?: boolean
  }) =>
    mockCreateElement(
      MockPressable,
      {accessibilityLabel: label, onPress, disabled},
      typeof children === 'function'
        ? children({pressed: false, focused: false, hovered: false})
        : children,
    ),
  ButtonIcon: () => null,
  ButtonText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Prompt', () => ({Basic: () => null}))
jest.mock('#/components/forms/TextField', () => ({
  Root: ({children}: PropsWithChildren) => children,
  Input: (props: Parameters<typeof mockNameInput>[0]) => {
    mockNameInput(props)
    return mockCreateElement(MockText, null, props.value || 'group name empty')
  },
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Header: ({children}: PropsWithChildren) => children,
  Avatar: () => null,
  Name: ({profile}: {profile: Profile}) =>
    mockCreateElement(MockText, null, profile.displayName),
  Handle: ({profile}: {profile: Profile}) =>
    mockCreateElement(MockText, null, profile.handle),
}))
jest.mock('#/components/ProfileBadges', () => ({ProfileBadges: () => null}))
jest.mock('#/components/AvatarBubbles', () => {
  const component = () => null
  return {AvatarBubbles: component, make: component}
})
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
function wrap(
  input: Input,
  props: Partial<Parameters<typeof InitiateChatFlow>[0]> = {},
) {
  return (
    <I18nProvider i18n={i18n}>
      <mockContext.Provider value={input}>
        <InitiateChatFlow
          title="Start a chat"
          onSelectChat={mockSelect}
          onSelectGroupChat={mockAdd}
          onSelectExistingChat={mockExisting}
          showRecentConvos
          sortByMessageDeclaration
          {...props}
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
const keys = () => items().map(item => item.key)
const change = (text: string) =>
  act(() => mockSearch.mock.lastCall?.[0].onChangeText(text))
const select = (dids: string[]) =>
  act(() => mockToggle.mock.lastCall?.[0].onChange(dids))
const follows = {pages: [{follows: [alice, bob, blocked, bob]}]}

test('recent convos, duplicates, group search priority, pending and eligibility retain original order', async () => {
  const result = await renderAsync(wrap({...initial, follows}))
  expect(keys()).toEqual([
    'newGroupChat',
    'suggested',
    ...Array.from({length: 10}, (_, i) => String(i)),
  ])
  expect(mockConvosQuery.mock.lastCall?.[0]).toEqual({
    enabled: true,
    status: 'accepted',
    lockStatus: 'unlocked',
  })
  await result.rerenderAsync(
    wrap({
      ...initial,
      follows,
      convos: {pages: [{convos: [direct.view, convo.view, direct.view]}]},
    }),
  )
  expect(keys()).toEqual(['newGroupChat', 'suggested', 'dm', 'g', bob.did])
  expect(items()[2].convo?.primaryMember).toBe(alice)
  fireEvent.press(result.getByLabelText('Select chat "Alice"'))
  expect(mockExisting).toHaveBeenLastCalledWith('dm')
  change('b')
  expect(mockQuery.mock.lastCall).toEqual(['b', true, 12])
  expect(mockGroupSearch.mock.lastCall?.[0]).toMatchObject({
    searchText: 'b',
    enabled: true,
  })
  await result.rerenderAsync(
    wrap({...initial, follows, isLoadingGroups: true, autocomplete: [alice]}),
  )
  expect(keys()).toEqual(Array.from({length: 10}, (_, i) => String(i)))
  await result.rerenderAsync(
    wrap({
      ...initial,
      follows,
      groups: [convo],
      autocomplete: [blocked, mockViewer, alice, bob, alice],
    }),
  )
  expect(keys()).toEqual(['g', alice.did, bob.did, blocked.did])
  expect(items()[1].profile).toBe(alice)
  fireEvent.press(result.getByLabelText('Start chat with Bob'))
  expect(mockSelect).toHaveBeenLastCalledWith(bob.did)
  expect(
    result.getByText('\u202A@blocked.test\u202C can’t be messaged'),
  ).toBeTruthy()
  await result.rerenderAsync(wrap({...initial, autocomplete: [mockViewer]}))
  expect(result.getByText('No results')).toBeTruthy()
  await result.rerenderAsync(wrap({...initial, error: true}))
  expect(
    result.getByText('We’re having network issues, try again'),
  ).toBeTruthy()
  change('')
  await result.rerenderAsync(
    wrap({...initial, follows, convoError: true, groupChatDisabled: true}),
  )
  expect(keys()).toEqual(['suggested', alice.did, bob.did])
})

test('group creation restrictions, ordered raw member selection, grapheme length and back transitions', async () => {
  const input = {...initial, follows, canCreateGroups: false}
  const result = await renderAsync(wrap(input, {showRecentConvos: false}))
  fireEvent.press(result.getByLabelText('New group chat'))
  expect(mockNewPrompt).toHaveBeenCalledTimes(1)
  await result.rerenderAsync(
    wrap({...input, canCreateGroups: true}, {showRecentConvos: false}),
  )
  fireEvent.press(result.getByLabelText('New group chat'))
  expect(result.getByText('New group chat')).toBeTruthy()
  expect(mockToggle.mock.lastCall?.[0].maxSelections).toBe(4)
  select([bob.did, alice.did])
  expect(mockTabs.mock.lastCall?.[0].profiles).toEqual([bob, alice])
  expect(mockTabs.mock.lastCall?.[0].profiles[0]).toBe(bob)
  expect(mockSearch.mock.lastCall?.[0].value).toBe('')
  act(() => mockTabs.mock.lastCall?.[0].onRemove(bob.did))
  select([bob.did, alice.did])
  expect(mockToggle.mock.lastCall?.[0].values).toEqual([alice.did, bob.did])
  expect(mockTabs.mock.lastCall?.[0].profiles).toEqual([alice, bob])
  fireEvent.press(result.getByLabelText('Continue to group name'))
  expect(keys()).toEqual(['members', alice.did, bob.did])
  expect(mockNameInput.mock.lastCall?.[0].onSubmitEditing).toBeUndefined()
  const fifty = '👨‍👩‍👧‍👦'.repeat(50)
  act(() => mockNameInput.mock.lastCall?.[0].onChangeText(fifty + 'x'))
  expect(mockNameInput.mock.lastCall?.[0].onSubmitEditing).toBeUndefined()
  expect(result.getByText(/Group name is too long/)).toBeTruthy()
  act(() => mockNameInput.mock.lastCall?.[0].onChangeText(fifty))
  act(() => mockNameInput.mock.lastCall?.[0].onSubmitEditing?.())
  expect(mockAdd).toHaveBeenLastCalledWith([alice.did, bob.did], fifty)
  fireEvent.press(result.getByLabelText('Back'))
  expect(mockToggle.mock.lastCall?.[0].values).toEqual([alice.did, bob.did])
  fireEvent.press(result.getByLabelText('Back'))
  expect(mockToggle.mock.lastCall?.[0].values).toEqual([])
  expect(result.getByText('Start a chat')).toBeTruthy()
  fireEvent.press(result.getByLabelText('Back'))
  expect(mockClose).toHaveBeenCalledTimes(1)
})

test('web group entry, deferred focus, footer and raw escape, German translation', async () => {
  mockWeb = true
  const result = await renderAsync(
    wrap(
      {...initial, follows, groupMemberLimit: 0},
      {startInGroupChat: true, showRecentConvos: false},
    ),
  )
  await act(async () => {
    await new Promise<void>(resolve => setImmediate(resolve))
  })
  expect(mockFocus).toHaveBeenCalled()
  expect(mockToggle.mock.lastCall?.[0].maxSelections).toBeUndefined()
  expect(result.getByLabelText('Close')).toBeTruthy()
  expect(mockSearch.mock.lastCall?.[0].onEscape).toBe(mockClose)
  act(() =>
    mockFooter.mock.lastCall?.[0].onLayout({
      nativeEvent: {layout: {height: 74}},
    }),
  )
  expect(mockList.mock.lastCall?.[0].scrollIndicatorInsets?.bottom).toBe(74)
  select([alice.did])
  fireEvent.press(result.getByLabelText('Continue to group name'))
  act(() => mockNameInput.mock.lastCall?.[0].onChangeText('Test'))
  fireEvent.press(result.getByLabelText('Create group chat'))
  expect(mockAdd).toHaveBeenLastCalledWith([alice.did], 'Test')
  act(() => {
    i18n.activate('de')
    globalI18n.activate('de')
  })
  expect(result.queryByText('New group chat with:')).toBeNull()
})
