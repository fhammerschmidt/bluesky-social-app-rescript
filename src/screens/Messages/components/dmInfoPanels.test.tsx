import {
  createContext,
  type PropsWithChildren,
  useContext as mockUseContext,
  useEffect,
  useRef as mockUseRef,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {getMain, XrpcResponseError} from '@atproto/lex'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {sanitizeHandle} from '#/lib/strings/handles'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {type ConvoWithDetails, parseConvoView} from '#/components/dms/util'
import {chat} from '#/lexicons'
import {
  InviteLinkDialogProvider,
  useInviteLinkDialog,
} from './InviteLinkDialogProvider'
import {MessagesListGroupInfoPanel} from './MessagesListGroupInfoPanel'
import {MessagesListInfoPanel} from './MessagesListInfoPanel'

const date = '2026-01-01T00:00:00.000Z'
const viewer = {
  did: 'did:plc:viewer' as const,
  handle: 'viewer.test' as const,
  displayName: 'Viewer',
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
const carol = {
  did: 'did:plc:carol' as const,
  handle: 'carol.test' as const,
  displayName: 'Carol',
  kind: {
    $type: 'chat.bsky.actor.defs#groupConvoMember' as const,
    role: 'standard' as const,
  },
}
const groupBase: chat.bsky.convo.defs.ConvoView = {
  id: 'g',
  rev: 'r',
  members: [viewer, alice, bob, carol],
  muted: false,
  unreadCount: 0,
  kind: {
    $type: 'chat.bsky.convo.defs#groupConvo',
    name: 'Group',
    createdAt: date,
    lockStatus: 'unlocked',
    memberCount: 4,
    memberLimit: 10,
    lockStatusModerationOverride: false,
  },
}
function group(
  members: chat.bsky.actor.defs.ProfileViewBasic[] = groupBase.members,
  locked = false,
  enabled = false,
) {
  const result = parseConvoView(
    {
      ...groupBase,
      members,
      kind: {
        ...groupBase.kind,
        $type: 'chat.bsky.convo.defs#groupConvo',
        name: 'Group',
        createdAt: date,
        lockStatus: locked ? 'locked' : 'unlocked',
        memberCount: members.length,
        memberLimit: 10,
        lockStatusModerationOverride: false,
        ...(enabled
          ? {
              joinLink: {
                code: 'AbC1234',
                createdAt: date,
                enabledStatus: 'enabled',
                joinRule: 'anyone',
                requireApproval: false,
              },
            }
          : {}),
      },
    },
    viewer.did,
  )
  if (result?.kind !== 'group') throw new Error('test group')
  return result
}
function direct(profile: chat.bsky.actor.defs.ProfileViewBasic) {
  const result = parseConvoView(
    {
      ...groupBase,
      members: [viewer, profile],
      kind: {$type: 'chat.bsky.convo.defs#directConvo'},
    },
    viewer.did,
  )
  if (result?.kind !== 'direct') throw new Error('test direct')
  return result
}
const opts: ModerationOpts = {
  userDid: viewer.did,
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
type Input = {
  account: {did: string} | undefined
  moderation: ModerationOpts | undefined
}
let input: Input = {account: viewer, moderation: opts}
const mockContext = createContext<Input>(input)
const mockEvents: unknown[] = []
const mockAvatar = jest.fn((_props: unknown) => {})
const mockBubbles = jest.fn((_props: unknown) => {})
const mockBadges = jest.fn((_props: unknown) => {})
const mockLabels = jest.fn((_props: unknown) => {})
const mockInvite = jest.fn(
  (_props: {
    control: DialogControlProps
    owner: unknown
    isOwner: boolean
  }) => {},
)
const mockLatest = jest.fn((_control: DialogControlProps | null) => {})
type AddOptions = {onSuccess: () => void; onError: (error: unknown) => void}
const mockAddOptions = jest.fn((_id: string, _options: AddOptions) => {})
const mockAdd = jest.fn((_params: unknown) => {})
type AddProps = {
  onAddMembers: (
    members: string[],
    profiles: chat.bsky.actor.defs.ProfileViewBasic[],
  ) => void
}
const mockAddFlow = jest.fn((_props: AddProps) => {})
const mockAx = {
  metric: (...args: unknown[]) => mockEvents.push(['metric', ...args]),
}
const mockNav = {
  navigate: (...args: unknown[]) => mockEvents.push(['navigate', ...args]),
}
let mockNextId = 0
const mockTheme = {atoms: {text_contrast_high: {color: '#111'}}}
const Probe = () => {
  const control = useInviteLinkDialog()
  useEffect(() => {
    mockLatest(control)
  }, [control])
  return <MockText>child</MockText>
}

jest.mock('#/alf', () => ({
  atoms: {},
  platform: (props: {default: unknown}) => props.default,
  useTheme: () => mockTheme,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockUseContext(mockContext).account}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockUseContext(mockContext).moderation,
}))
jest.mock('@react-navigation/native', () => ({useNavigation: () => mockNav}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (props: unknown) => {
    mockAvatar(props)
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
jest.mock('#/components/ProfileBadges', () => {
  const component = (props: unknown) => {
    mockBadges(props)
    return null
  }
  return {ProfileBadges: component, make: component}
})
jest.mock('#/components/ProfileCardMain', () => ({
  Labels: (props: unknown) => {
    mockLabels(props)
    return null
  },
}))
jest.mock('#/state/queries/messages/addGroupMembers', () => ({
  useAddGroupMembers: (id: string, options: AddOptions) => {
    mockAddOptions(id, options)
    return {mutate: mockAdd}
  },
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => {
    const ref = mockUseRef<DialogControlProps | undefined>(undefined)
    if (!ref.current) {
      const id = 'control-' + mockNextId++
      ref.current = {
        id,
        ref: {current: null},
        open: () => mockEvents.push(['open', id]),
        close: () => mockEvents.push(['close', id]),
      }
    }
    return ref.current
  },
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Handle: () => null,
}))
jest.mock('#/components/dms/AddMembersFlow', () => ({
  AddMembersFlow: (props: AddProps) => {
    mockAddFlow(props)
    return null
  },
}))
jest.mock('./InviteLinkDialog', () => ({
  InviteLinkDialog: (props: {
    control: DialogControlProps
    owner: unknown
    isOwner: boolean
  }) => {
    mockInvite(props)
    return null
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/logger', () => ({
  logger: {
    warn: jest.fn(),
    error: (...args: unknown[]) => mockEvents.push(['error', ...args]),
  },
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    children,
  }: PropsWithChildren<{label: string; onPress: () => void}>) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonIcon: () => null,
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/icons/SvgIconChainLink', () => ({
  ChainLink_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPerson', () => ({
  PersonPlus_Stroke2_Corner0_Rounded: () => null,
  Person_Stroke2_Corner2_Rounded: () => null,
}))
const local = setupI18n({locale: 'en', messages: {en, de}})
const wrap = (children: React.ReactNode) => (
  <I18nProvider i18n={local}>
    <mockContext.Provider value={input}>{children}</mockContext.Provider>
  </I18nProvider>
)
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockNextId = 0
  input = {account: viewer, moderation: opts}
  local.activate('en')
  globalI18n.load('en', en)
  globalI18n.activate('en')
})

it('preserves direct profile moderation, invalid handle routing and labeler avatar type', async () => {
  const profile = {
    ...alice,
    handle: 'handle.invalid' as const,
    associated: {labeler: true},
  }
  const screen = await renderAsync(
    wrap(<MessagesListInfoPanel convo={direct(profile)} />),
  )
  expect(screen.getByText('Alice')).toBeTruthy()
  expect(screen.getByText(sanitizeHandle(profile.handle, '@'))).toBeTruthy()
  expect(mockAvatar.mock.calls.at(-1)![0]).toMatchObject({
    type: 'labeler',
    size: 88,
  })
  expect(mockLabels.mock.calls.at(-1)![0]).toMatchObject({
    profile,
    moderationOpts: opts,
  })
  fireEvent.press(screen.getByLabelText('Go to user’s profile'))
  expect(mockEvents.at(-1)).toEqual([
    'navigate',
    'Profile',
    {name: profile.did},
  ])
  input = {...input, moderation: undefined}
  await screen.rerenderAsync(
    wrap(<MessagesListInfoPanel convo={direct(alice)} />),
  )
  expect(screen.queryByText('Alice')).toBeNull()
  fireEvent.press(screen.getByLabelText('Go to user’s profile'))
  expect(mockEvents.at(-1)).toEqual([
    'navigate',
    'Profile',
    {name: alice.handle},
  ])
})

it('preserves group names plural, owner/lock/invite eligibility and add-members error/close ordering', async () => {
  const screen = await renderAsync(
    wrap(<MessagesListGroupInfoPanel convo={group([viewer, alice])} />),
  )
  expect(screen.getByText('New chat with Alice')).toBeTruthy()
  await screen.rerenderAsync(
    wrap(<MessagesListGroupInfoPanel convo={group([viewer, alice, bob])} />),
  )
  expect(screen.getByText('New chat with Alice and Bob')).toBeTruthy()
  const full = group()
  await screen.rerenderAsync(wrap(<MessagesListGroupInfoPanel convo={full} />))
  expect(screen.getByText('New chat with Alice, Bob, and 2 more.')).toBeTruthy()
  expect(mockBubbles.mock.calls.at(-1)![0]).toMatchObject({
    animate: true,
    profiles: full.members,
  })
  expect(mockInvite.mock.calls.at(-1)![0].isOwner).toBe(true)
  act(() => local.activate('de'))
  expect(screen.getByText(/Alice.*Bob.*2/)).toBeTruthy()
  act(() => local.activate('en'))
  fireEvent.press(
    screen.getByLabelText('Click here to add people to this group chat'),
  )
  expect(mockEvents.at(-1)).toEqual(['open', 'control-0'])
  const members = [alice.did, bob.did]
  const profiles = [alice, bob]
  act(() => mockAddFlow.mock.calls.at(-1)![0].onAddMembers(members, profiles))
  expect(mockAdd.mock.calls.at(-1)![0]).toStrictEqual({members, profiles})
  const options = mockAddOptions.mock.calls.at(-1)![1]
  act(() => options.onSuccess())
  expect(mockEvents.slice(-2)).toEqual([
    ['metric', 'groupchat:owner:inviteMember', {convoId: 'g'}],
    ['close', 'control-0'],
  ])
  const err = new XrpcResponseError(
    getMain(chat.bsky.group.addMembers),
    new Response(JSON.stringify({error: 'BlockedSubject'}), {status: 400}),
    {encoding: 'application/json', body: {error: 'BlockedSubject'}},
  )
  act(() => options.onError(err))
  expect(mockEvents.slice(-2)).toEqual([
    ['error', 'Failed to add group chat members', {message: err}],
    [
      'toast',
      'Members could not be added because you have blocked one of the selected accounts.',
      {type: 'error'},
    ],
  ])
  await screen.rerenderAsync(
    wrap(
      <MessagesListGroupInfoPanel
        convo={group(groupBase.members, true, true)}
      />,
    ),
  )
  expect(screen.queryByText('Add people')).toBeNull()
  expect(screen.queryByText('Invite link')).toBeNull()
  input = {...input, account: alice}
  await screen.rerenderAsync(
    wrap(
      <MessagesListGroupInfoPanel
        convo={group(groupBase.members, false, false)}
      />,
    ),
  )
  expect(screen.queryByText('Invite link')).toBeNull()
  await screen.rerenderAsync(
    wrap(
      <MessagesListGroupInfoPanel
        convo={group(groupBase.members, false, true)}
      />,
    ),
  )
  expect(screen.queryByText('Add people')).toBeNull()
  fireEvent.press(
    screen.getByLabelText(
      'Click here to view the invite link for this group chat',
    ),
  )
  expect(mockEvents.at(-1)).toEqual(['open', 'control-1'])
})

it('preserves the shared invite control identity, owner status and unavailable context fallback', async () => {
  const renderPanel = (convo: ConvoWithDetails | undefined) =>
    wrap(
      <InviteLinkDialogProvider convo={convo}>
        <Probe />
      </InviteLinkDialogProvider>,
    )
  const screen = await renderAsync(renderPanel(undefined))
  expect(screen.getByText('child')).toBeTruthy()
  expect(mockLatest.mock.calls.at(-1)![0]).toBeNull()
  await screen.rerenderAsync(renderPanel(direct(alice)))
  expect(mockLatest.mock.calls.at(-1)![0]).toBeNull()
  await screen.rerenderAsync(renderPanel(group()))
  const invite = mockInvite.mock.calls.at(-1)![0]
  expect(mockLatest.mock.calls.at(-1)![0]).toBe(invite.control)
  expect(invite.owner).toBe(viewer)
  expect(invite.isOwner).toBe(true)
  input = {...input, account: bob}
  await screen.rerenderAsync(renderPanel(group()))
  expect(mockInvite.mock.calls.at(-1)![0].isOwner).toBe(false)
  expect(mockLatest.mock.calls.at(-1)![0]).toBe(invite.control)
  input = {...input, moderation: undefined}
  await screen.rerenderAsync(renderPanel(group()))
  expect(mockLatest.mock.calls.at(-1)![0]).toBeNull()
})
