import {
  createElement as mockCreateElement,
  type PropsWithChildren,
  type ReactNode,
} from 'react'
import {Pressable as MockPressable, Text as MockText} from 'react-native'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {sanitizeHandle} from '#/lib/strings/handles'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type chat} from '#/lexicons'
import {ChatListItem, ChatListItemPortal} from './ChatListItem'
const date = '2026-01-01T00:00:00Z'
const later = '2026-01-02T00:00:00Z'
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
let mockLeft = false
let mockMobile = true
const base: chat.bsky.convo.defs.ConvoView = {
  id: 'g',
  rev: 'r',
  members: [owner, mockViewer],
  muted: false,
  unreadCount: 2,
  kind: {$type: 'chat.bsky.convo.defs#directConvo'},
}
function direct(overrides: Partial<chat.bsky.convo.defs.ConvoView> = {}) {
  return {...base, ...overrides}
}
function group(
  overrides: Partial<chat.bsky.convo.defs.ConvoView> = {},
  details: Partial<chat.bsky.convo.defs.GroupConvo> = {},
) {
  return {
    ...base,
    ...overrides,
    kind: {
      $type: 'chat.bsky.convo.defs#groupConvo',
      name: 'Group',
      createdAt: date,
      lockStatus: 'unlocked',
      memberCount: 2,
      memberLimit: 10,
      lockStatusModerationOverride: false,
      ...details,
    },
  } satisfies chat.bsky.convo.defs.ConvoView
}
const message = {
  id: 'm',
  rev: 'r',
  $type: 'chat.bsky.convo.defs#messageView',
  text: 'Hi',
  sender: {did: owner.did},
  sentAt: date,
} as const
const reaction = {
  $type: 'chat.bsky.convo.defs#messageAndReactionView',
  message,
  reaction: {value: '👍', sender: {did: owner.did}, createdAt: later},
} as const
const mockEvents: unknown[] = []
const mockQuery = {}
const mockMenu = {
  isOpen: false,
  open(event: unknown) {
    mockEvents.push(['menu', this === mockMenu, event])
  },
}
const mockLeave = {open: () => mockEvents.push(['leave'])}
const mockAvatar = jest.fn((_props: unknown) => {})
const mockBubbles = jest.fn((_props: unknown) => {})
const mockMenuProps = jest.fn((_props: unknown) => {})
const mockLeaveProps = jest.fn((_props: unknown) => {})
const mockBadges = jest.fn((_props: unknown) => {})
const mockAlerts = jest.fn((_props: unknown) => {})
type Event = {preventDefault: () => void; currentTarget: unknown}
type LinkProps = {
  label: string
  to: string
  action: string
  accessibilityHint: string
  accessibilityActions?: Array<{name: string; label: string}>
  onPressIn: () => void
  onPress: (e: Event) => unknown
  onLongPress?: (e: Event) => void
  onAccessibilityAction?: (e: Event) => void
  children: (state: unknown) => ReactNode
}
const mockLink = jest.fn((_props: LinkProps) => {})
type Gesture = {threshold: number; color: string; action: () => void}
const mockGesture = jest.fn(
  (_actions: {leftFirst: Gesture; leftSecond?: Gesture}) => {},
)
const mockTheme = {
  atoms: {
    bg: {backgroundColor: '#fff'},
    bg_contrast_25: {backgroundColor: '#bbb'},
    bg_contrast_50: {backgroundColor: '#aaa'},
    text: {color: '#111'},
    text_contrast_high: {color: '#222'},
    text_contrast_medium: {color: '#333'},
  },
  palette: {
    primary_25: '#ddd',
    primary_500: '#b00',
    contrast_200: '#222',
    contrast_0: '#fff',
    negative_500: '#f00',
  },
}
jest.mock('#/alf', () => ({
  atoms: {},
  platform: (p: {default: unknown}) => p.default,
  useTheme: () => mockTheme,
  useBreakpoints: () => ({gtMobile: mockMobile}),
  web: (p: unknown) => p,
}))
jest.mock('#/alf/tokens', () => ({space: {md: 8, lg: 12}}))
jest.mock('#/env', () => ({IS_NATIVE: true, IS_WEB: false}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockViewer}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useProfileShadow: (profile: unknown) => profile,
  useMaybeProfileShadow: (profile: unknown) => profile,
}))
jest.mock('./splitView/MessagesSplitViewContext', () => ({
  useIsWithinSplitView: () => ({isWithinLeftPanel: mockLeft}),
}))
jest.mock('#/lib/custom-animations/GestureActionView', () => {
  const component = ({
    children,
    actions,
  }: PropsWithChildren<{actions: Parameters<typeof mockGesture>[0]}>) => {
    mockGesture(actions)
    return children
  }
  return {GestureActionView: component, make: component}
})
jest.mock('#/lib/haptics/Haptics', () => ({
  useHaptics: () => ({longPress: () => mockEvents.push(['haptic'])}),
}))
jest.mock('#/lib/notifications/notifications', () => ({
  decrementBadgeCount: (count: number) => {
    mockEvents.push(['badge', count])
    return Promise.resolve()
  },
}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockQuery}))
jest.mock('#/state/queries/unstableProfileCache', () => {
  const original = jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  )
  return {
    ...jest.requireActual<
      typeof import('#/state/queries/unstableProfileCache')
    >('#/state/queries/unstableProfileCache'),
    unstableCacheProfileView: original.unstableCacheProfileView,
  }
})
jest.mock('#/state/queries/profile', () => ({
  unstableCacheProfileView: (...args: unknown[]) =>
    mockEvents.push(['cache', ...args]),
}))
jest.mock('#/state/queries/messages/conversationQueries', () => ({
  precacheConvoQuery: (...args: unknown[]) =>
    mockEvents.push(['precache', ...args]),
  useMarkAsReadMutation: () => ({
    mutate: (params: unknown) => mockEvents.push(['mark', params]),
  }),
}))
jest.mock('#/state/queries/messages/listJoinRequests', () => ({
  JOIN_REQUESTS_THRESHOLD: 20,
}))
jest.mock('#/components/Menu', () => ({useMenuControl: () => mockMenu}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockLeave}))
jest.mock('#/components/moderation/PostAlerts', () => ({
  PostAlerts: (props: unknown) => {
    mockAlerts(props)
    return null
  },
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  PreviewableUserAvatar: (props: unknown) => {
    mockAvatar(props)
    return mockCreateElement(MockText, null, 'avatar')
  },
}))
jest.mock('#/components/AvatarBubbles', () => {
  const component = (props: unknown) => {
    mockBubbles(props)
    return mockCreateElement(MockText, null, 'bubbles')
  }
  return {AvatarBubbles: component, make: component}
})
jest.mock('#/components/ProfileBadges', () => ({
  ProfileBadges: (props: unknown) => {
    mockBadges(props)
    return null
  },
}))
jest.mock('#/components/dms/ConvoMenu', () => ({
  ConvoMenu: (props: unknown) => {
    mockMenuProps(props)
    return null
  },
}))
jest.mock('#/components/dms/LeaveConvoPrompt', () => ({
  LeaveConvoPrompt: (props: unknown) => {
    mockLeaveProps(props)
    return null
  },
}))
jest.mock('#/components/Link', () => ({
  Link: (props: LinkProps) => {
    mockLink(props)
    return mockCreateElement(
      MockPressable,
      {accessibilityLabel: props.label},
      props.children({hovered: false, pressed: false, focused: false}),
    )
  },
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/view/com/util/TimeElapsed', () => ({
  TimeElapsed: ({
    children,
    timestamp,
  }: {
    children: (state: {timeElapsed: string}) => ReactNode
    timestamp: string
  }) => children({timeElapsed: timestamp}),
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (...args: unknown[]) => mockEvents.push(['metric', ...args]),
  }),
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
function row(
  convo: chat.bsky.convo.defs.ConvoView,
  selected = false,
  showMenu = true,
) {
  return wrap(
    <ChatListItem convo={convo} selected={selected} showMenu={showMenu}>
      <ChatListItemPortal.Portal>
        <MockText>portal child</MockText>
      </ChatListItemPortal.Portal>
    </ChatListItem>,
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockLeft = false
  mockMobile = true
  mockModeration = opts
  i18n.activate('en')
  globalI18n.load({en, de})
  globalI18n.activate('en')
})

test('direct row preserves real portal, primary profile, unread swipe action and original press order', async () => {
  const convo = direct({lastMessage: message})
  const result = await renderAsync(row(convo))
  expect(result.getByText('Owner')).toBeTruthy()
  expect(result.getByText(sanitizeHandle(owner.handle, '@'))).toBeTruthy()
  expect(result.getByText('Hi')).toBeTruthy()
  expect(result.getByText(date)).toBeTruthy()
  expect(result.getByText('portal child')).toBeTruthy()
  expect(mockAvatar.mock.lastCall?.[0]).toMatchObject({
    profile: owner,
    size: 52,
  })
  expect(mockBadges.mock.lastCall?.[0]).toMatchObject({
    profile: owner,
    size: 'sm',
  })
  expect(mockLink.mock.lastCall?.[0]).toMatchObject({
    to: '/messages/g',
    action: 'push',
    accessibilityHint: 'Go to conversation with owner.test',
    accessibilityActions: [
      {name: 'magicTap', label: 'Open conversation options'},
      {name: 'longpress', label: 'Open conversation options'},
    ],
  })
  const actions = mockGesture.mock.lastCall?.[0]
  expect(actions).toMatchObject({
    leftFirst: {threshold: 120, color: '#b00'},
    leftSecond: {threshold: 225, color: '#f00'},
  })
  actions?.leftFirst.action()
  actions?.leftSecond?.action()
  expect(mockEvents).toEqual([['mark', {convoId: 'g'}], ['leave']])
  const link = mockLink.mock.lastCall?.[0]
  const event = {preventDefault: jest.fn(), currentTarget: {node: 1}}
  link?.onPressIn()
  expect(link?.onPress(event)).toBeUndefined()
  expect(mockEvents.slice(2)).toEqual([
    ['precache', mockQuery, convo],
    ['cache', mockQuery, owner],
    ['cache', mockQuery, mockViewer],
    ['precache', mockQuery, convo],
    ['badge', 2],
    ['metric', 'chat:open', {logContext: 'ChatsList'}],
  ])
  link?.onLongPress?.(event)
  expect(mockEvents.slice(-2)).toEqual([
    ['haptic'],
    ['menu', true, {currentTarget: event.currentTarget}],
  ])
  mockLeft = true
  await result.rerenderAsync(row({...convo}, true, false))
  expect(mockLink.mock.lastCall?.[0]).toMatchObject({
    action: 'navigate',
    accessibilityActions: undefined,
    onLongPress: undefined,
    onAccessibilityAction: undefined,
  })
  expect(mockAvatar.mock.lastCall?.[0]).toMatchObject({size: 48})
  expect(mockGesture.mock.lastCall?.[0]).toMatchObject({
    leftFirst: {threshold: 225},
  })
  expect(mockGesture.mock.lastCall?.[0].leftSecond).toBeUndefined()
})

test('group unread count, latest reaction, system message and lock precedence are preserved', async () => {
  const result = await renderAsync(
    row(
      group(
        {lastMessage: message, lastReaction: reaction},
        {unreadJoinRequestCount: 1},
      ),
    ),
  )
  expect(result.getByText('Group')).toBeTruthy()
  expect(result.getByText('1 new join request')).toBeTruthy()
  expect(result.getByText(/reacted 👍 to "Hi"/)).toBeTruthy()
  expect(result.getByText(later)).toBeTruthy()
  expect(mockBubbles.mock.lastCall?.[0]).toMatchObject({
    profiles: [owner, mockViewer],
    size: 52,
  })
  await result.rerenderAsync(
    row(
      group(
        {
          lastMessage: message,
          lastReaction: {
            ...reaction,
            reaction: {...reaction.reaction, createdAt: date},
          },
        },
        {unreadJoinRequestCount: 21},
      ),
    ),
  )
  expect(result.getByText('20+ new join requests')).toBeTruthy()
  expect(result.getByText('Owner: Hi')).toBeTruthy()
  const system = {
    $type: 'chat.bsky.convo.defs#systemMessageView',
    id: 's',
    rev: 'r',
    sentAt: later,
    data: {$type: 'chat.bsky.convo.defs#systemMessageDataCreateJoinLink'},
  } as const
  await result.rerenderAsync(
    row(group({lastMessage: system, lastReaction: reaction})),
  )
  expect(result.queryByText(/reacted 👍/)).toBeNull()
  expect(result.getByText(later)).toBeTruthy()
  await result.rerenderAsync(
    row(
      group(
        {lastMessage: system, lastReaction: reaction},
        {lockStatus: 'locked', unreadJoinRequestCount: 2},
      ),
    ),
  )
  expect(result.getByText('This chat is locked')).toBeTruthy()
  expect(mockGesture.mock.lastCall?.[0]).toMatchObject({
    leftFirst: {threshold: 225},
  })
  expect(mockGesture.mock.lastCall?.[0].leftSecond).toBeUndefined()
  act(() => {
    i18n.activate('de')
    globalI18n.activate('de')
  })
  await result.rerenderAsync(
    row(group({lastMessage: message}, {unreadJoinRequestCount: 2})),
  )
  expect(result.queryByText('2 new join requests')).toBeNull()
})

test('deleted account stops navigation and blocked profile yields SDK policy to menu and preview', async () => {
  const deleted = {...owner, handle: 'missing.invalid' as const}
  const lastMessage = {
    $type: 'chat.bsky.convo.defs#deletedMessageView',
    id: 'm',
    rev: 'r',
    sender: {did: owner.did},
    sentAt: date,
  } as const
  const result = await renderAsync(
    row(direct({members: [deleted, mockViewer], lastMessage})),
  )
  expect(result.getByText('Deleted Account')).toBeTruthy()
  expect(result.getByText('Conversation deleted')).toBeTruthy()
  expect(result.queryByText('@missing.invalid')).toBeNull()
  const event = {preventDefault: jest.fn(), currentTarget: {}}
  expect(mockLink.mock.lastCall?.[0].onPress(event)).toBe(false)
  expect(event.preventDefault).toHaveBeenCalledTimes(1)
  expect(mockEvents.at(-1)).toEqual(['menu', true, event])
  expect(
    mockEvents.some(event => Array.isArray(event) && event[0] === 'metric'),
  ).toBe(false)
  const blocked = {
    ...owner,
    viewer: {blocking: 'at://did:plc:viewer/app.bsky.graph.block/b' as const},
  }
  await result.rerenderAsync(
    row(direct({members: [blocked, mockViewer], lastMessage: message})),
  )
  expect(result.getByText('This message is hidden')).toBeTruthy()
  expect(mockMenuProps.mock.lastCall?.[0]).toMatchObject({
    profile: blocked,
    blockInfo: {
      listBlocks: [],
      userBlock: {type: 'blocking', source: {type: 'user'}},
    },
  })
  mockModeration = undefined
  await result.rerenderAsync(row(direct()))
  expect(result.queryByText('Owner')).toBeNull()
})
