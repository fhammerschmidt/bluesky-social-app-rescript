import {type PropsWithChildren} from 'react'
import {
  Keyboard,
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {
  moderateProfile,
  type ModerationCause,
  type ModerationOpts,
} from '@bsky/sdk/moderation'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {castAsShadow} from '#/state/cache/types'
import {type DialogControlProps} from '#/components/Dialog'
import {type app, type chat} from '#/lexicons'
import {ConvoMenu} from './ConvoMenu'
import {MessagesListHeader} from './MessagesListHeader'
import {type ConvoWithDetails, parseConvoView} from './util'

const date = '2026-01-01T12:00:00Z' as const
const alice = {
  did: 'did:plc:alice' as const,
  handle: 'alice.test' as const,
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
const group = {
  id: 'g',
  rev: 'r',
  muted: false,
  unreadCount: 0,
  members: [alice, bob],
  kind: {
    $type: 'chat.bsky.convo.defs#groupConvo',
    name: 'Alpha team',
    createdAt: date,
    lockStatus: 'unlocked',
    memberCount: 2,
    memberLimit: 10,
    lockStatusModerationOverride: false,
  },
} satisfies chat.bsky.convo.defs.ConvoView
const direct: chat.bsky.convo.defs.ConvoView = {
  ...group,
  id: 'd',
  kind: {$type: 'chat.bsky.convo.defs#directConvo'},
  members: [
    {...alice, kind: {$type: 'chat.bsky.actor.defs#directConvoMember'}},
    {...bob, kind: {$type: 'chat.bsky.actor.defs#directConvoMember'}},
  ],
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
let mockSplit = false
let mockGlass = false
let mockDetails: app.bsky.actor.defs.ProfileViewDetailed | undefined = {
  did: bob.did,
  handle: bob.handle,
  displayName: 'Bob',
  pronouns: ' he/him ',
}
let mockConvoData: {muted: boolean} | undefined
const mockTheme = {
  atoms: {
    bg_contrast_25: {backgroundColor: '#aaa'},
    text_contrast_high: {color: '#111'},
    text_contrast_medium: {color: '#777'},
  },
  palette: {contrast_600: '#666'},
}
const mockEvents: unknown[] = []
const mockQuery = {}
const mockCache = jest.fn((...args: unknown[]) =>
  mockEvents.push(['cache', ...args]),
)
const mockToast = jest.fn((...args: unknown[]) =>
  mockEvents.push(['toast', ...args]),
)
const mockMark = jest.fn((params: unknown) => mockEvents.push(['read', params]))
const mockMute = jest.fn((params: unknown) => mockEvents.push(['mute', params]))
type MuteOptions = {
  onSuccess: (data: {convo: {muted: boolean}}) => void
  onError: () => void
}
const mockMuteOptions = jest.fn((_id: string, _options: MuteOptions) => {})
const mockBlock = jest.fn(() => {
  mockEvents.push(['block'])
  return Promise.resolve()
})
const mockUnblock = jest.fn(() => {
  mockEvents.push(['unblock'])
  return Promise.resolve()
})
const mockControls: DialogControlProps[] = []
const mockMakeControl = () => {
  const id = 'control' + mockControls.length
  const control: DialogControlProps = {
    id,
    ref: {current: null},
    open: () => {
      mockEvents.push(['open', id])
    },
    close: jest.fn(),
  }
  mockControls.push(control)
  return control
}
const mockNavigation = {
  navigate: (...args: unknown[]) => mockEvents.push(['navigate', ...args]),
}
const mockRawSymbol = Symbol('menu')
const mockTriggerMethod = jest.fn(function (this: unknown) {
  mockEvents.push(['trigger', this])
})
const mockRawProps = {
  accessibilityLabel: 'Open',
  onPress: mockTriggerMethod,
  [mockRawSymbol]: 'marker',
  id: 'native',
  style: 'discarded',
  label: 'override',
}
type MenuItemProps = PropsWithChildren<{
  label: string
  onPress: () => void
  destructive?: boolean
}>
const mockItem = jest.fn((_props: MenuItemProps) => {})
type RawButtonProps = PropsWithChildren<{
  label: string
  onPress: () => void
  [mockRawSymbol]?: unknown
}>
const mockButton = jest.fn((_props: RawButtonProps) => {})
const mockReport = jest.fn(
  (_props: {subject: unknown; onAfterSubmit: () => void}) => {},
)
const mockBlocked = jest.fn((_props: {listBlocks: unknown}) => {})
const mockAfter = jest.fn((_props: unknown) => {})
const mockAfterGroup = jest.fn((_props: unknown) => {})
const mockLeave = jest.fn((_props: unknown) => {})
const mockHeader = jest.fn(
  (_props: PropsWithChildren<{noBottomBorder: boolean}>) => {},
)
const mockAvatar = jest.fn((_props: unknown) => {})
const mockBubbles = jest.fn((_props: unknown) => {})
const mockLink = jest.fn(
  (_props: PropsWithChildren<{label: string; to: unknown}>) => {},
)
const mockBadges = jest.fn((_props: unknown) => {})
jest.mock('#/alf', () => ({
  atoms: {},
  platform: ({default: value}: {default: unknown}) => value,
  useTheme: () => mockTheme,
  web: () => null,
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
jest.mock(
  '#/screens/Messages/components/splitView/MessagesSplitViewContext',
  () => ({
    useIsWithinSplitView: () => ({isWithinSplitView: mockSplit}),
  }),
)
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
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: () => ({data: mockDetails}),
  unstableCacheProfileView: (...args: unknown[]) => mockCache(...args),
  useProfileBlockMutationQueue: () => [mockBlock, mockUnblock],
}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockQuery}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/state/queries/messages/conversationQueries', () => ({
  useConvoQuery: () => ({data: mockConvoData}),
  useMarkAsReadMutation: () => ({mutate: mockMark}),
}))
jest.mock('#/state/queries/messages/muteConversation', () => ({
  useMuteConvo: (id: string, options: MuteOptions) => {
    mockMuteOptions(id, options)
    return {mutate: mockMute}
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => mockMakeControl(),
}))
jest.mock('#/components/Menu', () => ({
  Root: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Trigger: ({
    children,
  }: {
    children: (trigger: {props: typeof mockRawProps}) => React.ReactNode
  }) => children({props: mockRawProps}),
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
  Divider: () => null,
}))
jest.mock('#/components/Button', () => ({
  Button: (props: RawButtonProps) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {props.children}
      </MockPressable>
    )
  },
  ButtonIcon: () => null,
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
jest.mock('#/components/dms/BlockedByListDialog', () => ({
  BlockedByListDialog: (props: {listBlocks: unknown}) => {
    mockBlocked(props)
    return null
  },
}))
jest.mock('#/components/dms/LeaveConvoPrompt', () => ({
  LeaveConvoPrompt: (props: unknown) => {
    mockLeave(props)
    return null
  },
}))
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
jest.mock('#/components/Layout', () => ({
  Header: {
    Outer: (props: PropsWithChildren<{noBottomBorder: boolean}>) => {
      mockHeader(props)
      return <MockView>{props.children}</MockView>
    },
    BackButton: () => <MockText>back</MockText>,
    Slot: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  },
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  PreviewableUserAvatar: (props: unknown) => {
    mockAvatar(props)
    return null
  },
}))
jest.mock('#/components/AvatarBubbles', () => ({
  AvatarBubbles: (props: unknown) => {
    mockBubbles(props)
    return null
  },
}))
jest.mock('#/components/ProfileBadges', () => ({
  ProfileBadges: (props: unknown) => {
    mockBadges(props)
    return null
  },
  make: (props: unknown) => {
    mockBadges(props)
    return null
  },
}))
jest.mock('#/components/Link', () => ({
  Link: (props: PropsWithChildren<{label: string; to: unknown}>) => {
    mockLink(props)
    return <MockView>{props.children}</MockView>
  },
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
const i18n = setupI18n({locale: 'en', messages: {en}})
const renderMenu = (
  convo: ConvoWithDetails,
  options: {
    hideTrigger?: boolean
    listBlocks?: ModerationCause[]
    userBlock?: ModerationCause
    deleted?: boolean
  } = {},
) =>
  renderAsync(
    <I18nProvider i18n={i18n}>
      <ConvoMenu
        convo={convo}
        currentScreen="conversation"
        profile={castAsShadow(
          options.deleted ? {...bob, handle: 'missing.invalid' as const} : bob,
        )}
        showMarkAsRead
        hideTrigger={options.hideTrigger}
        blockInfo={{
          listBlocks: options.listBlocks ?? [],
          userBlock: options.userBlock,
        }}
      />
    </I18nProvider>,
  )
const renderHeader = (convo?: ConvoWithDetails) =>
  renderAsync(
    <I18nProvider i18n={i18n}>
      <MessagesListHeader convo={convo} />
    </I18nProvider>,
  )
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockControls.length = 0
  mockConvoData = undefined
  mockSplit = false
  mockGlass = false
  mockModeration = mockOpts
  mockDetails = {
    did: bob.did,
    handle: bob.handle,
    displayName: 'Bob',
    pronouns: ' he/him ',
  }
  jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {
    mockEvents.push(['dismiss'])
  })
})
afterEach(() => jest.restoreAllMocks())

it('preserves open trigger spread, keyboard/receiver order, direct report and mutation targets', async () => {
  const convo = parseConvoView(direct, alice.did)!
  const r = await renderMenu(convo)
  const trigger = mockButton.mock.calls.at(-1)![0]
  expect(trigger.label).toBe('override')
  expect(trigger[mockRawSymbol]).toBe('marker')
  fireEvent.press(r.getByLabelText('override'))
  expect(mockEvents).toEqual([['dismiss'], ['trigger', mockRawProps]])
  fireEvent.press(r.getByLabelText('Mark as read'))
  fireEvent.press(r.getByLabelText("Go to user's profile"))
  fireEvent.press(r.getByLabelText('Mute conversation'))
  expect(mockEvents.slice(2)).toEqual([
    ['read', {convoId: 'd'}],
    ['navigate', 'Profile', {name: bob.did}],
    ['mute', {mute: true}],
  ])
  act(() =>
    mockMuteOptions.mock.calls.at(-1)![1].onSuccess({convo: {muted: true}}),
  )
  act(() => mockMuteOptions.mock.calls.at(-1)![1].onError())
  expect(mockEvents.slice(-2)).toEqual([
    ['toast', 'Chat muted'],
    ['toast', 'Could not mute chat', {type: 'error'}],
  ])
  fireEvent.press(r.getByLabelText('Block account'))
  expect(mockEvents.at(-1)).toEqual(['block'])
  expect(mockReport.mock.calls.at(-1)![0].subject).toEqual({
    convoId: 'd',
    did: bob.did,
  })
  act(() => mockReport.mock.calls.at(-1)![0].onAfterSubmit())
  expect(mockEvents.slice(-2)).toEqual([
    ['cache', mockQuery, bob],
    ['open', 'control3'],
  ])
  expect(mockAfter).toHaveBeenCalled()
  expect(mockAfterGroup).not.toHaveBeenCalled()
  await r.unmountAsync()
})

it('preserves group/deleted menu branches, cached mute and blocked-list precedence', async () => {
  const convo = parseConvoView(direct, alice.did)!
  const blocking = 'at://did:plc:alice/app.bsky.graph.block/block' as const
  const list: app.bsky.graph.defs.ListViewBasic = {
    uri: 'at://did:plc:alice/app.bsky.graph.list/list',
    cid: 'bafyreicl6ujc6ncfktctxxroxognfn7d2fqavvrryoc2lv6m4i6hpbkfti',
    name: 'List',
    purpose: 'app.bsky.graph.defs#modlist',
  }
  const listCause = moderateProfile(
    {...bob, viewer: {blocking, blockingByList: list}},
    mockOpts,
  )
    .ui('profileView')
    .alerts.find(
      cause => cause.type === 'blocking' && cause.source.type === 'list',
    )!
  const userCause = moderateProfile({...bob, viewer: {blocking}}, mockOpts)
    .ui('profileView')
    .alerts.find(
      cause => cause.type === 'blocking' && cause.source.type === 'user',
    )!
  mockConvoData = {muted: true}
  let r = await renderMenu(convo, {
    hideTrigger: true,
    listBlocks: [listCause],
    userBlock: userCause,
  })
  expect(mockButton).not.toHaveBeenCalled()
  expect(r.getByText('Unmute conversation')).toBeTruthy()
  fireEvent.press(r.getByLabelText('Mute conversation'))
  expect(mockEvents.at(-1)).toEqual(['mute', {mute: false}])
  fireEvent.press(r.getByLabelText('Unblock account'))
  expect(mockEvents.at(-1)).toEqual(['open', 'control2'])
  expect(mockUnblock).not.toHaveBeenCalled()
  await r.unmountAsync()
  r = await renderMenu(convo, {deleted: true})
  expect(r.queryByLabelText('Mute conversation')).toBeNull()
  expect(r.getByLabelText('Leave conversation')).toBeTruthy()
  await r.unmountAsync()
  r = await renderMenu(parseConvoView(group, alice.did)!)
  expect(r.queryByLabelText("Go to user's profile")).toBeNull()
  expect(r.queryByLabelText('Block account')).toBeNull()
  expect(mockAfterGroup).toHaveBeenCalled()
  await r.unmountAsync()
})

it('preserves real SDK moderation, pronoun visibility, deleted profile fallback and split/group routes', async () => {
  const convo = parseConvoView(direct, alice.did)!
  let r = await renderHeader(convo)
  expect(r.getByText('Bob')).toBeTruthy()
  expect(r.getByTestId('dmHeaderPronouns')).toHaveTextContent('he/him')
  expect(mockLink.mock.calls.at(-1)![0].to).toBe('/profile/bob.test')
  expect(mockAvatar.mock.calls.at(-1)![0]).toMatchObject({
    disableHoverCard: false,
    disableLink: true,
  })
  expect(mockBadges).toHaveBeenCalled()
  await r.unmountAsync()
  mockDetails = {
    ...mockDetails!,
    viewer: {blocking: 'at://did:plc:alice/app.bsky.graph.block/block'},
  }
  r = await renderHeader(convo)
  expect(r.queryByTestId('dmHeaderPronouns')).toBeNull()
  expect(mockAvatar.mock.calls.at(-1)![0]).toMatchObject({
    disableHoverCard: true,
  })
  expect(r.getByLabelText('Unblock account')).toBeTruthy()
  await r.unmountAsync()
  mockDetails = {did: bob.did, handle: 'missing.invalid', displayName: 'Bob'}
  r = await renderHeader(convo)
  expect(r.getByText('Deleted Account')).toBeTruthy()
  await r.unmountAsync()
  mockSplit = true
  mockGlass = true
  r = await renderHeader(parseConvoView(group, alice.did)!)
  expect(r.queryByText('back')).toBeNull()
  expect(mockHeader.mock.calls.at(-1)![0].noBottomBorder).toBe(true)
  expect(r.getByText('Alpha team')).toBeTruthy()
  expect(mockBubbles.mock.calls.at(-1)![0]).toMatchObject({
    size: 40,
    profiles: [alice, bob],
  })
  expect(mockLink.mock.calls.slice(-2).map(([props]) => props.to)).toEqual([
    {screen: 'MessagesConversationSettings', params: {conversation: 'g'}},
    {screen: 'MessagesConversationSettings', params: {conversation: 'g'}},
  ])
  await r.unmountAsync()
  const locked = {
    ...group,
    kind: {...group.kind, lockStatus: 'locked-permanently' as const},
  }
  r = await renderHeader(parseConvoView(locked, alice.did)!)
  expect(mockLink.mock.calls.slice(-2).map(([props]) => props.to)).toEqual([
    '#',
    '#',
  ])
  await r.unmountAsync()
  mockModeration = undefined
  r = await renderHeader(convo)
  expect(r.queryByText('Bob')).toBeNull()
  await r.unmountAsync()
})
