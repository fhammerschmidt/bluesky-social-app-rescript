import {
  createContext,
  createElement as mockCreateElement,
  type PropsWithChildren,
  type ReactNode,
  useContext as mockUseContext,
  useEffect as mockUseEffect,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {
  getMain,
  type Procedure,
  type Query,
  XrpcResponseError,
} from '@atproto/lex'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {chat} from '#/lexicons'
import {NewChat} from './NewChatDialog'
import {SendViaChatDialog} from './ShareViaChatDialog'
const mockEvents: unknown[] = []
const mockClose = jest.fn((_callback?: () => void) => {})
const mockControl: DialogControlProps = {
  id: 'chat',
  ref: {current: null},
  open: () => mockEvents.push(['open']),
  close: cb => {
    mockEvents.push(['close'])
    mockClose(cb)
  },
}
const mockNew = jest.fn((id: string) => mockEvents.push(['new', id]))
const mockSelect = jest.fn((id: string) => {
  mockEvents.push(['select', id])
})
const mockOnClose = jest.fn()
let mockGroupsDisabled = false
let mockChatDisabled = false
let mockEmailVerified = true
let mockFeatures = {
  GroupChatsDisable: 'group flag',
  enabled(flag: string) {
    mockEvents.push(['feature', this === mockFeatures, flag])
    return mockGroupsDisabled
  },
}
const mockFeatureContext = createContext(mockFeatures)
const mockEmail = jest.fn((_opts: {instructions: ReactNode[]}) => {})
const mockFlow = jest.fn(
  (_props: {
    onSelectChat: (did: string) => void
    onSelectGroupChat: (members: string[], name: string) => void
    onSelectExistingChat?: (id: string) => void
    startInGroupChat?: boolean
  }) => {},
)
const mockMount = jest.fn()
const mockLegacy = jest.fn(
  (_props: {
    onSelectChat: (
      selection: {kind: 'user'; did: string} | {kind: 'convo'; id: string},
    ) => void
  }) => {},
)
const mockOuter = jest.fn((_props: {onClose?: () => void}) => {})
type ResponseBody = {convo: {id: string; lastMessage?: unknown}}
type Options = {
  onSuccess: (data: ResponseBody) => void
  onError: (error: unknown) => void
}
const mockDirectOpts = jest.fn((_opts: Options) => {})
const mockGroupOpts = jest.fn((_opts: Options) => {})
jest.mock('#/alf', () => ({
  atoms: {},
  platform: (p: {default: unknown}) => p.default,
  useTheme: () => ({palette: {white: '#fff'}}),
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    features: mockUseContext(mockFeatureContext),
    metric: (...args: unknown[]) => mockEvents.push(['metric', ...args]),
  }),
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockEvents.push(['error', ...args])},
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/lib/hooks/useRequireEmailVerification', () => ({
  useRequireEmailVerification:
    () => (action: () => void, opts: Parameters<typeof mockEmail>[0]) => {
      mockEmail(opts)
      return () => {
        mockEvents.push(['email'])
        if (mockEmailVerified) action()
      }
    },
}))
jest.mock('#/state/queries/messages/getChatStatus', () => ({
  useChatActorStatusQuery: () => ({data: {chatDisabled: mockChatDisabled}}),
}))
jest.mock('#/state/queries/messages/getConvoForMembers', () => ({
  useGetConvoForMembers: (opts: Options) => {
    mockDirectOpts(opts)
    return {mutate: (dids: string[]) => mockEvents.push(['direct', dids])}
  },
}))
jest.mock('#/state/queries/messages/createGroupChat', () => ({
  useCreateGroupChat: (opts: Options) => {
    mockGroupOpts(opts)
    return {mutate: (params: unknown) => mockEvents.push(['group', params])}
  },
}))
jest.mock('#/components/Dialog', () => ({
  Outer: (props: PropsWithChildren<{onClose?: () => void}>) => {
    mockOuter(props)
    return mockCreateElement(MockView, null, props.children)
  },
  Handle: () => null,
}))
jest.mock('#/view/com/util/fab/FAB', () => {
  const mockComponent = ({
    testID,
    onPress,
    accessibilityLabel,
  }: {
    testID: string
    onPress: () => void
    accessibilityLabel: string
  }) => mockCreateElement(MockPressable, {testID, onPress, accessibilityLabel})
  return {FAB: mockComponent, make: mockComponent}
})
jest.mock('#/components/dms/InitiateChatFlow', () => ({
  InitiateChatFlow: (props: Parameters<typeof mockFlow>[0]) => {
    mockFlow(props)
    mockUseEffect(() => {
      mockMount()
    }, [])
    return mockCreateElement(MockText, null, 'group flow')
  },
}))
jest.mock('#/components/dialogs/SearchablePeopleList', () => ({
  SearchablePeopleList: (props: Parameters<typeof mockLegacy>[0]) => {
    mockLegacy(props)
    return mockCreateElement(MockText, null, 'legacy flow')
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(children: ReactNode) {
  return (
    <I18nProvider i18n={i18n}>
      <mockFeatureContext.Provider value={mockFeatures}>
        {children}
      </mockFeatureContext.Provider>
    </I18nProvider>
  )
}
function showNew(startInGroupChat = false) {
  return wrap(
    <NewChat
      control={mockControl}
      onNewChat={mockNew}
      startInGroupChat={startInGroupChat}
      onClose={mockOnClose}
    />,
  )
}
function showShare() {
  return wrap(
    <SendViaChatDialog control={mockControl} onSelectChat={mockSelect} />,
  )
}
function error(method: Procedure | Query, errorCode: string) {
  return new XrpcResponseError(
    method,
    new Response(JSON.stringify({error: errorCode}), {status: 400}),
    {encoding: 'application/json', body: {error: errorCode}},
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockGroupsDisabled = false
  mockChatDisabled = false
  mockEmailVerified = true
  i18n.activate('en')
  globalI18n.load({en, de})
  globalI18n.activate('en')
})

test('new chat honors feature, status and email guards, mode remount and deferred selected creation', async () => {
  const result = await renderAsync(showNew())
  expect(result.getByText('group flow')).toBeTruthy()
  expect(mockFlow.mock.lastCall?.[0]).toMatchObject({
    title: 'New chat',
    sortByMessageDeclaration: true,
    startInGroupChat: false,
  })
  expect(mockOuter.mock.lastCall?.[0].onClose).toBe(mockOnClose)
  expect(mockEvents).toContainEqual(['feature', true, 'group flag'])
  mockEmailVerified = false
  fireEvent.press(result.getByTestId('newChatFAB'))
  expect(mockEvents.at(-1)).toEqual(['email'])
  expect(mockEmail.mock.lastCall?.[0].instructions).toHaveLength(1)
  mockEmailVerified = true
  fireEvent.press(result.getByTestId('newChatFAB'))
  expect(mockEvents.slice(-2)).toEqual([['email'], ['open']])
  await result.rerenderAsync(showNew(true))
  expect(mockFlow.mock.lastCall?.[0]).toMatchObject({startInGroupChat: true})
  expect(mockMount).toHaveBeenCalledTimes(2)
  const flow = mockFlow.mock.lastCall?.[0]
  act(() => flow?.onSelectChat('did:plc:a'))
  expect(mockEvents.at(-1)).toEqual(['close'])
  mockClose.mock.lastCall?.[0]?.()
  expect(mockEvents.at(-1)).toEqual(['direct', ['did:plc:a']])
  act(() => flow?.onSelectGroupChat(['did:plc:a', 'did:plc:b'], 'Group'))
  mockClose.mock.lastCall?.[0]?.()
  expect(mockEvents.at(-1)).toEqual([
    'group',
    {members: ['did:plc:a', 'did:plc:b'], name: 'Group'},
  ])
  mockGroupsDisabled = true
  mockFeatures = {...mockFeatures}
  mockChatDisabled = true
  await result.rerenderAsync(showNew(false))
  expect(result.queryByTestId('newChatFAB')).toBeNull()
  expect(result.getByText('legacy flow')).toBeTruthy()
  const legacy = mockLegacy.mock.lastCall?.[0]
  act(() => legacy?.onSelectChat({kind: 'convo', id: 'existing'}))
  mockClose.mock.lastCall?.[0]?.()
  expect(mockEvents.at(-1)).toEqual(['new', 'existing'])
})

test('share dialog remounts group flow on close, legacy selection and exact success metric ordering', async () => {
  const result = await renderAsync(showShare())
  expect(mockFlow.mock.lastCall?.[0]).toMatchObject({
    title: 'Send post to...',
    showRecentConvos: true,
    sortByMessageDeclaration: true,
  })
  expect(mockMount).toHaveBeenCalledTimes(1)
  act(() => mockOuter.mock.lastCall?.[0].onClose?.())
  expect(mockMount).toHaveBeenCalledTimes(2)
  const flow = mockFlow.mock.lastCall?.[0]
  act(() => flow?.onSelectExistingChat?.('existing'))
  expect(mockEvents.at(-1)).toEqual(['close'])
  mockClose.mock.lastCall?.[0]?.()
  expect(mockEvents.at(-1)).toEqual(['select', 'existing'])
  const direct = mockDirectOpts.mock.lastCall?.[0]
  act(() => direct?.onSuccess({convo: {id: 'fresh'}}))
  expect(mockEvents.slice(-3)).toEqual([
    ['select', 'fresh'],
    ['metric', 'chat:create', {logContext: 'SendViaChatDialog'}],
    ['metric', 'chat:open', {logContext: 'SendViaChatDialog'}],
  ])
  act(() => direct?.onSuccess({convo: {id: 'old', lastMessage: {}}}))
  expect(mockEvents.slice(-2)).toEqual([
    ['select', 'old'],
    ['metric', 'chat:open', {logContext: 'SendViaChatDialog'}],
  ])
  const mutable = {convo: {id: 'changed', lastMessage: undefined as unknown}}
  mockSelect.mockImplementationOnce(id => {
    mockEvents.push(['select', id])
    mutable.convo.lastMessage = {}
  })
  act(() => direct?.onSuccess(mutable))
  expect(mockEvents.slice(-2)).toEqual([
    ['select', 'changed'],
    ['metric', 'chat:open', {logContext: 'SendViaChatDialog'}],
  ])
  act(() => mockGroupOpts.mock.lastCall?.[0].onSuccess({convo: {id: 'group'}}))
  expect(mockEvents.slice(-2)).toEqual([
    ['select', 'group'],
    ['metric', 'groupchat:create', {logContext: 'SendViaChatDialog'}],
  ])
  mockGroupsDisabled = true
  mockFeatures = {...mockFeatures}
  await result.rerenderAsync(showShare())
  expect(result.getByText('legacy flow')).toBeTruthy()
  act(() =>
    mockLegacy.mock.lastCall?.[0].onSelectChat({
      kind: 'user',
      did: 'did:plc:other',
    }),
  )
  mockClose.mock.lastCall?.[0]?.()
  expect(mockEvents.at(-1)).toEqual(['direct', ['did:plc:other']])
})

test('both dialog modes preserve method-specific SDK error mapping, exact raw safe logging and network precedence', async () => {
  const result = await renderAsync(showNew())
  const direct = getMain(chat.bsky.convo.getConvoForMembers)
  const group = getMain(chat.bsky.group.createGroup)
  const directCases = [
    ['AccountSuspended', 'Suspended accounts cannot participate in chat.'],
    ['BlockedActor', 'This user has blocked you and cannot be messaged.'],
    ['MessagesDisabled', 'This user has disabled chat and cannot be messaged.'],
    ['NotFollowedBySender', 'Chat recipient is not followed by the sender.'],
    ['RecipientNotFound', 'Unable to find the selected recipient.'],
  ] as const
  const groupCases = [
    [
      'AccountSuspended',
      'Suspended accounts cannot participate in a group chat.',
    ],
    [
      'BlockedActor',
      'One of the selected recipients has blocked you and cannot be messaged.',
    ],
    ['NewAccountCannotCreateGroup', 'You cannot create a group chat yet.'],
    [
      'NotFollowedBySender',
      'A selected recipient is not followed by the sender.',
    ],
    ['RecipientNotFound', 'Unable to find a selected recipient.'],
    [
      'UserForbidsGroups',
      'One of the selected recipients does not allow group chats.',
    ],
  ] as const
  for (const mode of ['new', 'share'] as const) {
    if (mode === 'share') await result.rerenderAsync(showShare())
    for (const [code, expected] of directCases) {
      const e = error(direct, code)
      act(() => mockDirectOpts.mock.lastCall?.[0].onError(e))
      expect(mockEvents.slice(-2)).toEqual([
        [
          'error',
          mode === 'new'
            ? 'Failed to create chat'
            : 'Failed to share post to chat',
          {safeMessage: e},
        ],
        ['toast', expected, {type: 'error'}],
      ])
    }
    for (const [code, expected] of groupCases) {
      const e = error(group, code)
      act(() => mockGroupOpts.mock.lastCall?.[0].onError(e))
      expect(mockEvents.slice(-2)).toEqual([
        [
          'error',
          mode === 'new'
            ? 'Failed to create groupchat'
            : 'Failed to share post to group chat',
          {safeMessage: e},
        ],
        ['toast', expected, {type: 'error'}],
      ])
    }
    act(() =>
      mockDirectOpts.mock.lastCall?.[0].onError(
        error(group, 'AccountSuspended'),
      ),
    )
    expect(mockEvents.at(-1)).toEqual([
      'toast',
      'An issue occurred starting the chat, please try again.',
      {type: 'error'},
    ])
    act(() =>
      mockGroupOpts.mock.lastCall?.[0].onError(
        error(direct, 'RecipientNotFound'),
      ),
    )
    expect(mockEvents.at(-1)).toEqual([
      'toast',
      'An issue occurred starting the group chat, please try again.',
      {type: 'error'},
    ])
    const network = new Error('Network request failed')
    act(() => mockGroupOpts.mock.lastCall?.[0].onError(network))
    expect(mockEvents.at(-1)).toEqual([
      'toast',
      'A network error occurred. Please check your internet connection.',
      {type: 'error'},
    ])
  }
  act(() => {
    i18n.activate('de')
    globalI18n.activate('de')
  })
  await result.rerenderAsync(showShare())
  act(() =>
    mockDirectOpts.mock.lastCall?.[0].onError(
      new Error('Network request failed'),
    ),
  )
  expect(mockEvents.at(-1)).not.toEqual([
    'toast',
    'A network error occurred. Please check your internet connection.',
    {type: 'error'},
  ])
})
