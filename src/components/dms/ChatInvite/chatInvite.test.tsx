import {
  createContext,
  type PropsWithChildren,
  useContext as mockUseContext,
  useEffect,
} from 'react'
import {Pressable as MockPressable, Text as MockText} from 'react-native'
import {type Unknown$Type} from '@atproto/lex'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type ChatInvitePreview} from '#/state/queries/join-links'
import {type chat} from '#/lexicons'
import {
  Card,
  type ChatInviteContextValue,
  JoinButton,
  Loading,
  Root,
  Unavailable,
  useChatInvite,
} from '../ChatInvite'

const date = '2026-01-01T00:00:00.000Z'
const owner = {
  did: 'did:plc:owner' as const,
  handle: 'owner.test' as const,
  displayName: 'Owner',
}
const base = {
  $type: 'chat.bsky.group.defs#joinLinkPreviewView',
  code: 'AbC1234',
  name: 'Group',
  owner,
  convoId: 'group',
  joinRule: 'anyone',
  memberCount: 1,
  memberLimit: 2,
  requireApproval: false,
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
type Query = {
  data?: {joinLinkPreviews: ChatInvitePreview[]}
  error: Error | null
  isPending: boolean
}
let query: Query = {isPending: true, error: null}
let hasSession = true
const mockInputs = createContext<{query: Query; hasSession: boolean}>({
  query,
  hasSession,
})
const mockQuery = jest.fn((_props: unknown) => {})
const mockEvents: unknown[] = []
const mockNavigation = {
  push: (...args: unknown[]) => mockEvents.push(['navigate', ...args]),
}
const mockControl = {open: () => mockEvents.push(['open'])}
const mockJoin = (...args: unknown[]) =>
  mockEvents.push(['join-state', ...args])
const mockCopy = jest.fn((value: string) => {
  mockEvents.push(['copy', value])
  return Promise.resolve(true)
})
const mockAvatar = jest.fn((_props: {profiles: unknown[]; count: number}) => {})
const mockBadges = jest.fn((_props: unknown) => {})
const mockButton = jest.fn((_props: unknown) => {})
const mockIcons = jest.fn((_props: unknown) => {})
const mockTheme = {
  atoms: {
    text: {color: '#111'},
    text_contrast_high: {color: '#333'},
    text_contrast_medium: {color: '#555'},
  },
}
const mockLatest = jest.fn((_state: ChatInviteContextValue) => {})
const latest = () => mockLatest.mock.calls.at(-1)![0]
const Probe = () => {
  const state = useChatInvite()
  useEffect(() => {
    mockLatest(state)
  }, [state])
  return <MockText>{state.status}</MockText>
}

jest.mock('#/alf', () => ({atoms: {}, useTheme: () => mockTheme}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockUseContext(mockInputs).hasSession}),
}))
jest.mock('#/state/queries/join-links', () => ({
  useJoinLinkPreviewsQuery: (props: unknown) => {
    mockQuery(props)
    return mockUseContext(mockInputs).query
  },
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/components/intents/IntentDialogs', () => ({
  useIntentDialogs: () => ({
    groupChatJoinDialogControl: mockControl,
    setGroupChatJoinState: mockJoin,
  }),
}))
jest.mock('expo-clipboard', () => ({
  setStringAsync: (value: string) => mockCopy(value),
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockText>spinner</MockText>,
}))
jest.mock('#/components/AvatarBubbles', () => {
  const component = (props: {profiles: unknown[]; count: number}) => {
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
      disabled: boolean
      testID?: string
    }>,
  ) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint={props.accessibilityHint}
        onPress={props.onPress}
        disabled={props.disabled}
        testID={props.testID}>
        {props.children}
      </MockPressable>
    )
  },
  ButtonIcon: (props: unknown) => {
    mockIcons(props)
    return null
  },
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
  ChainLink_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconCheck', () => ({
  Check_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconRaisingHand', () => ({
  RaisingHand4Finger_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconWarning', () => ({
  Warning_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/logger', () => ({logger: {warn: jest.fn()}}))

const locale = setupI18n({locale: 'en', messages: {en, de}})
const wrap = (
  children: React.ReactNode,
  props: {
    currentConvoId?: string
    initialPreview?: ChatInvitePreview
    hasFixedHeight?: boolean
  } = {},
) => (
  <I18nProvider i18n={locale}>
    <mockInputs.Provider value={{query, hasSession}}>
      <Root
        code={base.code}
        hasFixedHeight={props.hasFixedHeight ?? false}
        initialPreview={props.initialPreview}
        currentConvoId={props.currentConvoId}>
        <Probe />
        {children}
      </Root>
    </mockInputs.Provider>
  </I18nProvider>
)
const setPreview = (preview?: ChatInvitePreview) => {
  query = {
    isPending: false,
    error: null,
    data: {joinLinkPreviews: preview ? [preview] : []},
  }
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  query = {isPending: true, error: null}
  hasSession = true
  locale.activate('en')
  globalI18n.load('en', en)
  globalI18n.activate('en')
})

it('preserves actual query seed and status precedence for open-union previews', async () => {
  const screen = await renderAsync(wrap(<Loading />, {initialPreview: base}))
  expect(screen.getByText('loading')).toBeTruthy()
  expect(screen.getByText('spinner')).toBeTruthy()
  expect(mockQuery.mock.calls.at(-1)![0]).toStrictEqual({
    codes: [base.code],
    hasSession: true,
    initialData: {joinLinkPreviews: [base]},
  })
  expect(latest().preview).toBeUndefined()
  query = {isPending: true, error: new Error('test')}
  await screen.rerenderAsync(wrap(<Unavailable />))
  expect(latest().status).toBe('loading')
  query = {
    isPending: false,
    error: new Error('test'),
    data: {joinLinkPreviews: [base]},
  }
  await screen.rerenderAsync(wrap(<Unavailable />))
  expect(latest().status).toBe('error')
  expect(latest().preview).toBe(base)
  expect(latest().action?.label).toBe('Join')
  setPreview({$type: 'chat.bsky.group.defs#futurePreview' as Unknown$Type})
  hasSession = false
  await screen.rerenderAsync(wrap(<Unavailable />))
  expect(latest().status).toBe('unavailable')
  expect(latest().action).toBeUndefined()
  expect(screen.getByText('Chat invite link no longer available')).toBeTruthy()
  expect(mockQuery.mock.calls.at(-1)![0]).toStrictEqual({
    codes: [base.code],
    hasSession: false,
    initialData: undefined,
  })
})

it('preserves join policy precedence, requested-but-enabled state, navigation and clipboard order', async () => {
  setPreview(base)
  const intercept = () => mockEvents.push(['intercept'])
  const children = <JoinButton onPress={intercept} />
  const screen = await renderAsync(wrap(children))
  expect(latest().action).toMatchObject({
    label: 'Join',
    disabled: false,
    side: 'left',
    color: 'primary',
  })
  fireEvent.press(screen.getByLabelText('Join'))
  expect(mockEvents).toEqual([
    ['intercept'],
    ['join-state', {code: base.code}],
    ['open'],
  ])
  setPreview({
    ...base,
    requireApproval: true,
    memberCount: 2,
    viewer: {requestedAt: date},
    joinRule: 'followedByOwner',
  })
  await screen.rerenderAsync(wrap(children))
  expect(latest().action).toMatchObject({
    label: 'This chat is full',
    disabled: true,
    color: 'secondary',
  })
  setPreview({
    ...base,
    requireApproval: true,
    viewer: {requestedAt: date},
    joinRule: 'followedByOwner',
  })
  await screen.rerenderAsync(wrap(children))
  expect(latest().action).toMatchObject({
    label: 'Only people the chat owner follows can join',
    disabled: true,
  })
  setPreview({
    ...base,
    requireApproval: true,
    viewer: {requestedAt: date},
    joinRule: 'followedByOwner',
    owner: {
      ...owner,
      viewer: {followedBy: 'at://did:plc:owner/app.bsky.graph.follow/f'},
    },
  })
  await screen.rerenderAsync(wrap(children))
  expect(latest().action).toMatchObject({
    label: 'Requested',
    disabled: false,
    color: 'secondary',
  })
  setPreview({...base, convo})
  await screen.rerenderAsync(wrap(children))
  expect(latest().action).toMatchObject({
    label: 'Open chat',
    side: 'right',
    disabled: false,
  })
  mockEvents.length = 0
  fireEvent.press(screen.getByLabelText('Open chat'))
  expect(mockEvents).toEqual([
    ['intercept'],
    ['navigate', 'MessagesConversation', {conversation: convo.id}],
  ])
  await screen.rerenderAsync(wrap(children, {currentConvoId: convo.id}))
  expect(latest().action).toMatchObject({
    label: 'Copy link',
    side: 'left',
    disabled: false,
  })
  mockEvents.length = 0
  fireEvent.press(screen.getByLabelText('Copy link'))
  expect(mockEvents).toEqual([
    ['intercept'],
    ['copy', 'https://bsky.app/chat/AbC1234'],
    ['toast', 'Copied to clipboard', {type: 'success'}],
  ])
})

it('renders original member count plural and component placeholders, raw avatars and locale changes', async () => {
  setPreview({...base, memberLimit: 1})
  const screen = await renderAsync(wrap(<Card size="small" />))
  expect(screen.getByText('Group')).toBeTruthy()
  expect(screen.getByText('1/1 member')).toBeTruthy()
  expect(screen.getByText('Owner')).toBeTruthy()
  expect(mockAvatar.mock.calls.at(-1)![0].profiles[0]).toBe(owner)
  expect(mockBadges.mock.calls.at(-1)![0]).toMatchObject({
    profile: owner,
    size: 'sm',
    allowFontScaling: true,
  })
  setPreview({...base, convo})
  await screen.rerenderAsync(
    wrap(<Card size="large" />, {hasFixedHeight: true}),
  )
  expect(screen.getByText('1/2 members')).toBeTruthy()
  expect(mockAvatar.mock.calls.at(-1)![0].profiles).toBe(convo.members)
  expect(mockBadges.mock.calls.at(-1)![0]).toMatchObject({
    allowFontScaling: false,
  })
  act(() => {
    locale.activate('de')
  })
  expect(screen.getByText('1/2 Mitglieder')).toBeTruthy()
  setPreview({$type: 'chat.bsky.group.defs#futurePreview' as Unknown$Type})
  await screen.rerenderAsync(wrap(<Card size="small" />))
  expect(screen.queryByText('Group')).toBeNull()
})
