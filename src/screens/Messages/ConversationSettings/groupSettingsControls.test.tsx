import {
  createElement as mockCreateElement,
  type PropsWithChildren,
  type ReactNode,
} from 'react'
import {
  Pressable as MockPressable,
  StyleSheet,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {getMain, XrpcResponseError} from '@atproto/lex'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {createSanitizedDisplayName} from '#/lib/moderation/createSanitizedDisplayName'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {parseConvoView} from '#/components/dms/util'
import {chat} from '#/lexicons'
import {AddMembersLink} from './AddMembersLink'
import {MembersAndRequests} from './MembersAndRequests'
import {
  EditNamePrompt,
  LeaveAndLockChatPrompt,
  LeaveChatPrompt,
  LockChatPrompt,
  RemoveMemberPrompt,
} from './prompts'
import {StatusBadge} from './StatusBadge'
import {SubtleHoverWrapper} from './SubtleHoverWrapper'
const date = '2026-01-01T00:00:00.000Z'
const owner = {
  did: 'did:plc:owner' as const,
  handle: 'owner.test' as const,
  displayName: 'Owner',
  kind: {
    $type: 'chat.bsky.actor.defs#groupConvoMember' as const,
    role: 'owner' as const,
  },
}
const alice = {
  did: 'did:plc:alice' as const,
  handle: 'alice.test' as const,
  displayName: 'Alice',
  kind: {
    $type: 'chat.bsky.actor.defs#groupConvoMember' as const,
    role: 'standard' as const,
  },
}
const bob = {
  did: 'did:plc:bob' as const,
  handle: 'bob.test' as const,
  displayName: 'Bob',
  kind: {
    $type: 'chat.bsky.actor.defs#groupConvoMember' as const,
    role: 'standard' as const,
  },
}
function group(count = 3) {
  const result = parseConvoView(
    {
      id: 'g',
      rev: 'r',
      members: [owner, alice, bob],
      muted: false,
      unreadCount: 0,
      kind: {
        $type: 'chat.bsky.convo.defs#groupConvo',
        name: 'Group',
        createdAt: date,
        lockStatus: 'unlocked',
        memberCount: count,
        memberLimit: 10,
        lockStatusModerationOverride: false,
      },
    },
    owner.did,
  )
  if (result?.kind !== 'group') throw new Error('test group')
  return result
}
const mockEvents: unknown[] = []
const mockCloseCallback = jest.fn((_callback?: () => void) => {})
const mockControl: DialogControlProps = {
  id: 'settings',
  ref: {current: null},
  open: () => {
    mockEvents.push(['open'])
  },
  close: callback => {
    mockEvents.push(['close'])
    mockCloseCallback(callback)
  },
}
const mockTheme = {
  atoms: {
    text: {color: '#111'},
    text_contrast_high: {color: '#222'},
    text_contrast_medium: {color: '#333'},
    bg_contrast_25: {backgroundColor: '#ddd'},
    bg_contrast_50: {backgroundColor: '#ccc'},
    bg_contrast_100: {backgroundColor: '#aaa'},
  },
  palette: {negative_400: '#a00'},
}
let mockHover = false
const mockIn = jest.fn()
const mockOut = jest.fn()
const mockSubtle = jest.fn((_props: unknown) => {})
const mockPrompt = jest.fn((_props: {onConfirm: () => void}) => {})
const mockField = jest.fn(
  (_props: {
    onSubmitEditing?: () => void
    onChangeText: (value: string) => void
    value: string
  }) => {},
)
const mockButton = jest.fn((_props: unknown) => {})
const mockAddFlow = jest.fn(
  (_props: {
    onAddMembers: (
      members: string[],
      profiles: chat.bsky.actor.defs.ProfileViewBasic[],
    ) => void
  }) => {},
)
type AddOptions = {
  onSuccess: (data: {
    addedMembers?: chat.bsky.actor.defs.ProfileViewBasic[]
  }) => void
  onError: (error: unknown) => void
}
const mockAddOptions = jest.fn((_id: string, _options: AddOptions) => {})
let mockPending = false
jest.mock('#/alf', () => ({
  atoms: {},
  platform: (p: {default: unknown}) => p.default,
  useTheme: () => mockTheme,
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/hooks/useInteractionState', () => ({
  useInteractionState: () => ({state: mockHover, onIn: mockIn, onOut: mockOut}),
}))
jest.mock('#/components/SubtleHover', () => ({
  SubtleHover: (props: unknown) => {
    mockSubtle(props)
    return null
  },
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => ({
    navigate: (...args: unknown[]) => mockEvents.push(['navigate', ...args]),
  }),
}))
jest.mock('#/components/Link', () => ({
  createStaticClick: (onPress: () => void) => ({onPress}),
  InlineLinkText: ({
    label,
    onPress,
    children,
  }: PropsWithChildren<{label: string; onPress: () => void}>) =>
    mockCreateElement(
      MockPressable,
      {accessibilityLabel: label, onPress},
      mockCreateElement(MockText, null, children),
    ),
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (...args: unknown[]) => mockEvents.push(['metric', ...args]),
  }),
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockEvents.push(['error', ...args])},
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/state/queries/messages/add-group-members', () => ({
  useAddGroupMembers: (id: string, options: AddOptions) => {
    mockAddOptions(id, options)
    return {
      isPending: mockPending,
      mutate: (params: unknown) => mockEvents.push(['add', params]),
    }
  },
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  Outer: ({children}: PropsWithChildren) => children,
  Handle: () => null,
}))
jest.mock('#/components/dms/AddMembersFlow', () => ({
  AddMembersFlow: (props: Parameters<typeof mockAddFlow>[0]) => {
    mockAddFlow(props)
    return null
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (props: {
    label: string
    disabled: boolean
    onPress: () => void
    children: (state: {interacting: boolean}) => ReactNode
  }) => {
    mockButton(props)
    return mockCreateElement(
      MockPressable,
      {
        accessibilityLabel: props.label,
        disabled: props.disabled,
        onPress: props.onPress,
      },
      props.children({interacting: false}),
    )
  },
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Prompt', () => ({
  Outer: ({children}: PropsWithChildren) => children,
  Content: ({children}: PropsWithChildren) => children,
  TitleText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
  Actions: ({children}: PropsWithChildren) => children,
  Action: ({
    cta,
    onPress,
    disabled,
  }: {
    cta: string
    onPress: () => void
    disabled: boolean
  }) =>
    mockCreateElement(MockPressable, {
      accessibilityLabel: cta,
      onPress,
      disabled,
    }),
  Cancel: () => null,
  Basic: (props: Parameters<typeof mockPrompt>[0]) => {
    mockPrompt(props)
    return null
  },
}))
jest.mock('#/components/forms/TextField', () => ({
  Root: ({children}: PropsWithChildren) => children,
  Input: (props: Parameters<typeof mockField>[0]) => {
    mockField(props)
    return null
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockHover = false
  mockPending = false
  i18n.activate('en')
  globalI18n.load({en, de})
  globalI18n.activate('en')
})

test('status badge retains trigger prop precedence and subtle hover event handlers', async () => {
  const press = jest.fn()
  const pressableProps = {
    accessibilityLabel: 'badge',
    accessibilityRole: 'button' as const,
    ref: {current: null},
    onPress: press,
    onFocus: jest.fn(),
    onBlur: jest.fn(),
    onPressIn: jest.fn(),
    onPressOut: jest.fn(),
    style: {paddingTop: 7},
  }
  const result = await renderAsync(
    wrap(
      <StatusBadge
        label="Admin"
        style={{paddingTop: 9}}
        pressableProps={pressableProps}
      />,
    ),
  )
  const badge = result.getByLabelText('badge')
  expect(StyleSheet.flatten(badge.props.style)).toMatchObject({paddingTop: 7})
  fireEvent.press(badge)
  expect(press).toHaveBeenCalledTimes(1)
  await result.rerenderAsync(wrap(<StatusBadge label="Admin" />))
  expect(result.getByText('Admin')).toBeTruthy()
  await result.rerenderAsync(
    wrap(
      <SubtleHoverWrapper>
        <MockText>child</MockText>
      </SubtleHoverWrapper>,
    ),
  )
  expect(mockSubtle.mock.lastCall?.[0]).toEqual({hover: false})
  expect(result.getByText('child')).toBeTruthy()
  const hoverView = result.UNSAFE_getByType(MockView)
  fireEvent(hoverView, 'pointerEnter')
  fireEvent(hoverView, 'pointerLeave')
  expect(mockIn).toHaveBeenCalledTimes(1)
  expect(mockOut).toHaveBeenCalledTimes(1)
  mockHover = true
  await result.rerenderAsync(
    wrap(
      <SubtleHoverWrapper>
        <MockText>changed</MockText>
      </SubtleHoverWrapper>,
    ),
  )
  expect(mockSubtle.mock.lastCall?.[0]).toEqual({hover: true})
})

test('members count and request link preserve owner policy, overflow and navigation', async () => {
  const render = (
    isOwner: boolean,
    requestCount: number,
    hasMoreRequests = false,
  ) =>
    wrap(
      <MembersAndRequests
        convo={group()}
        isOwner={isOwner}
        requestCount={requestCount}
        hasMoreRequests={hasMoreRequests}
      />,
    )
  const result = await renderAsync(render(true, 1))
  expect(result.getByText('3/10')).toBeTruthy()
  expect(result.getByText('1 request')).toBeTruthy()
  fireEvent.press(result.getByLabelText('View incoming group chat requests'))
  expect(mockEvents).toEqual([
    ['navigate', 'MessagesJoinRequests', {conversation: 'g'}],
  ])
  await result.rerenderAsync(render(true, 20, true))
  expect(result.getByText('20+ requests')).toBeTruthy()
  await result.rerenderAsync(render(false, 20, true))
  expect(
    result.queryByLabelText('View incoming group chat requests'),
  ).toBeNull()
  await result.rerenderAsync(render(true, 0))
  expect(
    result.queryByLabelText('View incoming group chat requests'),
  ).toBeNull()
  act(() => {
    i18n.activate('de')
    globalI18n.activate('de')
  })
  await result.rerenderAsync(render(true, 2))
  expect(result.queryByText('2 requests')).toBeNull()
})

test('member invite preserves deferred success reads, metric order, raw open and SDK error logging', async () => {
  const convo = group(5)
  const result = await renderAsync(wrap(<AddMembersLink convo={convo} />))
  expect(mockButton.mock.lastCall?.[0]).toMatchObject({
    onPress: mockControl.open,
    disabled: false,
  })
  fireEvent.press(result.getByLabelText('Add members'))
  expect(mockEvents).toEqual([['open']])
  mockAddFlow.mock.lastCall?.[0].onAddMembers(
    [alice.did, bob.did],
    [alice, bob],
  )
  expect(mockEvents.at(-1)).toEqual([
    'add',
    {members: [alice.did, bob.did], profiles: [alice, bob]},
  ])
  const options = mockAddOptions.mock.lastCall?.[1]
  const data: {addedMembers?: chat.bsky.actor.defs.ProfileViewBasic[]} = {
    addedMembers: [alice],
  }
  act(() => options?.onSuccess(data))
  expect(mockEvents.slice(-2)).toEqual([
    ['metric', 'groupchat:owner:inviteMember', {convoId: 'g'}],
    ['close'],
  ])
  data.addedMembers = [alice, bob]
  mockCloseCallback.mock.lastCall?.[0]?.()
  expect(mockEvents.at(-1)).toEqual([
    'toast',
    `${createSanitizedDisplayName(alice)} and ${createSanitizedDisplayName(bob)} added to chat`,
  ])
  act(() => options?.onSuccess({addedMembers: [alice, bob, owner]}))
  mockCloseCallback.mock.lastCall?.[0]?.()
  expect(mockEvents.at(-1)).toEqual([
    'toast',
    'Alice, Bob and 3 others added to chat',
  ])
  const error = new XrpcResponseError(
    getMain(chat.bsky.group.addMembers),
    new Response(JSON.stringify({error: 'MemberLimitReached'}), {status: 400}),
    {encoding: 'application/json', body: {error: 'MemberLimitReached'}},
  )
  act(() => options?.onError(error))
  expect(mockEvents.at(-2)).toEqual([
    'error',
    'Failed to add group chat members',
    {message: error},
  ])
  expect(mockEvents.at(-1)).toMatchObject([
    'toast',
    expect.any(String),
    {type: 'error'},
  ])
  act(() => {
    i18n.activate('de')
    globalI18n.activate('de')
  })
  await result.rerenderAsync(wrap(<AddMembersLink convo={{...convo}} />))
  const translated = i18n._.bind(i18n)
  const translatedOptions = mockAddOptions.mock.lastCall?.[1]
  act(() => translatedOptions?.onSuccess({addedMembers: [alice, bob, owner]}))
  mockCloseCallback.mock.lastCall?.[0]?.()
  expect(mockEvents.at(-1)).toEqual([
    'toast',
    translated('NGqTDN', {
      '0': createSanitizedDisplayName(alice),
      '1': createSanitizedDisplayName(bob),
      memberCount: 3,
    }),
  ])
  mockPending = true
  await result.rerenderAsync(wrap(<AddMembersLink convo={{...convo}} />))
  expect(mockButton.mock.lastCall?.[0]).toMatchObject({disabled: true})
})

test('group name prompt uses real grapheme limit and exact original confirm and change references', async () => {
  const onConfirm = jest.fn(),
    onChangeText = jest.fn()
  const render = (value: string) =>
    wrap(
      <EditNamePrompt
        control={mockControl}
        value={value}
        onConfirm={onConfirm}
        onChangeText={onChangeText}
      />,
    )
  const result = await renderAsync(render('👩‍👩‍👧‍👦'.repeat(50)))
  expect(mockField.mock.lastCall?.[0]).toMatchObject({
    onSubmitEditing: onConfirm,
    onChangeText,
  })
  fireEvent.press(result.getByLabelText('Save'))
  expect(onConfirm).toHaveBeenCalledTimes(1)
  await result.rerenderAsync(render('👩‍👩‍👧‍👦'.repeat(51)))
  expect(mockField.mock.lastCall?.[0]).toMatchObject({
    onSubmitEditing: undefined,
    onChangeText,
  })
  expect(
    result.getByText(
      'Group name is too long. The maximum number of characters is 50.',
    ),
  ).toBeTruthy()
  fireEvent.press(result.getByLabelText('Save'))
  expect(onConfirm).toHaveBeenCalledTimes(1)
})

test('lock, leave, permanent lock and remove prompts retain localized copy and confirm identity', async () => {
  const onConfirm = jest.fn()
  const result = await renderAsync(
    wrap(<LockChatPrompt control={mockControl} onConfirm={onConfirm} />),
  )
  expect(mockPrompt.mock.lastCall?.[0]).toMatchObject({
    title: 'Lock group chat?',
    confirmButtonCta: 'Lock group chat',
    onConfirm,
  })
  await result.rerenderAsync(
    wrap(
      <LeaveChatPrompt
        control={mockControl}
        groupName="Group"
        onConfirm={onConfirm}
      />,
    ),
  )
  expect(mockPrompt.mock.lastCall?.[0]).toMatchObject({
    title: 'Are you sure you want to leave Group?',
    confirmButtonColor: 'negative',
    onConfirm,
  })
  await result.rerenderAsync(
    wrap(
      <LeaveAndLockChatPrompt
        control={mockControl}
        groupName="Group"
        onConfirm={onConfirm}
      />,
    ),
  )
  expect(mockPrompt.mock.lastCall?.[0]).toMatchObject({
    description:
      'Leaving this chat will lock it permanently and you won’t be able to rejoin.',
  })
  await result.rerenderAsync(
    wrap(
      <RemoveMemberPrompt
        control={mockControl}
        displayName="Alice"
        onConfirm={onConfirm}
      />,
    ),
  )
  expect(mockPrompt.mock.lastCall?.[0]).toMatchObject({
    title: 'Remove Alice?',
    confirmButtonColor: 'negative',
    onConfirm,
  })
})
