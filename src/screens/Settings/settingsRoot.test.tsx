import {createElement, type ReactNode} from 'react'
import {Alert, LayoutAnimation, Linking} from 'react-native'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {SettingsScreen} from './Settings'
const mockEvents: unknown[] = []
const mockA = {did: 'did:plc:a', handle: 'a.test'},
  mockB = {did: 'did:plc:b', handle: 'b.test'},
  mockC = {did: 'did:plc:c', handle: 'c.test'}
const mockProfileA = {
  did: mockA.did,
  handle: mockA.handle,
  displayName: 'Alpha',
  avatar: 'avatar-a',
  associated: {labeler: true},
}
const mockProfileB = {
  did: mockB.did,
  handle: mockB.handle,
  avatar: 'avatar-b',
  associated: {},
}
type Account = typeof mockA
let mockAccounts: Account[] = [mockA, mockB, mockC],
  mockCurrent: Account | undefined = mockA
let mockProfile: unknown = mockProfileA,
  mockOthers: unknown = {profiles: [mockProfileB]}
let mockUnread: number | null = 2
let mockReduced = false,
  mockInternal = false,
  mockNative = true,
  mockIOS = true,
  mockContacts = true,
  mockDisabled = false,
  mockGtMobile = true,
  mockModeration: unknown = {},
  mockPendingDid: string | null = null,
  mockOverride: boolean | undefined = true,
  mockNudged = true,
  mockPRDeployment = true
let mockPromptCount = 0
let mockReminders = {other: 'preserve', lastEmailConfirm: 'old'}
const mockControl = () => ({
  open: () => mockEvents.push('open'),
  close: () => mockEvents.push('close'),
})
const mockTheme = {
  atoms: {
    text: {color: '#000'},
    text_contrast_medium: {color: '#333'},
    bg_contrast_25: {backgroundColor: '#eee'},
  },
}
const mockNav = {
  getState: () => ({key: 'nav'}),
  dispatch: (a: unknown) => mockEvents.push(['dispatch', a]),
  navigate: (route: string) => mockEvents.push(['navigate', route]),
}
const mockFeatures = {
  ImportContactsSettingsDisable: 'disable',
  enabled: (value: string) => {
    mockEvents.push(['feature', value])
    return mockDisabled
  },
}
let mockAlertButtons: readonly {
  text?: string
  onPress?: (channel?: string) => void
}[] = []
jest.mock('#/state/session', () => ({
  useSession: () => ({accounts: mockAccounts, currentAccount: mockCurrent}),
  useSessionApi: () => ({
    logoutEveryAccount: (context: string) =>
      mockEvents.push(['logout', context]),
    removeAccount: (account: Account) => mockEvents.push(['remove', account]),
  }),
  usePdsClient: () => ({
    call: (...args: unknown[]) => {
      mockEvents.push(['pds', ...args])
      return Promise.resolve()
    },
  }),
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (opts: unknown) => {
    mockEvents.push(['profileQuery', opts])
    return {data: mockProfile}
  },
  useProfilesQuery: (opts: unknown) => {
    mockEvents.push(['profilesQuery', opts])
    return {data: mockOthers}
  },
}))
jest.mock('#/state/queries/moderationInboxQueries', () => ({
  useModerationInboxUnreadCountQuery: () => ({
    data: {unreadCounts: {total: mockUnread}},
  }),
}))
jest.mock('#/state/queries/messages/actorDeclaration', () => ({
  useDeleteActorDeclaration: () => ({
    mutate: () => mockEvents.push('deleteDeclaration'),
  }),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useProfileShadow: (profile: unknown) => profile,
}))
jest.mock('#/lib/hooks/useAccountSwitcher', () => ({
  useAccountSwitcher: () => ({
    pendingDid: mockPendingDid,
    onPressSwitchAccount: (account: Account, context: string) => {
      mockEvents.push(['switch', account, context])
      return Promise.resolve()
    },
  }),
}))
jest.mock('#/state/shell/loggedOutState', () => ({
  useLoggedOutViewControls: () => ({
    setShowLoggedOut: (b: boolean) => mockEvents.push(['loggedOut', b]),
  }),
}))
jest.mock('#/state/ActiveElements', () => ({
  useCloseAllActiveElements: () => () => mockEvents.push('closeAll'),
}))
jest.mock('#/state/ShellState', () => ({
  useOnboardingDispatch: () => (action: unknown) =>
    mockEvents.push(['onboarding', action]),
}))
jest.mock('#/state/persisted/PersistedStore', () => ({
  clearStorage: () => {
    mockEvents.push('clearStorage')
    return Promise.resolve()
  },
  get: () => mockReminders,
  write: (key: string, value: unknown) => {
    mockEvents.push(['write', key, value])
    return Promise.resolve()
  },
}))
jest.mock('#/lib/routes/NavigationActions', () => ({
  getHomeNavigationAction: (state: unknown, mode: string) => ({state, mode}),
}))
jest.mock('@react-navigation/native', () => ({useNavigation: () => mockNav}))
jest.mock('#/lib/hooks/useOTAUpdates', () => ({
  useApplyPullRequestOTAUpdate: () => ({
    tryApplyUpdate: (channel: string) => {
      mockEvents.push(['apply', channel])
      return Promise.resolve()
    },
    restoreDefaultChannel: () => {
      mockEvents.push('restore')
      return Promise.resolve()
    },
    isCurrentlyRunningPullRequestDeployment: mockPRDeployment,
    currentChannel: 'pull-request-fixture',
  }),
}))
jest.mock('#/storage', () => ({
  device: {
    set: (path: string[], value: boolean) =>
      mockEvents.push(['deviceSet', path, value]),
  },
  useStorage: () =>
    jest.requireActual<typeof import('react')>('react').useState(mockOverride),
}))
jest.mock('#/storage/hooks/activitySubscriptionsNudged', () => ({
  useActivitySubscriptionsNudged: () =>
    jest.requireActual<typeof import('react')>('react').useState(mockNudged),
}))
jest.mock(
  '#/components/PolicyUpdateOverlay/updates/202508/PolicyUpdate202508Config',
  () => ({
    id: 'fixture-policy',
  }),
)
jest.mock('@bsky/sdk', () => ({removeNuxs: 'removeNuxs'}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateProfile: () => ({ui: () => ({})}),
}))
jest.mock('#/lib/constants', () => ({
  HELP_DESK_URL: 'https://example.test/help',
  HITSLOP_10: {top: 10, left: 10, bottom: 10, right: 10},
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({features: mockFeatures}),
}))
jest.mock('#/env', () => ({
  get IS_INTERNAL() {
    return mockInternal
  },
  get IS_NATIVE() {
    return mockNative
  },
  get IS_IOS() {
    return mockIOS
  },
}))
jest.mock('#/components/contacts/countryAllowlist', () => ({
  useIsFindContactsFeatureEnabledBasedOnGeolocation: () => mockContacts,
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  tokens: {space: {lg: 16}},
  useTheme: () => mockTheme,
  useBreakpoints: () => ({gtMobile: mockGtMobile}),
}))
jest.mock('react-native-reanimated', () => ({
  useReducedMotion: () => mockReduced,
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Layout', () => {
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Screen: View,
    Content: View,
    Header: {
      Outer: View,
      BackButton: () => null,
      Content: View,
      Slot: () => null,
      TitleText: Text,
    },
  }
})
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {Text, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ButtonText: Text,
    Button: (p: {
      label: string
      children: ReactNode
      onPress: () => void
      disabled?: boolean
    }) =>
      R.createElement(
        Pressable,
        {
          accessibilityRole: 'button',
          accessibilityLabel: p.label,
          onPress: p.onPress,
          disabled: p.disabled,
        },
        p.children,
      ),
  }
})
jest.mock('#/components/Prompt', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {Pressable, Text} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    usePromptControl: () => {
      const ref = R.useRef<{open: () => void} | null>(null)
      if (!ref.current) {
        const n = mockPromptCount++
        ref.current = {open: () => mockEvents.push(['prompt', n])}
      }
      return ref.current
    },
    Basic: (p: {title: string; description: string; onConfirm: () => void}) =>
      R.createElement(
        Pressable,
        {testID: 'confirm-' + p.title, onPress: p.onConfirm},
        R.createElement(Text, null, p.title, p.description),
      ),
  }
})
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl(),
}))
jest.mock('#/components/dialogs/SwitchAccount', () => {
  const SwitchAccountDialog = () => null
  return {SwitchAccountDialog, make: SwitchAccountDialog}
})
jest.mock('#/screens/Settings/components/GrowthbookDialog', () => ({
  GrowthbookDialog: () => null,
}))
jest.mock('#/components/ageAssurance/AgeAssuranceDismissibleNotice', () => {
  const make = () => null
  return {make, AgeAssuranceDismissibleNotice: make}
})
jest.mock('#/components/AvatarStack', () => ({
  AvatarStackWithFetch:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/ProfileBadges', () => {
  const ProfileBadges =
    jest.requireActual<typeof import('react-native')>('react-native').View
  return {ProfileBadges, make: ProfileBadges}
})
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/features/liveNow', () => ({
  useActorStatus: () => ({isActive: true}),
}))
jest.mock('#/features/liveNow/liveNowState', () => ({
  useActorStatus: () => ({isActive: true}),
}))
jest.mock('#/components/Menu', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View, Text, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Root: View,
    Outer: View,
    Trigger: (p: {children: (value: unknown) => ReactNode}) =>
      p.children({
        props: {testID: 'menu-trigger'},
        state: {hovered: true, pressed: false},
      }),
    Item: (p: {label: string; onPress: () => void; children: ReactNode}) =>
      R.createElement(
        Pressable,
        {
          accessibilityRole: 'button',
          accessibilityLabel: p.label,
          onPress: p.onPress,
        },
        p.children,
      ),
    ItemText: Text,
    ItemIcon: () => null,
  }
})
jest.mock('#/screens/Settings/components/SettingsList', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View, Text, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  const PressableItem = (p: {
    label: string
    onPress: () => void
    children: ReactNode
    accessibilityHint?: string
    disabled?: boolean
    destructive?: boolean
  }) =>
    R.createElement(
      Pressable,
      {
        accessibilityRole: 'button',
        accessibilityLabel: p.label,
        onPress: p.onPress,
        accessibilityHint: p.accessibilityHint,
        disabled: p.disabled,
      },
      p.children,
    )
  const LinkItem = View,
    ItemIcon = () => null,
    Divider = () => null,
    Chevron = () => null,
    BadgeCount = View
  return {
    Container: View,
    ContainerComponent$make: View,
    PressableItem,
    PressableItemComponent$make: PressableItem,
    LinkItem,
    LinkItemComponent$make: LinkItem,
    ItemText: Text,
    ItemTextComponent$make: Text,
    ItemIcon,
    ItemIconComponent$make: ItemIcon,
    Divider,
    DividerComponent$make: Divider,
    Chevron,
    ChevronComponent$make: Chevron,
    BadgeCount,
    BadgeCountComponent$make: BadgeCount,
  }
})
jest.mock('#/components/icons/SvgIconDotGrid', () => ({
  DotGrid3x1_Stroke2_Corner0_Rounded: () => null,
}))
// Other icons are passed as component references to the mocked ItemIcon/ButtonIcon, not rendered.
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
function normalize(value: unknown): unknown {
  if (typeof value === 'function') return '[callback]'
  if (Array.isArray(value)) return value.map(normalize)
  if (value && typeof value === 'object')
    return Object.fromEntries(
      Object.entries(value).map(([k, v]) => [k, normalize(v)]),
    )
  return value
}
function reset() {
  mockEvents.length = 0
  mockPromptCount = 0
  mockAccounts = [mockA, mockB, mockC]
  mockCurrent = mockA
  mockProfile = mockProfileA
  mockOthers = {profiles: [mockProfileB]}
  mockUnread = 2
  mockReduced = false
  mockInternal = false
  mockNative = true
  mockIOS = true
  mockContacts = true
  mockDisabled = false
  mockGtMobile = true
  mockModeration = {}
  mockPendingDid = null
  mockOverride = true
  mockNudged = true
  mockPRDeployment = true
  mockAlertButtons = []
  mockReminders = {other: 'preserve', lastEmailConfirm: 'old'}
}
function wrapper(local = locales[0]) {
  return function LocalWrapper({children}: {children: ReactNode}) {
    return <I18nProvider i18n={local}>{children}</I18nProvider>
  }
}
beforeAll(() => {
  jest.spyOn(LayoutAnimation, 'configureNext').mockImplementation(() => {
    mockEvents.push('animate')
  })
  jest.spyOn(Linking, 'openURL').mockImplementation(url => {
    mockEvents.push(['help', url])
    return Promise.resolve()
  })
  jest
    .spyOn(Alert, 'prompt')
    .mockImplementation((title, message, buttons, type, value) => {
      mockEvents.push(['alert', title, message, type, value])
      mockAlertButtons = Array.isArray(buttons)
        ? buttons.map(button => {
            const onPress = button.onPress
            return {
              text: button.text,
              onPress:
                typeof onPress === 'function'
                  ? (channel?: string) => {
                      Reflect.apply(onPress, undefined, [channel])
                    }
                  : undefined,
            }
          })
        : []
    })
})
afterAll(() => jest.restoreAllMocks())
afterEach(() => jest.useRealTimers())
function usefulEvents() {
  return mockEvents.filter(
    e =>
      !Array.isArray(e) ||
      !['profileQuery', 'profilesQuery', 'feature'].includes(String(e[0])),
  )
}
it('preserves localized settings navigation, account identity and confirmation actions', () => {
  for (const local of locales)
    for (const scenario of [
      'normal',
      'single',
      'empty',
      'pending',
      'reduced',
      'web',
      'disabled',
      'noContacts',
      'noModeration',
      'noProfile',
      'nullUnread',
    ]) {
      const run = () => {
        reset()
        mockAccounts =
          scenario === 'single'
            ? [mockA]
            : scenario === 'empty'
              ? []
              : mockAccounts
        mockCurrent = scenario === 'empty' ? undefined : mockA
        mockPendingDid = scenario === 'pending' ? mockB.did : null
        mockReduced = scenario === 'reduced'
        mockNative = scenario !== 'web'
        mockDisabled = scenario === 'disabled'
        mockContacts = scenario !== 'noContacts'
        mockModeration = scenario === 'noModeration' ? undefined : {}
        mockProfile = scenario === 'noProfile' ? undefined : mockProfileA
        mockUnread = scenario === 'nullUnread' ? null : 2
        i18n.load(local.locale, local.locale === 'de' ? de : {})
        i18n.activate(local.locale)
        const r = render(createElement(SettingsScreen, {} as never), {
          wrapper: wrapper(local),
        })
        const initial = normalize(r.toJSON())
        if (mockAccounts.length > 1) {
          fireEvent.press(r.getAllByRole('button')[0])
          const expanded = normalize(r.toJSON())
          // Account rows and menu actions expose actual callbacks.
          fireEvent.press(r.getAllByRole('button')[1])
          if (!mockPendingDid) {
            fireEvent.press(r.getAllByRole('button')[2])
            const confirmation = r.getAllByTestId(/^confirm-/)[0]
            fireEvent.press(confirmation)
          }
          const result = {
            initial,
            expanded,
            tree: normalize(r.toJSON()),
            events: normalize(usefulEvents()),
          }
          r.unmount()
          return result
        }
        fireEvent.press(r.getAllByRole('button')[0])
        fireEvent.press(r.getAllByRole('button')[1])
        fireEvent.press(r.getAllByTestId(/^confirm-/).at(-1)!)
        const result = {
          initial,
          tree: normalize(r.toJSON()),
          events: normalize(usefulEvents()),
        }
        r.unmount()
        return result
      }
      const result = run()
      expect(
        JSON.stringify(result.initial).includes('/settings/find-contacts'),
      ).toBe(mockNative && mockContacts && !mockDisabled)
      if (mockAccounts.length > 1) {
        if (mockPendingDid)
          expect(result.events).not.toContainEqual([
            'switch',
            mockB,
            'Settings',
          ])
        else {
          expect(result.events).toContainEqual(['switch', mockB, 'Settings'])
          expect(result.events).toContainEqual(['remove', mockB])
          const removed = mockEvents.find(
            e => Array.isArray(e) && e[0] === 'remove',
          )
          expect(Array.isArray(removed) && removed[1]).toBe(mockB)
        }
        expect((result.events as unknown[]).includes('animate')).toBe(
          !mockReduced,
        )
      } else {
        expect(result.events).toContainEqual(['loggedOut', true])
        expect(result.events).toContain('closeAll')
        expect(result.events).toContainEqual([
          'help',
          'https://example.test/help',
        ])
        expect(result.events).toContainEqual(['logout', 'Settings'])
      }
    }
})
it('preserves synthetic developer actions, three-platform OTA availability and calendar reminder state', async () => {
  jest.useFakeTimers({now: new Date('2026-03-30T00:30:00Z')})
  for (const local of locales)
    for (const platform of ['ios', 'android', 'web'])
      for (const deployment of [true, false])
        for (const override of [true, false]) {
          const run = async () => {
            reset()
            mockInternal = true
            mockNative = platform !== 'web'
            mockIOS = platform === 'ios'
            mockOverride = override
            mockNudged = override
            mockAccounts = [mockA]
            mockPRDeployment = deployment
            i18n.load(local.locale, local.locale === 'de' ? de : {})
            i18n.activate(local.locale)
            const r = render(createElement(SettingsScreen, {} as never), {
              wrapper: wrapper(local),
            })
            fireEvent.press(r.getAllByRole('button').at(-1)!)
            const expanded = normalize(r.toJSON())
            const buttons = r.getAllByRole('button')
            for (const b of buttons.slice(4, -2)) {
              fireEvent.press(b)
              if (mockAlertButtons.length) {
                mockAlertButtons.at(-1)?.onPress?.('fixture-channel')
                mockAlertButtons.at(-1)?.onPress?.()
                mockAlertButtons = []
              }
            }
            await act(async () => {
              await Promise.resolve()
            })
            const tail = r.getAllByRole('button')
            fireEvent.press(tail.at(-2)!)
            fireEvent.press(tail.at(-1)!)
            const result = {
              expanded,
              tree: normalize(r.toJSON()),
              events: normalize(usefulEvents()),
            }
            r.unmount()
            return result
          }
          const result = await run()
          expect(result.events).toContainEqual(['navigate', 'Log'])
          expect(result.events).toContainEqual(['navigate', 'Debug'])
          expect(result.events).toContainEqual(['navigate', 'DebugMod'])
          expect(result.events).toContain('deleteDeclaration')
          expect(result.events).toContainEqual(['onboarding', {type: 'start'}])
          expect(result.events).toContain('clearStorage')
          const expectedDate = new Date()
          expectedDate.setDate(expectedDate.getDate() - 3)
          expect(result.events).toContainEqual([
            'write',
            'reminders',
            {other: 'preserve', lastEmailConfirm: expectedDate.toISOString()},
          ])
          expect((result.events as unknown[]).includes('restore')).toBe(
            mockNative && mockPRDeployment,
          )
          if (mockIOS) {
            expect(result.events).toContainEqual(['apply', 'fixture-channel'])
            expect(result.events).toContainEqual(['apply', ''])
          } else
            expect(result.events).not.toContainEqual([
              'apply',
              'fixture-channel',
            ])
        }
})
