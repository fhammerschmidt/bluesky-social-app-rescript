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
import {type ConvoWithDetails, parseConvoView} from '#/components/dms/util'
import type * as bsky from '#/types/bsky'
import {SearchablePeopleList} from './SearchablePeopleList'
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
  isPlaceholderData?: boolean
  groups?: ConvoWithDetails[]
  isLoadingGroups?: boolean
  autocomplete?: Profile[]
  fetching: boolean
  error: boolean
  follows?: {pages: Array<{follows: Profile[]}>}
}
const initial: Input = {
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
const mockSelect = jest.fn(
  (_selection: {kind: 'user'; did: string} | {kind: 'convo'; id: string}) => {},
)
const mockConvosQuery = jest.fn((_params: unknown) => {})
const mockGroupSearch = jest.fn((_params: unknown) => {})
const mockQuery = jest.fn(
  (_text: string, _maintain: boolean, _limit: number) => {},
)
const mockScrollToOffset = jest.fn((_params: unknown) => {})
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
    webInnerContentContainerStyle?: unknown
    scrollIndicatorInsets?: {top: number}
  }) => {},
)
let mockWeb = false
const mockTheme = {
  atoms: {
    bg: {backgroundColor: '#fff'},
    bg_contrast_25: {backgroundColor: '#eee'},
    text: {color: '#000'},
    text_contrast_medium: {color: '#999'},
    border_contrast_low: {borderColor: '#bbb'},
    text_contrast_high: {color: '#111'},
    text_contrast_low: {color: '#bbb'},
  },
  palette: {
    contrast_50: '#eee',
    contrast_1000: '#000',
    negative_400: '#d00',
    contrast_300: '#ccc',
    contrast_500: '#aaa',
    primary_500: '#0af',
  },
  name: 'light',
  scheme: 'light',
}
jest.mock('#/alf', () => ({
  atoms: {rounded_md: {borderRadius: 8}, pt_xs: {paddingTop: 4}},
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
jest.mock('#/state/queries/ActorAutocomplete', () => ({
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
jest.mock('#/components/dms/useGroupChatSearch', () => ({
  useGroupChatSearch: (params: unknown) => {
    mockGroupSearch(params)
    const {groups, isLoadingGroups} = mockUseContext(mockContext)
    return {groups: groups ?? [], isLoading: !!isLoadingGroups}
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
      props.data.map((item, index) =>
        mockCreateElement(
          MockView,
          {key: `${item.key}:${index}`},
          props.renderItem({item}),
        ),
      ),
    )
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
jest.mock('#/components/Error', () => {
  const mockComponentAlias = ({message}: {message: string}) =>
    mockCreateElement(MockText, null, message)
  return {Error: mockComponentAlias, make: mockComponentAlias}
})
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
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(
  input: Input,
  props: Partial<Parameters<typeof SearchablePeopleList>[0]> = {},
) {
  const common = {
    title: 'Pick someone',
    showRecentConvos:
      'showRecentConvos' in props ? props.showRecentConvos : true,
    sortByMessageDeclaration:
      'sortByMessageDeclaration' in props
        ? props.sortByMessageDeclaration
        : true,
  }
  const list = props.renderProfileCard ? (
    <SearchablePeopleList
      {...common}
      renderProfileCard={props.renderProfileCard}
    />
  ) : (
    <SearchablePeopleList
      {...common}
      onSelectChat={props.onSelectChat ?? mockSelect}
    />
  )
  return (
    <I18nProvider i18n={i18n}>
      <mockContext.Provider value={input}>{list}</mockContext.Provider>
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
const follows = {pages: [{follows: [alice, bob, blocked, bob]}]}

test('legacy recent and search order preserve duplicate follows and the one-argument comparator', async () => {
  const result = await renderAsync(wrap({...initial, follows}))
  expect(
    result.UNSAFE_getAllByType(MockView).map(view => view.props.style),
  ).not.toContainEqual({BS_PRIVATE_NESTED_SOME_NONE: 0})
  expect(keys()).toEqual(Array.from({length: 10}, (_, i) => String(i)))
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
  const expected = [bob, blocked, bob].sort(profile =>
    profile.associated.chat.allowIncoming === 'all' ? -1 : 1,
  )
  expect(keys()).toEqual(['dm', 'g', ...expected.map(profile => profile.did)])
  expect(items()[0].convo?.primaryMember).toBe(alice)
  fireEvent.press(result.getByLabelText('Select chat "Alice"'))
  expect(mockSelect).toHaveBeenLastCalledWith({kind: 'convo', id: 'dm'})
  expect(result.getByText('2 members')).toBeTruthy()
  fireEvent.changeText(result.getByPlaceholderText('Search'), 'b')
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
  const ordered = [blocked, alice, bob, alice].sort(profile =>
    profile.associated.chat.allowIncoming === 'all' ? -1 : 1,
  )
  expect(keys()).toEqual(['g', ...ordered.map(profile => profile.did)])
  expect(items()[1].profile).toBe(ordered[0])
  fireEvent.press(result.getByLabelText('Start chat with Bob'))
  expect(mockSelect).toHaveBeenLastCalledWith({kind: 'user', did: bob.did})
  expect(
    result.getByText("\u202A@blocked.test\u202C can't be messaged"),
  ).toBeTruthy()
  await result.rerenderAsync(wrap({...initial, autocomplete: [mockViewer]}))
  expect(result.getByText('No results')).toBeTruthy()
  await result.rerenderAsync(wrap({...initial, error: true}))
  expect(
    result.getByText("We're having network issues, try again"),
  ).toBeTruthy()
})

test('custom render path preserves original item and profile identity, rejects existing chat rendering, and defers group search', async () => {
  const renderProfileCard = jest.fn((item: {key: string; profile: Profile}) =>
    mockCreateElement(MockText, null, `custom:${item.profile.handle}`),
  )
  const props = {
    renderProfileCard,
    onSelectChat: undefined,
    showRecentConvos: true,
  }
  const result = await renderAsync(
    wrap(
      {
        ...initial,
        follows,
        convos: {pages: [{convos: [direct.view, convo.view]}]},
      },
      props,
    ),
  )
  expect(mockGroupSearch.mock.lastCall?.[0]).toMatchObject({enabled: false})
  expect(result.queryByLabelText('Select chat "Alice"')).toBeNull()
  expect(result.queryByLabelText('Select chat "Group"')).toBeNull()
  expect(result.getAllByText('custom:bob.test')).toHaveLength(2)
  const passed = renderProfileCard.mock.calls[0][0]
  expect(items()).toContain(passed)
  expect(passed.profile).toBe(bob)
  fireEvent.changeText(result.getByPlaceholderText('Search'), 'a')
  expect(mockScrollToOffset).toHaveBeenLastCalledWith({
    offset: 0,
    animated: false,
  })
  await result.rerenderAsync(wrap({...initial, autocomplete: [alice]}, props))
  expect(result.getByText('custom:alice.test')).toBeTruthy()
  expect(renderProfileCard.mock.lastCall?.[0]).toBe(items()[0])
  expect(mockSelect).not.toHaveBeenCalled()
})

test('web search input, escape and close, disabled sorting and German messages', async () => {
  mockWeb = true
  const result = await renderAsync(
    wrap(
      {...initial, follows},
      {showRecentConvos: undefined, sortByMessageDeclaration: undefined},
    ),
  )
  expect(
    result.UNSAFE_getAllByType(MockView).map(view => view.props.style),
  ).toContainEqual([{paddingTop: 4}])
  await act(async () => {
    await new Promise<void>(resolve => setImmediate(resolve))
  })
  expect(keys()).toEqual([alice.did, bob.did, blocked.did, bob.did])
  expect(mockConvosQuery.mock.lastCall?.[0]).toEqual({
    enabled: undefined,
    status: 'accepted',
    lockStatus: 'unlocked',
  })
  expect(result.getByLabelText('Close')).toBeTruthy()
  fireEvent(result.getByPlaceholderText('Search'), 'keyPress', {
    nativeEvent: {key: 'Escape'},
  })
  expect(mockClose).toHaveBeenCalledTimes(1)
  fireEvent.press(result.getByLabelText('Close'))
  expect(mockClose).toHaveBeenCalledTimes(2)
  act(() => {
    i18n.activate('de')
    globalI18n.activate('de')
  })
  expect(result.queryByPlaceholderText('Search')).toBeNull()
})
