import {
  createContext,
  type PropsWithChildren,
  useContext as mockUseContext,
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
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type ChatInvitePreview} from '#/state/queries/join-links'
import {chat} from '#/lexicons'
import {GroupChatJoinDialog} from './GroupChatJoinDialog'

const owner = {
  did: 'did:plc:owner' as const,
  handle: 'owner.test' as const,
  displayName: 'Owner',
}
const date = '2026-01-01T00:00:00.000Z'
const preview = {
  $type: 'chat.bsky.group.defs#joinLinkPreviewView',
  code: 'AbC1234',
  name: 'Group',
  owner,
  convoId: 'group',
  memberCount: 1,
  memberLimit: 2,
  requireApproval: false,
  joinRule: 'anyone',
} satisfies ChatInvitePreview
const convo: chat.bsky.convo.defs.ConvoView = {
  id: 'group',
  rev: 'r',
  members: [owner],
  muted: false,
  unreadCount: 0,
  kind: {
    $type: 'chat.bsky.convo.defs#groupConvo',
    name: 'Group',
    createdAt: date,
    lockStatus: 'unlocked',
    memberCount: 1,
    memberLimit: 2,
    lockStatusModerationOverride: false,
  },
}
const moderation: ModerationOpts = {
  userDid: 'did:plc:viewer',
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
type QueryState = {
  data?: {joinLinkPreviews: ChatInvitePreview[]}
  error: Error | null
  isLoading: boolean
}
type Input = {
  query: QueryState
  code?: string
  moderation?: ModerationOpts
  hasSession: boolean
  joinPending: boolean
  withdrawPending: boolean
}
let input: Input = {
  query: {isLoading: true, error: null},
  code: preview.code,
  moderation,
  hasSession: true,
  joinPending: false,
  withdrawPending: false,
}
const mockContext = createContext<Input>(input)
const mockEvents: unknown[] = []
let mockCloseCallback: (() => void) | undefined
const mockControl = {
  close: (callback?: () => void) => {
    mockEvents.push(['close'])
    mockCloseCallback = callback
  },
}
const mockClient = {}
const mockNavigation = {
  navigate: (...args: unknown[]) => mockEvents.push(['navigate', ...args]),
}
const mockAx = {
  metric: (...args: unknown[]) => mockEvents.push(['metric', ...args]),
}
const mockQuery = jest.fn((_props: unknown) => {})
const mockAvatar = jest.fn((_props: unknown) => {})
const mockBadges = jest.fn((_props: unknown) => {})
type JoinResult = {status: string; convo?: {id: string}}
type JoinOptions = {
  onSuccess: (data: JoinResult) => void
  onError: (error: unknown) => void
}
type WithdrawOptions = {
  onSuccess: () => void
  onError: (error: unknown) => void
}
const mockJoinOpts = jest.fn((_props: JoinOptions) => {})
const mockWithdrawOpts = jest.fn((_props: WithdrawOptions) => {})
const mockJoin = (...args: unknown[]) => mockEvents.push(['join', ...args])
const mockWithdraw = (...args: unknown[]) =>
  mockEvents.push(['withdraw', ...args])
const mockTheme = {
  atoms: {text: {color: '#111'}, text_contrast_high: {color: '#333'}},
  palette: {primary_500: '#555', contrast_1000: '#000'},
}

jest.mock('#/alf', () => ({
  atoms: {},
  web: (props: unknown) => props,
  useTheme: () => mockTheme,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockUseContext(mockContext).hasSession}),
}))
jest.mock('#/state/preferences/moderation-opts', () => ({
  useModerationOpts: () => mockUseContext(mockContext).moderation,
}))
jest.mock('#/components/intents/IntentDialogs', () => ({
  useIntentDialogs: () => ({
    groupChatJoinDialogControl: mockControl,
    groupChatJoinState: {code: mockUseContext(mockContext).code},
  }),
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockClient}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/state/queries/join-links', () => ({
  useJoinLinkPreviewsQuery: (props: unknown) => {
    mockQuery(props)
    return mockUseContext(mockContext).query
  },
  setJoinLinkPreviewRequestedForCode: (...args: unknown[]) =>
    mockEvents.push(['requested', ...args]),
  invalidateJoinLinkPreviewsForCode: (...args: unknown[]) => {
    mockEvents.push(['invalidate', ...args])
    return Promise.resolve()
  },
}))
jest.mock('#/state/queries/messages/request-join-group-chat', () => ({
  useRequestJoinGroupChat: (options: JoinOptions) => {
    mockJoinOpts(options)
    return {
      mutate: mockJoin,
      isPending: mockUseContext(mockContext).joinPending,
    }
  },
}))
jest.mock('#/state/queries/messages/withdraw-join-group-chat', () => ({
  useWithdrawJoinGroupChatRequest: (options: WithdrawOptions) => {
    mockWithdrawOpts(options)
    return {
      mutate: mockWithdraw,
      isPending: mockUseContext(mockContext).withdrawPending,
    }
  },
}))
jest.mock('#/components/Dialog', () => ({
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  ScrollableInner: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
  Handle: () => null,
  Close: () => null,
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/logger', () => ({
  logger: {warn: (...args: unknown[]) => mockEvents.push(['warn', ...args])},
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockText>spinner</MockText>,
}))
jest.mock('#/components/AvatarBubbles', () => {
  const component = (props: unknown) => {
    mockAvatar(props)
    return null
  }
  return {AvatarBubbles: component, make: component}
})
jest.mock('#/components/ProfileBadges', () => {
  const component = (props: unknown) => {
    mockBadges(props)
    return null
  }
  return {ProfileBadges: component, make: component}
})
jest.mock('#/components/Link', () => ({
  InlineLinkText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/lib/routes/links', () => ({makeProfileLink: () => '/owner'}))
jest.mock('#/components/Button', () => ({
  Button: (
    props: PropsWithChildren<{
      label: string
      accessibilityHint: string
      onPress: () => void
      disabled?: boolean
      testID?: string
    }>,
  ) => (
    <MockPressable
      accessibilityLabel={props.label}
      accessibilityHint={props.accessibilityHint}
      onPress={props.onPress}
      disabled={props.disabled}
      testID={props.testID}>
      {props.children}
    </MockPressable>
  ),
  ButtonIcon: () => null,
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/icons/SvgIconArrow', () => ({
  ArrowRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconArrowBoxRight', () => ({
  ArrowBoxRight_Stroke2_Corner3_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconChainLink', () => ({
  ChainLinkBroken_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPerson', () => ({
  PersonGroup_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconRaisingHand', () => ({
  RaisingHand4Finger_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconWarning', () => ({
  Warning_Stroke2_Corner0_Rounded: () => null,
}))

const local = setupI18n({locale: 'en', messages: {en, de}})
const wrap = () => (
  <I18nProvider i18n={local}>
    <mockContext.Provider value={input}>
      <GroupChatJoinDialog />
    </mockContext.Provider>
  </I18nProvider>
)
const setPreview = (value: ChatInvitePreview) => {
  input = {
    ...input,
    query: {isLoading: false, error: null, data: {joinLinkPreviews: [value]}},
  }
}
const joinOptions = () => mockJoinOpts.mock.calls.at(-1)![0]
const withdrawOptions = () => mockWithdrawOpts.mock.calls.at(-1)![0]
function responseError(method: Procedure | Query, error: string) {
  return new XrpcResponseError(
    method,
    new Response(JSON.stringify({error}), {status: 400}),
    {encoding: 'application/json', body: {error}},
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockCloseCallback = undefined
  input = {
    query: {isLoading: true, error: null},
    code: preview.code,
    moderation,
    hasSession: true,
    joinPending: false,
    withdrawPending: false,
  }
  local.activate('en')
  globalI18n.load('en', en)
  globalI18n.activate('en')
})

it('preserves actual query, one-time metric, fallback states, join/withdraw policies and deferred navigation', async () => {
  const screen = await renderAsync(wrap())
  expect(screen.getByText('spinner')).toBeTruthy()
  expect(mockQuery.mock.calls.at(-1)![0]).toStrictEqual({
    codes: [preview.code],
    hasSession: true,
    staleTime: 0,
  })
  expect(mockEvents).toEqual([
    ['metric', 'groupchat:landingPage:view', {hasSession: true}],
  ])
  input = {
    ...input,
    query: {
      isLoading: false,
      error: new Error('test'),
      data: {joinLinkPreviews: [preview]},
    },
  }
  await screen.rerenderAsync(wrap())
  expect(screen.getByText('This invite link is invalid')).toBeTruthy()
  setPreview(preview)
  await screen.rerenderAsync(wrap())
  expect(screen.getByText('Group')).toBeTruthy()
  expect(screen.getByText('1/2 members')).toBeTruthy()
  expect(screen.getByText('Owner')).toBeTruthy()
  fireEvent.press(screen.getByTestId('joinButton'))
  expect(mockEvents.at(-1)).toEqual(['join', {code: preview.code}])
  setPreview({
    ...preview,
    requireApproval: true,
    memberCount: 2,
    viewer: {requestedAt: date},
    joinRule: 'followedByOwner',
  })
  await screen.rerenderAsync(wrap())
  expect(screen.getByText('This chat is full')).toBeTruthy()
  expect(screen.getByTestId('joinButton')).toBeDisabled()
  setPreview({
    ...preview,
    requireApproval: true,
    viewer: {requestedAt: date},
    joinRule: 'followedByOwner',
  })
  await screen.rerenderAsync(wrap())
  expect(
    screen.getByText('Only people the chat owner follows can join'),
  ).toBeTruthy()
  expect(screen.getByTestId('joinButton')).toBeDisabled()
  setPreview({
    ...preview,
    requireApproval: true,
    viewer: {requestedAt: date},
    joinRule: 'followedByOwner',
    owner: {
      ...owner,
      viewer: {followedBy: 'at://did:plc:owner/app.bsky.graph.follow/f'},
    },
  })
  await screen.rerenderAsync(wrap())
  expect(screen.getByText('Rescind request')).toBeTruthy()
  fireEvent.press(screen.getByTestId('joinButton'))
  expect(mockEvents.at(-1)).toEqual(['withdraw', {convoId: 'group'}])
  input = {...input, withdrawPending: true}
  await screen.rerenderAsync(wrap())
  expect(screen.getByTestId('joinButton')).toBeDisabled()
  setPreview({...preview, convo})
  await screen.rerenderAsync(wrap())
  mockEvents.length = 0
  fireEvent.press(screen.getByTestId('openButton'))
  expect(mockEvents).toEqual([['close']])
  act(() => mockCloseCallback?.())
  expect(mockEvents).toEqual([
    ['close'],
    ['navigate', 'MessagesConversation', {conversation: 'group'}],
  ])
})

it('preserves exact mutation success, cache update, raw deferred data read, logger and toast ordering', async () => {
  setPreview(preview)
  await renderAsync(wrap())
  mockEvents.length = 0
  act(() => joinOptions().onSuccess({status: 'pending'}))
  expect(mockEvents).toEqual([
    ['requested', mockClient, preview.code, true],
    ['metric', 'groupchat:inviteLink:redeem', {}],
    ['close'],
  ])
  act(() => mockCloseCallback?.())
  expect(mockEvents.at(-1)).toEqual([
    'toast',
    'Access requested! The group owner will review your request.',
  ])
  mockEvents.length = 0
  const result = {status: 'joined', convo: {id: 'group'}}
  act(() => joinOptions().onSuccess(result))
  expect(mockEvents).toEqual([
    ['invalidate', mockClient, preview.code],
    ['metric', 'groupchat:inviteLink:redeem', {}],
    ['close'],
  ])
  result.convo.id = 'updated'
  act(() => mockCloseCallback?.())
  expect(mockEvents.slice(-2)).toEqual([
    ['toast', 'Successfully joined the group chat!'],
    ['navigate', 'MessagesConversation', {conversation: 'updated'}],
  ])
  mockEvents.length = 0
  act(() => joinOptions().onSuccess({status: 'joined'}))
  expect(mockEvents).toStrictEqual([
    [
      'warn',
      'Request to join group chat returned no convo ID',
      {status: 'joined', convoId: undefined},
    ],
  ])
  mockEvents.length = 0
  act(() => withdrawOptions().onSuccess())
  expect(mockEvents).toEqual([
    ['requested', mockClient, preview.code, false],
    ['close'],
  ])
  act(() => mockCloseCallback?.())
  expect(mockEvents.at(-1)).toEqual(['toast', 'Join request rescinded.'])
})

it('matches only the real method-specific XRPC errors and preserves translated error/metric behavior', async () => {
  setPreview({...preview, convo})
  const screen = await renderAsync(wrap())
  mockEvents.length = 0
  const request = getMain(chat.bsky.group.requestJoin)
  const withdraw = getMain(chat.bsky.group.withdrawJoinRequest)
  const cases = [
    ['ConvoLocked', 'This conversation is locked.'],
    ['FollowRequired', 'Only followers can join this group chat.'],
    ['InvalidCode', 'Invalid group chat code.'],
    ['LinkDisabled', 'This invite link has been disabled.'],
    ['MemberLimitReached', 'The member limit has been reached.'],
    [
      'UserKicked',
      'You have been previously removed from this group and can’t join it using this link.',
    ],
  ]
  for (const [code, expected] of cases) {
    act(() => joinOptions().onError(responseError(request, code)))
    expect(mockEvents.at(-1)).toEqual(['toast', expected])
  }
  expect(mockEvents).toContainEqual([
    'metric',
    'groupchat:join:memberLimitReached',
    {convoId: 'group'},
  ])
  act(() => joinOptions().onError(responseError(withdraw, 'ConvoLocked')))
  expect(mockEvents.at(-1)).toEqual([
    'toast',
    'Failed to join the group chat. Please try again.',
  ])
  act(() => joinOptions().onError(new Error('Network request failed')))
  expect(mockEvents.at(-1)).toEqual([
    'toast',
    'There was a problem with your internet connection, please try again',
  ])
  act(() =>
    withdrawOptions().onError(responseError(withdraw, 'InvalidJoinRequest')),
  )
  expect(mockEvents.at(-1)).toEqual(['toast', 'Invalid rescind request.'])
  act(() =>
    withdrawOptions().onError(responseError(request, 'InvalidJoinRequest')),
  )
  expect(mockEvents.at(-1)).toEqual([
    'toast',
    'Failed to rescind your request. Please try again.',
  ])
  act(() => local.activate('de'))
  expect(screen.getByText('1/2 Mitglieder')).toBeTruthy()
})
