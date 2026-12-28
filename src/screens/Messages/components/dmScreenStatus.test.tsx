import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {getMain, XrpcResponseError} from '@atproto/lex'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {MOD_PROXY_SERVICE} from '#/lib/constants'
import {messages as en} from '#/locale/locales/en/messages'
import {
  type ConvoItem,
  ConvoItemError,
} from '#/state/messages/convo/ConvoStateTypes'
import {type DialogControlProps} from '#/components/Dialog'
import {parseConvoView} from '#/components/dms/util'
import {chat, tools} from '#/lexicons'
import {ChatDisabled} from './ChatDisabled'
import {ChatEnded} from './ChatEnded'
import {ChatLocked} from './ChatLocked'
import {MessageListError} from './MessageListError'

const date = '2026-01-01T12:00:00Z' as const
const owner = {
  did: 'did:plc:owner' as const,
  handle: 'owner.test' as const,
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
    role: 'member' as const,
  },
}
const makeConvo = (override: boolean) => {
  const convo = parseConvoView(
    {
      id: 'c',
      rev: 'r',
      muted: false,
      unreadCount: 0,
      members: [owner, member],
      kind: {
        $type: 'chat.bsky.convo.defs#groupConvo',
        name: 'Group',
        createdAt: date,
        lockStatus: 'locked',
        memberCount: 2,
        memberLimit: 10,
        lockStatusModerationOverride: override,
      },
    },
    member.did,
  )
  if (!convo || convo.kind !== 'group') throw Error('fixture')
  return convo
}
let mockAccount: typeof owner | typeof member | undefined = member
const mockTheme = {
  atoms: {
    text: {color: '#000'},
    text_contrast_high: {color: '#111'},
    text_contrast_medium: {color: '#777'},
    bg_contrast_50: {backgroundColor: '#ccc'},
  },
  palette: {negative_400: '#900', negative_500: '#b00'},
}
const mockEvents: unknown[] = []
const mockOpen = jest.fn(() => mockEvents.push(['open']))
const mockClose = jest.fn(() => mockEvents.push(['close']))
const mockControl: DialogControlProps = {
  id: 'control',
  ref: {current: null},
  open: mockOpen,
  close: mockClose,
}
const mockToast = jest.fn((...args: unknown[]) =>
  mockEvents.push(['toast', ...args]),
)
const mockLog = jest.fn((...args: unknown[]) =>
  mockEvents.push(['log', ...args]),
)
let mockPending = false
let mockClientResult = () => Promise.resolve<unknown>(undefined)
const mockClientCall = jest.fn(function (this: unknown, ...args: unknown[]) {
  mockEvents.push(['call', this, ...args])
  return mockClientResult()
})
const mockClient = {call: mockClientCall}
type AppealOptions = {
  mutationFn: () => Promise<void>
  onError: (e: unknown) => void
  onSuccess: () => void
}
const mockAppealOptions = jest.fn((_options: AppealOptions) => {})
const mockMutate = jest.fn(() => mockEvents.push(['mutate']))
type InputProps = {
  value: string
  onChangeText: (text: string) => void
  label: string
  placeholder: string
  numberOfLines: number
  autoFocus: boolean
  multiline: boolean
  maxLength: number
}
const mockInput = jest.fn((_props: InputProps) => {})
type LeaveOptions = {onSuccess: () => void; onError: (e: unknown) => void}
const mockLeaveOptions = jest.fn((_id: string, _options: LeaveOptions) => {})
const mockLockOptions = jest.fn((_id: string, _options: LeaveOptions) => {})
const mockLeave = jest.fn(() => mockEvents.push(['leave']))
const mockLock = jest.fn((params: unknown) => mockEvents.push(['lock', params]))
const mockState = {routeNames: ['Messages']}
const mockAction = {type: 'REPLACE'}
const mockNavigation = {
  getState: () => mockState,
  dispatch: (action: unknown) => mockEvents.push(['dispatch', action]),
}
const mockNavAction = jest.fn(
  (_params: unknown, _state: unknown, _mode: string) => mockAction,
)
const mockLeavePrompt = jest.fn(
  (_props: {
    control: DialogControlProps
    groupName: string
    onConfirm: () => void
  }) => {},
)
type StaticEvent = {preventDefault: () => void}
type InlineProps = PropsWithChildren<{
  label: string
  to: string
  onPress: (e: StaticEvent) => boolean
}>
const mockInline = jest.fn((_props: InlineProps) => {})
jest.mock('#/alf', () => ({
  atoms: {},
  platform: ({default: value}: {default: unknown}) => value,
  useTheme: () => mockTheme,
  useBreakpoints: () => ({gtMobile: true}),
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockLog(...args), warn: jest.fn()},
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
  useFirstPartyProxyClient: () => mockClient,
}))
jest.mock('@tanstack/react-query', () => ({
  useMutation: (options: AppealOptions) => {
    mockAppealOptions(options)
    return {mutate: mockMutate, isPending: mockPending}
  },
}))
jest.mock('#/state/queries/messages/leaveConversation', () => ({
  useLeaveConvo: (id: string, options: LeaveOptions) => {
    mockLeaveOptions(id, options)
    return {mutate: mockLeave}
  },
}))
jest.mock('#/state/queries/messages/lockConversation', () => ({
  useLockConvo: (id: string, options: LeaveOptions) => {
    mockLockOptions(id, options)
    return {mutate: mockLock}
  },
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/lib/routes/NavigationActions', () => ({
  getMessagesNavigationAction: (...args: Parameters<typeof mockNavAction>) =>
    mockNavAction(...args),
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/components/Prompt', () => ({usePromptControl: () => mockControl}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  useDialogContext: () => mockControl,
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Handle: () => null,
  Close: () => null,
  ScrollableInner: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
  Input: (props: InputProps) => {
    mockInput(props)
    return null
  },
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    testID,
    onPress,
    children,
  }: PropsWithChildren<{
    label: string
    testID?: string
    onPress: () => void
  }>) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint=""
      testID={testID}
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonText: MockText,
  ButtonIcon: () => <MockText>pending</MockText>,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/screens/Messages/ConversationSettings/prompts', () => ({
  LeaveChatPrompt: (props: {
    control: DialogControlProps
    groupName: string
    onConfirm: () => void
  }) => {
    mockLeavePrompt(props)
    return <MockText>leave-prompt</MockText>
  },
}))
jest.mock('#/components/Link', () => ({
  createStaticClick: (callback: () => void) => ({
    to: '#',
    onPress: (event: StaticEvent) => {
      event.preventDefault()
      callback()
      return false
    },
  }),
  InlineLinkText: (props: InlineProps) => {
    mockInline(props)
    return <MockText>{props.children}</MockText>
  },
}))
const local = setupI18n({locale: 'en', messages: {en}})
const wrap = (children: React.ReactNode) => (
  <I18nProvider i18n={local}>{children}</I18nProvider>
)
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockAccount = member
  mockPending = false
  mockClientResult = () => Promise.resolve(undefined)
})

it('keeps disabled appeal text and exact native call payload, receiver, settlement and success/error order', async () => {
  const r = await renderAsync(wrap(<ChatDisabled />))
  expect(r.getByText('Your chats have been disabled')).toBeTruthy()
  fireEvent.press(r.getByTestId('appealDisabledChatBtn'))
  expect(mockEvents).toEqual([['open']])
  expect(mockInput.mock.calls.at(-1)![0]).toMatchObject({
    value: '',
    maxLength: 300,
    numberOfLines: 3,
    autoFocus: true,
    multiline: true,
  })
  act(() => mockInput.mock.calls.at(-1)![0].onChangeText('Appeal details'))
  expect(mockInput.mock.calls.at(-1)![0].value).toBe('Appeal details')
  fireEvent.press(r.getByTestId('submitBtn'))
  expect(mockEvents.at(-1)).toEqual(['mutate'])
  const options = mockAppealOptions.mock.calls.at(-1)![0]
  await expect(options.mutationFn()).resolves.toBeUndefined()
  expect(mockClientCall.mock.contexts[0]).toBe(mockClient)
  expect(mockClientCall).toHaveBeenLastCalledWith(
    tools.ozone.inbox.appealActionedSubject,
    {
      subject: {$type: 'com.atproto.admin.defs#repoRef', did: member.did},
      reason: 'Appeal details',
    },
    {service: MOD_PROXY_SERVICE},
  )
  const reason = Object.freeze({code: 'failure'})
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- test raw client rejection identity
  mockClientResult = () => Promise.reject(reason)
  await expect(options.mutationFn()).rejects.toBe(reason)
  mockClientResult = () => {
    // oxlint-disable-next-line typescript/only-throw-error -- deliberate raw JavaScript client throw for rejection parity
    throw reason
  }
  await expect(options.mutationFn()).rejects.toBe(reason)
  act(() => options.onError(reason))
  expect(mockEvents.slice(-2)).toEqual([
    ['log', 'Failed to submit chat appeal', {message: reason}],
    ['toast', 'Failed to submit appeal, please try again.', {type: 'error'}],
  ])
  expect(mockLog.mock.calls.at(-1)![1]).toHaveProperty('message', reason)
  act(() => options.onSuccess())
  expect(mockEvents.slice(-2)).toEqual([
    ['close'],
    ['toast', 'Appeal submitted'],
  ])
  fireEvent.press(r.getByTestId('backBtn'))
  expect(mockEvents.at(-1)).toEqual(['close'])
  await r.unmountAsync()
  mockAccount = undefined
  mockPending = true
  const missing = await renderAsync(wrap(<ChatDisabled shape="banner" />))
  expect(missing.getByText('pending')).toBeTruthy()
  await expect(
    mockAppealOptions.mock.calls.at(-1)![0].mutationFn(),
  ).rejects.toThrow('No current account, should be unreachable')
  await missing.unmountAsync()
})
it('preserves ended and locked footer owner/member and navigation/mutation/error policies', async () => {
  const convo = makeConvo(false)
  let r = await renderAsync(wrap(<ChatEnded convo={convo} />))
  expect(r.getByText('This chat has ended')).toBeTruthy()
  fireEvent.press(r.getByText('Leave chat'))
  expect(mockOpen).toHaveBeenCalled()
  expect(mockLeavePrompt.mock.calls.at(-1)![0]).toMatchObject({
    control: mockControl,
    groupName: 'Group',
    onConfirm: mockLeave,
  })
  act(() => mockLeavePrompt.mock.calls.at(-1)![0].onConfirm())
  const leave = mockLeaveOptions.mock.calls.at(-1)![1]
  act(() => leave.onSuccess())
  expect(mockNavAction).toHaveBeenLastCalledWith(
    {animation: 'pop'},
    mockState,
    'replace',
  )
  expect(mockEvents.at(-1)).toEqual(['dispatch', mockAction])
  const reason = new Error('leave failed')
  act(() => leave.onError(reason))
  expect(mockEvents.slice(-2)).toEqual([
    ['log', 'Failed to leave group chat', {message: reason}],
    ['toast', 'Failed to leave group chat', {type: 'error'}],
  ])
  await r.unmountAsync()
  mockAccount = owner
  r = await renderAsync(wrap(<ChatEnded convo={convo} />))
  expect(r.queryByText('Leave chat')).toBeNull()
  await r.unmountAsync()
  r = await renderAsync(wrap(<ChatLocked convo={convo} />))
  expect(r.getByText('This chat is locked')).toBeTruthy()
  expect(r.getByText('No one can send messages')).toBeTruthy()
  fireEvent.press(r.getByText('Unlock chat'))
  expect(mockLock).toHaveBeenCalledWith({lock: false})
  const lock = mockLockOptions.mock.calls.at(-1)![1]
  act(() => lock.onSuccess())
  expect(mockToast).toHaveBeenLastCalledWith('Group chat unlocked')
  const method = getMain(chat.bsky.convo.unlockConvo)
  const locked = new XrpcResponseError(
    method,
    new Response(JSON.stringify({error: 'ConvoLockedByModeration'}), {
      status: 400,
    }),
    {encoding: 'application/json', body: {error: 'ConvoLockedByModeration'}},
  )
  mockLog.mockClear()
  act(() => lock.onError(locked))
  expect(mockToast).toHaveBeenLastCalledWith(
    'This chat is locked by a moderation action',
    {type: 'error'},
  )
  expect(mockLog).not.toHaveBeenCalled()
  act(() => lock.onError(reason))
  expect(mockLog).toHaveBeenCalledWith('Failed to unlock group chat', {
    message: reason,
  })
  expect(mockToast).toHaveBeenLastCalledWith('Failed to unlock group chat', {
    type: 'error',
  })
  await r.unmountAsync()
  r = await renderAsync(wrap(<ChatLocked convo={makeConvo(true)} />))
  expect(
    r.getByText('This group is locked by a moderation action on the owner'),
  ).toBeTruthy()
  expect(r.queryByText('Unlock chat')).toBeNull()
  expect(r.queryByText('Leave chat')).toBeNull()
  await r.unmountAsync()
  mockAccount = member
  r = await renderAsync(wrap(<ChatLocked convo={makeConvo(true)} />))
  expect(r.getByText('Leave chat')).toBeTruthy()
  await r.unmountAsync()
})
it('preserves firehose and history error labels, static-click return and raw retry receiver', async () => {
  for (const [code, description, help, cta] of [
    [
      ConvoItemError.FirehoseFailed,
      'This chat was disconnected',
      'Press to attempt reconnection',
      'Reconnect',
    ],
    [
      ConvoItemError.HistoryFailed,
      'Failed to load past messages',
      'Press to retry',
      'Retry',
    ],
  ] as const) {
    const retry = jest.fn()
    const item: ConvoItem & {type: 'error'} = {
      key: 'error',
      type: 'error',
      code,
      retry,
    }
    const r = await renderAsync(wrap(<MessageListError item={item} />))
    expect(r.getByText(description, {exact: false})).toBeTruthy()
    expect(mockInline.mock.calls.at(-1)![0]).toMatchObject({
      label: help,
      to: '#',
      children: cta,
    })
    const e = {preventDefault: jest.fn()}
    expect(mockInline.mock.calls.at(-1)![0].onPress(e)).toBe(false)
    expect(e.preventDefault).toHaveBeenCalled()
    expect(retry.mock.contexts[0]).toBe(item)
    await r.unmountAsync()
  }
  const missing = await renderAsync(
    wrap(
      <MessageListError
        item={{key: 'x', type: 'error', code: ConvoItemError.HistoryFailed}}
      />,
    ),
  )
  expect(missing.queryByText('Retry')).toBeNull()
  await missing.unmountAsync()
})
