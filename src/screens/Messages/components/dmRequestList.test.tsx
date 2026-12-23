import {
  createElement as mockCreateElement,
  type PropsWithChildren,
  type ReactNode,
} from 'react'
import {Pressable as MockPressable, Text as MockText} from 'react-native'
import {getMain, XrpcResponseError} from '@atproto/lex'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type createPortalGroup as makePortalGroup} from '#/components/Portal'
import {type chat, chat as schemas} from '#/lexicons'
import {ChatListSkeleton} from './ChatListSkeleton'
import {InboxRequests} from './InboxRequests'
import {IncomingRequestListItem} from './IncomingRequestListItem'
import {OutgoingRequestListItem} from './OutgoingRequestListItem'
const date = '2026-01-01T00:00:00.000Z'
const mockViewer = {
  did: 'did:plc:viewer' as const,
  handle: 'viewer.test' as const,
  kind: {
    $type: 'chat.bsky.actor.defs#groupConvoMember' as const,
    role: 'standard' as const,
  },
}
const owner = {
  did: 'did:plc:owner' as const,
  handle: 'owner.test' as const,
  displayName: 'Owner',
  kind: {
    $type: 'chat.bsky.actor.defs#groupConvoMember' as const,
    role: 'owner' as const,
  },
}
const missing = {...owner, handle: 'missing.invalid' as const}
const opts: ModerationOpts = {
  userDid: mockViewer.did,
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
let mockModeration: ModerationOpts | undefined = opts
const base: chat.bsky.convo.defs.ConvoView = {
  id: 'g',
  rev: 'r',
  members: [owner, mockViewer],
  muted: false,
  unreadCount: 0,
  kind: {$type: 'chat.bsky.convo.defs#directConvo'},
}
function incoming(
  group = false,
  locked = false,
  profile: chat.bsky.actor.defs.ProfileViewBasic = owner,
) {
  return {
    ...base,
    members: [profile, mockViewer],
    kind: group
      ? {
          $type: 'chat.bsky.convo.defs#groupConvo' as const,
          name: 'Group',
          createdAt: date,
          lockStatus: locked ? 'locked' : 'unlocked',
          memberCount: 2,
          memberLimit: 10,
          lockStatusModerationOverride: false,
        }
      : base.kind,
  } satisfies chat.bsky.convo.defs.ConvoView
}
const outgoing: chat.bsky.group.defs.JoinRequestConvoView = {
  name: 'Group',
  owner,
  viewer: {requestedAt: date},
  convoId: 'g',
  memberCount: 2,
  memberLimit: 10,
}
const mockEvents: unknown[] = []
const mockButton = jest.fn((_props: unknown) => {})
const mockCircle = jest.fn((_props: unknown) => {})
const mockSkeletonText = jest.fn((_props: unknown) => {})
const mockKnown = jest.fn((_props: unknown) => {})
const mockBubbles = jest.fn((_props: unknown) => {})
const mockAccept = jest.fn((_props: unknown) => {})
const mockReject = jest.fn((_props: unknown) => {})
const mockDelete = jest.fn((_props: unknown) => {})
const mockPromptProps = jest.fn((_props: {onConfirm: () => void}) => {})
const mockClose = jest.fn((_callback: () => void) => {})
let mockPending = false
const mockContext = {pressed: true, focused: false, hovered: false}
const mockTheme = {
  atoms: {
    bg_contrast_25: {backgroundColor: '#aaa'},
    text_contrast_medium: {color: '#333'},
    text_contrast_high: {color: '#111'},
  },
}
type WithdrawOptions = {
  onSuccess: () => void
  onError: (error: unknown) => void
}
const mockOptions = jest.fn((_options: WithdrawOptions) => {})
jest.mock('#/alf', () => ({
  atoms: {},
  tokens: {space: {md: 8, lg: 12}},
  platform: (p: {default: unknown}) => p.default,
  useTheme: () => mockTheme,
  web: (p: unknown) => p,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockViewer}),
}))
jest.mock('#/state/preferences/moderation-opts', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/state/queries/messages/get-unread-counts', () => ({
  UNREAD_REQUEST_CAP: 100,
}))
jest.mock('#/components/Skeleton', () => ({
  Circle: (props: unknown) => {
    mockCircle(props)
    return null
  },
  Text: (props: unknown) => {
    mockSkeletonText(props)
    return null
  },
  Col: ({children}: PropsWithChildren) => children,
  Row: ({children}: PropsWithChildren) => children,
}))
jest.mock('#/components/Link', () => ({
  Link: (props: {
    label: string
    children: ReactNode | ((state: unknown) => ReactNode)
    onPress?: () => void
  }) => {
    mockButton(props)
    return mockCreateElement(
      MockPressable,
      {accessibilityLabel: props.label, onPress: props.onPress},
      typeof props.children === 'function'
        ? props.children(mockContext)
        : props.children,
    )
  },
  createStaticClick: (onPress: () => void) => ({onPress}),
}))
jest.mock('#/components/Button', () => ({
  ButtonIcon: () => null,
  ButtonText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/KnownFollowers', () => ({
  KnownFollowers: (props: unknown) => {
    mockKnown(props)
    return null
  },
}))
jest.mock('#/components/AvatarBubbles', () => {
  const component = (props: unknown) => {
    mockBubbles(props)
    return null
  }
  return {AvatarBubbles: component, make: component}
})
jest.mock('./RequestButtons', () => ({
  AcceptChatButton: (props: unknown) => {
    mockAccept(props)
    return mockCreateElement(MockText, null, 'accept action')
  },
  RejectMenu: (props: unknown) => {
    mockReject(props)
    return mockCreateElement(MockText, null, 'reject action')
  },
  DeleteChatButton: (props: unknown) => {
    mockDelete(props)
    return mockCreateElement(MockText, null, 'delete action')
  },
}))
jest.mock('./ChatListItem', () => {
  const {createPortalGroup} = jest.requireActual<{
    createPortalGroup: typeof makePortalGroup
  }>('#/components/Portal')
  const ChatListItemPortal = createPortalGroup()
  return {
    ChatListItemPortal,
    ChatListItem: ({children}: PropsWithChildren) =>
      mockCreateElement(
        ChatListItemPortal.Provider,
        null,
        children,
        mockCreateElement(ChatListItemPortal.Outlet),
      ),
  }
})
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => ({
    open: () => mockEvents.push(['open']),
    close: (callback: () => void) => {
      mockEvents.push(['close'])
      mockClose(callback)
    },
  }),
  Basic: (props: {onConfirm: () => void}) => {
    mockPromptProps(props)
    return null
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/state/queries/messages/withdraw-join-group-chat', () => ({
  useWithdrawJoinGroupChatRequest: (options: WithdrawOptions) => {
    mockOptions(options)
    return {
      isPending: mockPending,
      mutate: (params: unknown) => mockEvents.push(['withdraw', params]),
    }
  },
}))
jest.mock('#/view/com/util/TimeElapsed', () => ({
  TimeElapsed: ({
    children,
    timestamp,
  }: {
    children: (state: {timeElapsed: string}) => ReactNode
    timestamp: string
  }) => children({timeElapsed: timestamp}),
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockPending = false
  mockModeration = opts
  i18n.activate('en')
  globalI18n.load({en, de})
  globalI18n.activate('en')
})

test('twelve skeleton rows cycle the four original conversation shapes', async () => {
  await renderAsync(wrap(<ChatListSkeleton />))
  expect(mockCircle).toHaveBeenCalledTimes(12)
  expect(mockCircle.mock.calls.map(([p]) => p)).toEqual(
    Array.from({length: 12}, () => ({size: 52})),
  )
  const widths = mockSkeletonText.mock.calls.map(
    ([p]) =>
      (p as {style: Array<{width?: string | number} | undefined>}).style.at(-1)
        ?.width,
  )
  expect(widths).toEqual(
    Array.from({length: 3}, () => [
      '35%',
      28,
      '30%',
      '90%',
      '50%',
      '45%',
      28,
      '35%',
      '65%',
      '30%',
      28,
      '40%',
      '100%',
      '70%',
      '40%',
      28,
      '25%',
      '80%',
    ]).flat(),
  )
})

test('inbox labels and ghost/solid variants preserve counts, overflow and navigation action', async () => {
  const result = await renderAsync(
    wrap(<InboxRequests count={0} variant="ghost" action="push" />),
  )
  expect(result.getByLabelText('Requests')).toBeTruthy()
  expect(mockButton.mock.lastCall?.[0]).toMatchObject({
    to: '/messages/inbox',
    action: 'push',
    variant: 'ghost',
    shape: 'round',
    color: 'secondary',
  })
  for (const [count, label, shown] of [
    [1, '1 request', '1'],
    [2, '2 requests', '2'],
    [99, '99 requests', '99'],
    [100, '99+ requests', '99+'],
    [120, '99+ requests', '99+'],
  ] as const) {
    await result.rerenderAsync(
      wrap(<InboxRequests count={count} variant="ghost" />),
    )
    expect(result.getByLabelText(label)).toBeTruthy()
    expect(result.getByText(shown)).toBeTruthy()
    expect(mockButton.mock.lastCall?.[0]).toMatchObject({
      variant: 'solid',
      shape: 'default',
      color: 'primary_subtle',
    })
  }
  await result.rerenderAsync(
    wrap(<InboxRequests count={100} variant="solid" action="navigate" />),
  )
  expect(result.getByText('99+ requests')).toBeTruthy()
  await result.rerenderAsync(wrap(<InboxRequests count={0} />))
  expect(result.queryByLabelText('Requests')).toBeNull()
  act(() => {
    i18n.activate('de')
    globalI18n.activate('de')
  })
  await result.rerenderAsync(
    wrap(<InboxRequests count={100} variant="solid" />),
  )
  expect(mockButton.mock.lastCall?.[0]).toMatchObject({
    action: undefined,
    color: 'primary_subtle',
  })
  expect(result.queryByText('99+ requests')).toBeNull()
})

test('incoming direct and group requests retain real portal placement and lock/deleted policy', async () => {
  const result = await renderAsync(
    wrap(<IncomingRequestListItem convo={incoming()} />),
  )
  expect(result.getByText('accept action')).toBeTruthy()
  expect(result.getByText('reject action')).toBeTruthy()
  expect(mockKnown.mock.lastCall?.[0]).toMatchObject({
    profile: owner,
    moderationOpts: opts,
    minimal: true,
    showIfEmpty: true,
  })
  expect(mockAccept.mock.lastCall?.[0]).toMatchObject({currentScreen: 'list'})
  await result.rerenderAsync(
    wrap(<IncomingRequestListItem convo={incoming(true, true)} />),
  )
  expect(result.queryByText('accept action')).toBeNull()
  expect(result.getByText('reject action')).toBeTruthy()
  await result.rerenderAsync(
    wrap(<IncomingRequestListItem convo={incoming(false, false, missing)} />),
  )
  expect(result.queryByText('reject action')).toBeNull()
  expect(result.getByText('delete action')).toBeTruthy()
  // Replace the source object to force the original React memoized input path.
  mockModeration = undefined
  await result.rerenderAsync(
    wrap(<IncomingRequestListItem convo={{...incoming()}} />),
  )
  expect(result.queryByText('accept action')).toBeNull()
  expect(result.queryByText('delete action')).toBeNull()
})

test('outgoing request uses exact deferred close, pending guard, SDK method-specific errors and raw owner', async () => {
  const result = await renderAsync(
    wrap(<OutgoingRequestListItem convo={outgoing} />),
  )
  expect(result.getByText('Group')).toBeTruthy()
  expect(result.getByText(date)).toBeTruthy()
  expect(mockBubbles.mock.lastCall?.[0]).toMatchObject({
    profiles: [owner],
    count: 2,
    size: 48,
  })
  fireEvent.press(result.getByLabelText('Rescind request to join group chat'))
  expect(mockEvents).toEqual([['open']])
  act(() => mockPromptProps.mock.lastCall?.[0].onConfirm())
  expect(mockEvents.at(-1)).toEqual(['close'])
  mockClose.mock.lastCall?.[0]()
  expect(mockEvents.at(-1)).toEqual(['withdraw', {convoId: 'g'}])
  mockPending = true
  await result.rerenderAsync(
    wrap(<OutgoingRequestListItem convo={{...outgoing}} />),
  )
  act(() => mockPromptProps.mock.lastCall?.[0].onConfirm())
  mockClose.mock.lastCall?.[0]()
  expect(mockEvents.at(-1)).toEqual(['close'])
  const options = mockOptions.mock.lastCall?.[0]
  act(() => options?.onSuccess())
  expect(mockEvents.at(-1)).toEqual(['toast', 'Join request rescinded.'])
  act(() => options?.onError(new Error('Network request failed')))
  expect(mockEvents.at(-1)).toEqual([
    'toast',
    'There was a problem with your internet connection, please try again',
  ])
  const response = {
    encoding: 'application/json' as const,
    body: {error: 'InvalidJoinRequest'},
  }
  act(() =>
    options?.onError(
      new XrpcResponseError(
        getMain(schemas.bsky.group.withdrawJoinRequest),
        new Response(JSON.stringify(response.body), {status: 400}),
        response,
      ),
    ),
  )
  expect(mockEvents.at(-1)).toEqual(['toast', 'Invalid rescind request.'])
  act(() =>
    options?.onError(
      new XrpcResponseError(
        getMain(schemas.bsky.group.requestJoin),
        new Response(JSON.stringify(response.body), {status: 400}),
        response,
      ),
    ),
  )
  expect(mockEvents.at(-1)).toEqual([
    'toast',
    'Failed to rescind your request. Please try again.',
  ])
  await result.rerenderAsync(
    wrap(<OutgoingRequestListItem convo={{...outgoing, viewer: {}}} />),
  )
  expect(result.queryByText(date)).toBeNull()
})
