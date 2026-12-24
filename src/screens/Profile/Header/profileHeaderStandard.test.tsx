import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ProfileHeaderStandard} from './ProfileHeaderStandard'

type Props = Parameters<typeof ProfileHeaderStandard>[0]
type Profile = Props['profile']
type P = Record<string, unknown>
let mockIos = true
let mockNative = true
let mockSession: unknown
let mockBlur = false
let mockLive = false
let mockGerm = false
const mockTrace: unknown[][] = []
const mockQueueUnblock = jest.fn(async () => {})
const mockQueueFollow = jest.fn(async () => {})
const mockQueueUnfollow = jest.fn(async () => {})
const mockShadow = jest.fn((p: unknown) => p)
const mockUi = jest.fn((name: string) => {
  mockTrace.push(['ui', name])
  return {blur: mockBlur}
})
const mockDecision = {ui: mockUi}
const mockModerate = jest.fn((_p: unknown, _o: unknown) => mockDecision)
const mockGermShown = jest.fn(
  (_g: unknown, _p: unknown, _d: unknown) => mockGerm,
)
const mockKnownShow = jest.fn(
  (p: {followers: unknown[]} | undefined) => p && p.followers.length > 0,
)
const mockShell = jest.fn((_p: P) => {})
const mockSuggested = jest.fn((_p: P) => {})
const mockPrompt = jest.fn((_p: P) => {})
const mockButton = jest.fn((_p: P) => {})
const mockLinks = jest.fn((_p: P) => {})
const mockDescription = jest.fn((_p: P) => {})
const mockGermButton = jest.fn((_p: P) => {})
const mockKnown = jest.fn((_p: P) => {})
const mockMetrics = jest.fn((_p: P) => {})
const mockDebug = jest.fn((_p: P) => {})
const mockControl = {open: jest.fn(), close: jest.fn()}
const mockToast = jest.fn((_message: string, _opts?: unknown) => {})
const mockLog = jest.fn((_message: string, _data?: unknown) => {})
const mockHaptics = {tap: jest.fn(), confirm: jest.fn()}
const mockAnalytics = {metric: jest.fn()}

jest.mock('#/env', () => ({
  get IS_IOS() {
    return mockIos
  },
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_t, key) => ({[String(key)]: true})}),
}))
jest.mock('#/state/session', () => ({
  useSession: () => mockSession,
  useRequireAuth: () => (cb: () => Promise<void>) => cb(),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/lib/haptics', () => ({useHaptics: () => mockHaptics}))
jest.mock('#/state/cache/profile-shadow', () => ({
  useProfileShadow: (p: unknown) => mockShadow(p),
}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateProfile: (p: unknown, o: unknown) => mockModerate(p, o),
}))
jest.mock('#/state/queries/profile', () => ({
  useProfileBlockMutationQueue: () => [undefined, mockQueueUnblock],
  useProfileFollowMutationQueue: () => [mockQueueFollow, mockQueueUnfollow],
}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => mockControl,
  Basic: (p: P) => {
    'use no memo'
    mockPrompt(p)
    return <MockText>{String(p.title)}</MockText>
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (p: PropsWithChildren<P>) => {
    'use no memo'
    mockButton(p)
    return <MockView>{p.children}</MockView>
  },
  ButtonIcon: () => null,
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Toast', () => ({
  show: (m: string, o?: unknown) => mockToast(m, o),
}))
jest.mock('#/logger', () => ({
  logger: {error: (m: string, d: unknown) => mockLog(m, d)},
}))
jest.mock('#/view/com/profile/ProfileMenu', () => ({ProfileMenu: () => null}))
jest.mock('#/components/activity-notifications/SubscribeProfileButton', () => ({
  SubscribeProfileButton: () => null,
}))
jest.mock('#/components/dms/MessageProfileButton', () => ({
  MessageProfileButton: () => null,
}))
jest.mock('#/features/inviteFriends', () => ({InviteFriendsDialog: () => null}))
jest.mock('./EditProfileDialog', () => ({EditProfileDialog: () => null}))
jest.mock('#/features/liveNow', () => ({
  useActorStatus: () => ({isActive: mockLive}),
}))
jest.mock('#/features/liveNow/liveNowState', () => ({
  useActorStatus: () => ({isActive: mockLive}),
}))
jest.mock('./ProfileHeaderShell', () => {
  const component = ({children, ...p}: PropsWithChildren<P>) => {
    'use no memo'
    mockShell(p)
    return <MockView>{children}</MockView>
  }
  return {ProfileHeaderShell: component, make: component}
})
jest.mock('./DisplayName', () => {
  const component = () => <MockText>name</MockText>
  return {ProfileHeaderDisplayName: component, make: component}
})
jest.mock('./Handle', () => {
  const component = () => <MockText>handle</MockText>
  return {ProfileHeaderHandle: component, make: component}
})
jest.mock('./ProfileHeaderMetrics', () => {
  const component = (p: P) => {
    'use no memo'
    mockMetrics(p)
    return <MockText>metrics</MockText>
  }
  return {ProfileHeaderMetrics: component, make: component}
})
jest.mock('./SuggestedFollows', () => {
  const component = (p: P) => {
    'use no memo'
    mockSuggested(p)
    return <MockText>{p.isExpanded ? 'expanded' : 'collapsed'}</MockText>
  }
  return {ProfileHeaderSuggestedFollows: component, make: component}
})
jest.mock('#/components/RichText', () => ({
  RichText: (p: P) => {
    'use no memo'
    mockDescription(p)
    return <MockText>description</MockText>
  },
}))
jest.mock('../components/GermButton', () => ({
  GermButton: (p: P) => {
    'use no memo'
    mockGermButton(p)
    return <MockText>germ</MockText>
  },
  isGermButtonShown: (g: unknown, p: unknown, d: unknown) =>
    mockGermShown(g, p, d),
}))
jest.mock('#/features/profileLinks/components/ProfileLinks', () => {
  const component = (p: P) => {
    'use no memo'
    mockLinks(p)
    return (
      <MockView>
        {p.germButton as React.ReactNode}
        <MockText>links</MockText>
      </MockView>
    )
  }
  return {make: component, ProfileHeaderLinks: component}
})
jest.mock('#/components/KnownFollowers', () => ({
  KnownFollowers: (p: P) => {
    'use no memo'
    mockKnown(p)
    return <MockText>known</MockText>
  },
  shouldShowKnownFollowers: (p: {followers: unknown[]} | undefined) =>
    mockKnownShow(p),
}))
jest.mock('#/components/DebugFieldDisplay', () => ({
  DebugFieldDisplay: (p: P) => {
    'use no memo'
    mockDebug(p)
    return null
  },
}))

const profile = {
  did: 'did:plc:owner',
  handle: 'owner.test',
  displayName: 'Owner',
} as Profile
const description = {text: 'sample'} as NonNullable<Props['descriptionRT']>
const moderationOpts = {} as Props['moderationOpts']
const props: Props = {profile, descriptionRT: description, moderationOpts}

function reset() {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockSession = {hasSession: true, currentAccount: {did: 'did:plc:viewer'}}
  mockIos = true
  mockNative = true
  mockBlur = false
  mockLive = false
  mockGerm = false
  mockQueueFollow.mockResolvedValue(undefined)
  mockQueueUnfollow.mockResolvedValue(undefined)
  mockQueueUnblock.mockResolvedValue(undefined)
}

function latest(fn: jest.Mock<void, [P]>): P {
  const value = fn.mock.calls.at(-1)?.[0]
  if (!value) throw new Error('Expected component call')
  return value
}

describe.each([['port', ProfileHeaderStandard]] as const)(
  'standard profile header %s',
  (_name, Component) => {
    beforeEach(reset)
    test.each(['en', 'de'])(
      'preserves profile guards, actions and native layout (%s)',
      async locale => {
        i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
        const knownFollowers = {followers: [profile], count: 1}
        const germ = {showButtonTo: 'everyone'}
        const p = {
          ...profile,
          viewer: {knownFollowers, following: undefined},
          associated: {germ},
        } as unknown as Profile
        mockGerm = true
        mockLive = true
        const tree = await renderAsync(
          <I18nProvider i18n={i18n}>
            <Component {...props} profile={p} />
          </I18nProvider>,
        )
        expect(mockShadow).toHaveBeenCalledWith(p)
        expect(mockMetrics).toHaveBeenCalledWith({profile: p})
        expect(latest(mockShell)).toMatchObject({
          profile: p,
          moderation: mockDecision,
          hideBackButton: false,
        })
        expect(latest(mockDescription)).toMatchObject({
          value: description,
          authorHandle: p.handle,
          numberOfLines: 15,
          selectable: true,
          enableTags: true,
          shouldProxyLinks: true,
        })
        expect(latest(mockLinks)).toMatchObject({profile: p, hidden: false})
        expect(mockGermShown).toHaveBeenCalledWith(germ, p, 'did:plc:viewer')
        expect(latest(mockGermButton)).toEqual({profile: p, germ})
        expect(mockKnownShow).toHaveBeenCalledWith(knownFollowers)
        expect(mockKnown).toHaveBeenCalledWith({profile: p, moderationOpts})
        expect(mockDebug).toHaveBeenCalledWith({subject: p})
        const follow = mockButton.mock.calls.find(
          ([v]) => v.testID === 'followBtn',
        )?.[0]
        await act(async () => {
          ;(follow?.onPress as () => void)()
          await Promise.resolve()
        })
        expect(mockQueueFollow).toHaveBeenCalledTimes(1)
        expect(latest(mockSuggested).isExpanded).toBe(true)
        await act(async () => {
          ;(latest(mockSuggested).onRequestHide as () => void)()
          await Promise.resolve()
        })
        expect(latest(mockSuggested).isExpanded).toBe(false)
        await act(async () => {
          ;(follow?.onPress as () => void)()
          await Promise.resolve()
        })
        expect(latest(mockSuggested).isExpanded).toBe(false)
        await tree.unmountAsync()

        mockMetrics.mockClear()
        mockLinks.mockClear()
        const blocked = {
          ...p,
          viewer: {blocking: 'at://example'},
        } as unknown as Profile
        const blockedTree = await renderAsync(
          <I18nProvider i18n={i18n}>
            <Component {...props} profile={blocked} />
          </I18nProvider>,
        )
        expect(mockMetrics).not.toHaveBeenCalled()
        expect(mockLinks).not.toHaveBeenCalled()
        expect(mockDebug).toHaveBeenCalledWith({subject: blocked})
        const raw = {name: 'Custom', RE_EXN_ID: 'spoof', toString: () => 'raw'}
        // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Original JS catches arbitrary rejection values.
        mockQueueUnblock.mockRejectedValueOnce(raw)
        const outer = latest(mockPrompt)
        await act(async () => {
          ;(outer.onConfirm as () => void)()
          await Promise.resolve()
        })
        expect(mockLog.mock.calls.at(-1)?.[0]).toBe('Failed to unblock account')
        expect(
          (mockLog.mock.calls.at(-1)?.[1] as {message: unknown}).message,
        ).toBe(raw)
        expect(mockToast.mock.calls.at(-1)?.[1]).toEqual({type: 'error'})
        mockLog.mockClear()
        // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Native JS AbortError name check.
        mockQueueUnblock.mockRejectedValueOnce({name: 'AbortError'})
        await act(async () => {
          ;(outer.onConfirm as () => void)()
          await Promise.resolve()
        })
        expect(mockLog).not.toHaveBeenCalled()
        await blockedTree.unmountAsync()
      },
    )

    test('web nullish session, moderation and placeholder controls', async () => {
      i18n.loadAndActivate({locale: 'en', messages: en})
      mockIos = false
      mockNative = false
      mockSession = {hasSession: false, currentAccount: undefined}
      mockBlur = true
      const tree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component {...props} />
        </I18nProvider>,
      )
      expect(mockDescription).not.toHaveBeenCalled()
      expect(latest(mockLinks).hidden).toBe(true)
      expect(mockGermShown).toHaveBeenCalledWith(undefined, profile, undefined)
      expect(mockTrace.filter(([name]) => name === 'ui')).toEqual([
        ['ui', 'profileView'],
        ['ui', 'profileView'],
      ])
      await tree.unmountAsync()
      mockMetrics.mockClear()
      mockLinks.mockClear()
      const placeholder = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component {...props} isPlaceholderProfile />
        </I18nProvider>,
      )
      expect(mockMetrics).not.toHaveBeenCalled()
      expect(mockLinks).not.toHaveBeenCalled()
      await placeholder.unmountAsync()
    })
  },
)
