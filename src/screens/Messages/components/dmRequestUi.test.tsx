import {type PropsWithChildren} from 'react'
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
import {
  type ConvoStateReady,
  ConvoStatus,
} from '#/state/messages/convo/ConvoStateTypes'
import {type DialogControlProps} from '#/components/Dialog'
import {parseConvoView} from '#/components/dms/util'
import {type chat} from '#/lexicons'
import {ChatStatusInfo} from './ChatStatusInfo'
import {AcceptChatButton, DeleteChatButton, RejectMenu} from './RequestButtons'
import {RequestStatus} from './RequestStatus'

const date = '2026-01-01T12:00:00Z' as const
const alice = {
  did: 'did:plc:alice' as const,
  handle: 'alice.test' as const,
  displayName: 'Alice',
  kind: {
    $type: 'chat.bsky.actor.defs#groupConvoMember' as const,
    role: 'member' as const,
  },
}
const bob = {
  did: 'did:plc:bob' as const,
  handle: 'bob.test' as const,
  displayName: 'Bob',
  kind: {
    $type: 'chat.bsky.actor.defs#groupConvoMember' as const,
    role: 'owner' as const,
  },
}
const base: chat.bsky.convo.defs.ConvoView = {
  id: 'g',
  rev: 'r',
  muted: false,
  unreadCount: 0,
  members: [alice, bob],
  status: 'request',
  kind: {
    $type: 'chat.bsky.convo.defs#groupConvo',
    name: 'Group',
    createdAt: date,
    lockStatus: 'unlocked',
    memberCount: 2,
    memberLimit: 10,
    lockStatusModerationOverride: false,
  },
}
const mockOpts: ModerationOpts = {
  userDid: alice.did,
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
let mockModeration: ModerationOpts | undefined = mockOpts
const mockTheme = {
  atoms: {text: {color: '#000'}, text_contrast_high: {color: '#111'}},
  palette: {primary_50: '#aaa', primary_100: '#bbb', primary_500: '#ccc'},
}
const mockEvents: unknown[] = []
const mockQuery = {}
const mockPrecache = jest.fn((...args: unknown[]) =>
  mockEvents.push(['cache', ...args]),
)
const mockProfileCache = jest.fn((...args: unknown[]) =>
  mockEvents.push(['profile-cache', ...args]),
)
const mockBlock = jest.fn(() => {
  mockEvents.push(['block'])
  return Promise.resolve()
})
const mockToast = jest.fn((...args: unknown[]) =>
  mockEvents.push(['toast', ...args]),
)
const mockControls: DialogControlProps[] = []
const mockMakeControl = () => {
  const id = 'control' + mockControls.length
  const control: DialogControlProps = {
    id,
    ref: {current: null},
    open: () => mockEvents.push(['open', id]),
    close: jest.fn(),
  }
  mockControls.push(control)
  return control
}
const mockNav = {
  navigate: (...args: unknown[]) => mockEvents.push(['navigate', ...args]),
  dispatch: (action: unknown) => mockEvents.push(['dispatch', action]),
}
const mockPop = {type: 'POP'}
let mockPending = false
let mockNeedsEmail = false
let mockGlass = false
type EmailConfig = {id: string; instructions: React.ReactElement[]}
const mockEmailOpen = jest.fn((config: EmailConfig) =>
  mockEvents.push(['email', config]),
)
type Options = {onMutate: () => void; onError: () => void}
const mockAcceptOptions = jest.fn((_id: string, _options: Options) => {})
const mockLeaveOptions = jest.fn((_id: string, _options: Options) => {})
const mockAccept = jest.fn(() => {
  mockEvents.push(['accept'])
  mockAcceptOptions.mock.calls.at(-1)![1].onMutate()
})
const mockLeave = jest.fn(() => {
  mockEvents.push(['leave'])
  mockLeaveOptions.mock.calls.at(-1)![1].onMutate()
})
const mockRawSymbol = Symbol('trigger')
const mockTriggerPress = jest.fn()
const mockTriggerProps = {
  accessibilityLabel: 'Open reject',
  onPress: mockTriggerPress,
  [mockRawSymbol]: 'marker',
  testID: 'trigger',
  style: {opacity: 0.5},
}
type ButtonProps = PropsWithChildren<{
  label: string
  onPress: () => void
  testID?: string
  style?: unknown
  [mockRawSymbol]?: unknown
}>
const mockButton = jest.fn((_props: ButtonProps) => {})
type MenuItemProps = PropsWithChildren<{label: string; onPress: () => void}>
const mockItem = jest.fn((_props: MenuItemProps) => {})
const mockReport = jest.fn(
  (_props: {subject: unknown; onAfterSubmit: () => void}) => {},
)
const mockAfter = jest.fn((_props: unknown) => {})
const mockAfterGroup = jest.fn((_props: unknown) => {})
const mockLeavePrompt = jest.fn((_props: unknown) => {})
const mockAvatar = jest.fn((_props: unknown) => {})
const mockKnown = jest.fn((_props: unknown) => {})
const mockBadges = jest.fn((_props: unknown) => {})
const mockGradient = jest.fn((_props: unknown) => {})
const mockGlassView = jest.fn((_props: unknown) => {})
const mockAnim = jest.fn((_props: unknown) => {})
const mockBuilder = (name: string) => ({
  duration: (n: number) => ({
    name,
    duration: n,
    delay: (delay: number) => ({name, duration: n, delay}),
  }),
})
jest.mock('#/alf', () => ({
  atoms: {},
  platform: ({default: value}: {default: unknown}) => value,
  useTheme: () => mockTheme,
  web: () => undefined,
  tokens: {space: {sm: 8, xl: 24}},
}))
jest.mock('#/env', () => ({
  get IS_LIQUID_GLASS() {
    return mockGlass
  },
}))
jest.mock('#/logger', () => ({logger: {warn: jest.fn()}}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: alice}),
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useProfileShadow: (profile: unknown) => profile,
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/state/emailVerification', () => ({
  useEmail: () => ({needsEmailVerification: mockNeedsEmail}),
}))
jest.mock('#/components/dialogs/EmailDialog', () => ({
  EmailDialogScreenID: {Verify: 'Verify'},
  useEmailDialogControl: () => ({open: mockEmailOpen}),
}))
jest.mock('#/components/dialogs/GlobalDialogControls', () => ({
  useEmailDialogControl: () => ({open: mockEmailOpen}),
}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockQuery}))
jest.mock('@react-navigation/native', () => ({
  StackActions: {pop: () => mockPop},
  useNavigation: () => mockNav,
}))
jest.mock('#/state/queries/messages/acceptConversation', () => ({
  useAcceptConversation: (id: string, options: Options) => {
    mockAcceptOptions(id, options)
    return {mutate: mockAccept, isPending: mockPending}
  },
}))
jest.mock('#/state/queries/messages/conversationQueries', () => ({
  precacheConvoQuery: (...args: unknown[]) => mockPrecache(...args),
}))
jest.mock('#/state/queries/messages/leaveConversation', () => ({
  useLeaveConvo: (id: string, options: Options) => {
    mockLeaveOptions(id, options)
    return {mutate: mockLeave}
  },
}))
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
  unstableCacheProfileView: (...args: unknown[]) => mockProfileCache(...args),
  useProfileBlockMutationQueue: () => [mockBlock, jest.fn()],
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockMakeControl(),
}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => mockMakeControl(),
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Button', () => ({
  Button: (props: ButtonProps) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}
        testID={props.testID}>
        {props.children}
      </MockPressable>
    )
  },
  ButtonText: MockText,
  ButtonIcon: () => <MockText>icon</MockText>,
}))
jest.mock('#/components/Menu', () => ({
  Root: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Trigger: ({
    children,
  }: {
    children: (trigger: {props: typeof mockTriggerProps}) => React.ReactNode
  }) => children({props: mockTriggerProps}),
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Group: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Item: (props: MenuItemProps) => {
    mockItem(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {props.children}
      </MockPressable>
    )
  },
  ItemIcon: () => null,
  ItemText: MockText,
}))
jest.mock('#/components/moderation/ReportDialog', () => {
  const mock = {
    ReportDialog: (props: {subject: unknown; onAfterSubmit: () => void}) => {
      mockReport(props)
      return null
    },
  }
  return {...mock, make: mock.ReportDialog}
})
jest.mock('#/components/dms/AfterReportDialog', () => ({
  AfterReportDialog: (props: unknown) => {
    mockAfter(props)
    return null
  },
}))
jest.mock('#/components/dms/AfterReportConversationDialog', () => ({
  AfterReportConversationDialog: (props: unknown) => {
    mockAfterGroup(props)
    return null
  },
}))
jest.mock('#/components/dms/LeaveConvoPrompt', () => ({
  LeaveConvoPrompt: (props: unknown) => {
    mockLeavePrompt(props)
    return null
  },
}))
jest.mock('#/components/KnownFollowers', () => ({
  KnownFollowers: (props: unknown) => {
    mockKnown(props)
    return null
  },
}))
jest.mock('#/components/ProfileBadges', () => ({
  ProfileBadges: (props: unknown) => {
    mockBadges(props)
    return <MockText>badge</MockText>
  },
  make: (props: unknown) => {
    mockBadges(props)
    return <MockText>badge</MockText>
  },
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  PreviewableUserAvatar: (props: unknown) => {
    mockAvatar(props)
    return null
  },
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('expo-linear-gradient', () => ({
  LinearGradient: (props: unknown) => {
    mockGradient(props)
    return null
  },
}))
jest.mock('#/state/queries/messages/listJoinRequests', () => ({
  JOIN_REQUESTS_THRESHOLD: 20,
}))
jest.mock('#/components/GlassView', () => ({
  GlassView: (props: PropsWithChildren) => {
    mockGlassView(props)
    return <MockView>{props.children}</MockView>
  },
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (props: PropsWithChildren) => {
      mockAnim(props)
      return <MockView>{props.children}</MockView>
    },
  },
  FadeIn: mockBuilder('in'),
  FadeOut: mockBuilder('out'),
}))
const local = setupI18n({locale: 'en', messages: {en, de}})
const wrap = (children: React.ReactNode) => (
  <I18nProvider i18n={local}>{children}</I18nProvider>
)
beforeEach(() => {
  jest.clearAllMocks()
  mockControls.length = 0
  mockEvents.length = 0
  mockPending = false
  mockNeedsEmail = false
  mockGlass = false
  mockModeration = mockOpts
  local.activate('en')
  globalI18n.load('en', en)
  globalI18n.activate('en')
})

it('preserves email verification, accept mutation/navigation and complete cached conversation spread', async () => {
  const marker = Symbol('cache')
  const getter = jest.fn(() => 42)
  const convo = {
    ...base,
    [marker]: 'native',
    get extra() {
      return getter()
    },
  }
  const onAccept = jest.fn(() => mockEvents.push(['onAccept']))
  mockNeedsEmail = true
  let r = await renderAsync(
    wrap(
      <AcceptChatButton
        convo={convo}
        currentScreen="list"
        icon
        onAcceptConvo={onAccept}
        testID="accept"
      />,
    ),
  )
  expect(r.getByText('Accept')).toBeTruthy()
  fireEvent.press(r.getByTestId('accept'))
  expect(mockAccept).not.toHaveBeenCalled()
  const email = mockEmailOpen.mock.calls[0][0]
  expect(email.id).toBe('Verify')
  expect(email.instructions).toHaveLength(1)
  expect(email.instructions[0].key).toBe('request-btn')
  await r.unmountAsync()
  mockNeedsEmail = false
  mockPending = true
  mockEvents.length = 0
  r = await renderAsync(
    wrap(
      <AcceptChatButton
        convo={convo}
        currentScreen="list"
        onAcceptConvo={onAccept}
        testID="accept"
      />,
    ),
  )
  expect(r.getByText('icon')).toBeTruthy()
  fireEvent.press(r.getByTestId('accept'))
  expect(
    mockEvents.map(event => (Array.isArray(event) ? event[0] : event)),
  ).toEqual(['accept', 'onAccept', 'cache', 'navigate'])
  const cache = mockPrecache.mock.calls.at(-1)![1] as typeof convo
  expect(cache).not.toBe(convo)
  expect(cache.status).toBe('accepted')
  expect(cache[marker]).toBe('native')
  expect(cache.extra).toBe(42)
  expect(getter).toHaveBeenCalledTimes(1)
  expect(mockEvents.at(-1)).toEqual([
    'navigate',
    'MessagesConversation',
    {conversation: 'g', accept: true},
  ])
  act(() => mockAcceptOptions.mock.calls.at(-1)![1].onError())
  expect(mockToast).toHaveBeenLastCalledWith('Failed to accept chat', {
    type: 'error',
  })
  await r.unmountAsync()
})
it('preserves raw reject trigger spread, queue/toast/navigation order, report dialog and delete override', async () => {
  const convo = parseConvoView(base, alice.did)!
  const fallbackOnPress = jest.fn()
  let r = await renderAsync(
    wrap(
      <RejectMenu
        convo={convo}
        profile={bob}
        currentScreen="conversation"
        showDeleteConvo
        label="Reject label"
        testID="override"
        style={{opacity: 0.25}}
      />,
    ),
  )
  const button = mockButton.mock.calls.at(-1)![0]
  expect(button).toMatchObject({
    label: 'Open reject',
    testID: 'override',
    style: {opacity: 0.25},
    onPress: mockTriggerPress,
  })
  expect(button[mockRawSymbol]).toBe('marker')
  expect(r.getByText('Reject label')).toBeTruthy()
  fireEvent.press(r.getByLabelText('Block account'))
  expect(mockEvents).toEqual([
    ['toast', 'Account blocked', {type: 'success'}],
    ['block'],
    ['leave'],
    ['dispatch', mockPop],
  ])
  expect(mockReport.mock.calls.at(-1)![0].subject).toEqual({
    convoId: 'g',
    did: bob.did,
  })
  act(() => mockReport.mock.calls.at(-1)![0].onAfterSubmit())
  expect(mockEvents.slice(-2)).toEqual([
    ['profile-cache', mockQuery, bob],
    ['open', 'control1'],
  ])
  expect(mockAfterGroup).toHaveBeenCalled()
  expect(mockAfter).not.toHaveBeenCalled()
  await r.unmountAsync()
  mockEvents.length = 0
  r = await renderAsync(
    wrap(
      <DeleteChatButton
        convo={base}
        currentScreen="conversation"
        onPress={fallbackOnPress}
        testID="delete"
      />,
    ),
  )
  expect(mockButton.mock.calls.at(-1)![0].onPress).toBe(fallbackOnPress)
  fireEvent.press(r.getByTestId('delete'))
  expect(fallbackOnPress).toHaveBeenCalled()
  expect(mockEvents).toEqual([])
  await r.unmountAsync()
  r = await renderAsync(
    wrap(
      <DeleteChatButton convo={base} currentScreen="list" testID="delete" />,
    ),
  )
  fireEvent.press(r.getByTestId('delete'))
  expect(mockEvents).toEqual([
    ['toast', 'Chat deleted', {type: 'success'}],
    ['leave'],
  ])
  await r.unmountAsync()
})
it('preserves actual nested translated inviter header, accept receiver, and moderation gating', async () => {
  const convo = parseConvoView(base, alice.did)!
  const mark = jest.fn()
  const convoState: ConvoStateReady = {
    status: ConvoStatus.Ready,
    items: [],
    convo,
    relatedProfiles: new Map([[bob.did, bob]]),
    error: undefined,
    isFetchingHistory: false,
    hasAllHistory: true,
    deleteMessage: () => Promise.resolve(),
    sendMessage: () => {},
    fetchMessageHistory: () => Promise.resolve(),
    markConvoAccepted: mark,
    addReaction: () => Promise.resolve(),
    removeReaction: () => Promise.resolve(),
  }
  const r = await renderAsync(wrap(<ChatStatusInfo convoState={convoState} />))
  expect(r.getByText('Bob')).toBeTruthy()
  expect(r.getByText('badge')).toBeTruthy()
  expect(r.getByText(' added you')).toBeTruthy()
  expect(mockKnown.mock.calls.at(-1)![0]).toMatchObject({
    profile: bob,
    moderationOpts: mockOpts,
    minimal: true,
    showIfEmpty: true,
  })
  expect(mockAvatar.mock.calls.at(-1)![0]).toMatchObject({
    profile: bob,
    size: 42,
  })
  expect(mockBadges.mock.calls.at(-1)![0]).toMatchObject({
    profile: bob,
    size: 'sm',
  })
  expect(mockLeavePrompt).toHaveBeenCalled()
  fireEvent.press(r.getByLabelText('Accept chat request'))
  expect(mark.mock.contexts[0]).toBe(convoState)
  expect(mockPrecache).not.toHaveBeenCalled()
  expect(
    mockEvents.some(event => Array.isArray(event) && event[0] === 'navigate'),
  ).toBe(false)
  await r.unmountAsync()
  local.activate('de')
  globalI18n.load('de', de)
  globalI18n.activate('de')
  const german = await renderAsync(
    wrap(<ChatStatusInfo convoState={convoState} />),
  )
  expect(german.getByText('Bob')).toBeTruthy()
  expect(german.getByText('badge')).toBeTruthy()
  await german.unmountAsync()
  mockModeration = undefined
  const missing = await renderAsync(
    wrap(<ChatStatusInfo convoState={convoState} />),
  )
  expect(missing.queryByText('Bob')).toBeNull()
  await missing.unmountAsync()
})
it('preserves request threshold/plural labels and glass animation props in both locales', async () => {
  const onPress = jest.fn(),
    onDismiss = jest.fn()
  const expectedTranslation = local._.bind(local)
  for (const count of [1, 20, 21]) {
    mockGlass = count > 20
    const r = await renderAsync(
      wrap(
        <RequestStatus
          top={10}
          count={count}
          onPress={onPress}
          onDismiss={onDismiss}
        />,
      ),
    )
    const expected =
      count > 20
        ? expectedTranslation('J28jfP', {JOIN_REQUESTS_THRESHOLD: 20})
        : count === 1
          ? '1 new join request'
          : '20 new join requests'
    expect(r.getByText(expected)).toBeTruthy()
    expect(mockAnim.mock.calls.at(-1)![0]).toMatchObject({
      entering: {name: 'in', duration: 200, delay: 200},
      exiting: {name: 'out', duration: 200},
      style: [
        undefined,
        undefined,
        {top: mockGlass ? 18 : 34, left: 24, right: 24},
      ],
    })
    expect(mockGlassView.mock.calls.at(-1)![0]).toMatchObject({
      isInteractive: true,
      glassEffectStyle: 'regular',
      tintColor: '#aaa',
    })
    fireEvent.press(r.getByLabelText('View incoming requests'))
    fireEvent.press(r.getByLabelText('Close banner'))
    await r.unmountAsync()
  }
  expect(onPress).toHaveBeenCalledTimes(3)
  expect(onDismiss).toHaveBeenCalledTimes(3)
  local.activate('de')
  globalI18n.load('de', de)
  globalI18n.activate('de')
  const r = await renderAsync(
    wrap(
      <RequestStatus
        top={10}
        count={21}
        onPress={onPress}
        onDismiss={onDismiss}
      />,
    ),
  )
  expect(
    r.getByText(expectedTranslation('J28jfP', {JOIN_REQUESTS_THRESHOLD: 20})),
  ).toBeTruthy()
  await r.unmountAsync()
})
