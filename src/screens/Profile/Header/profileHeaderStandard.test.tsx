import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {
  HeaderStandardButtons,
  ProfileHeaderStandard,
} from './ProfileHeaderStandard'

type Props = Parameters<typeof ProfileHeaderStandard>[0]
type Profile = Parameters<typeof HeaderStandardButtons>[0]['profile']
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
const mockControl = {
  open: jest.fn(() => {
    mockTrace.push(['open'])
  }),
  close: jest.fn(),
}
const mockSubscribe = jest.fn((_p: P) => {})
const mockMessage = jest.fn((_p: P) => {})
const mockInvite = jest.fn((_p: P) => {})
const mockEdit = jest.fn((_p: P) => {})
let mockAuthorize = true
const mockRequireAuth = jest.fn((cb: () => Promise<void>) => {
  mockTrace.push(['auth'])
  if (mockAuthorize) void cb()
})
const mockToast = jest.fn((_message: string, _opts?: unknown) => {})
const mockLog = jest.fn((_message: string, _data?: unknown) => {})
const mockHaptics = {
  tap: jest.fn(() => {
    mockTrace.push(['tap'])
  }),
  confirm: jest.fn(() => {
    mockTrace.push(['confirm'])
  }),
}
const mockAnalytics = {
  metric: jest.fn((name: string, value: unknown) => {
    mockTrace.push(['metric', name, value])
  }),
}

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
  useRequireAuth: () => mockRequireAuth,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => mockHaptics}))
jest.mock('#/state/cache/profileShadow', () => ({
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
jest.mock('#/view/com/profile/ProfileMenu', () => {
  const ProfileMenu = () => null
  return {ProfileMenu, make: ProfileMenu}
})
jest.mock('#/components/activity-notifications/SubscribeProfileButton', () => {
  const SubscribeProfileButton = (p: P) => {
    'use no memo'
    mockSubscribe(p)
    return null
  }
  return {SubscribeProfileButton, make: SubscribeProfileButton}
})
jest.mock('#/components/dms/MessageProfileButton', () => {
  const component = (p: P) => {
    'use no memo'
    mockMessage(p)
    return null
  }
  return {MessageProfileButton: component, make: component}
})
jest.mock('#/features/inviteFriends/InviteFriendsDialog', () => {
  const component = (p: P) => {
    'use no memo'
    mockInvite(p)
    return null
  }
  return {InviteFriendsDialog: component, make: component}
})
jest.mock('./EditProfileDialog', () => {
  const component = (p: P) => {
    'use no memo'
    mockEdit(p)
    return null
  }
  return {EditProfileDialog: component, make: component}
})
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
jest.mock('../components/GermButton', () => {
  const GermButton = (p: P) => {
    'use no memo'
    mockGermButton(p)
    return <MockText>germ</MockText>
  }
  return {
    GermButton,
    make: GermButton,
    isGermButtonShown: (g: unknown, p: unknown, d: unknown) =>
      mockGermShown(g, p, d),
  }
})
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
jest.mock('#/components/KnownFollowers', () => {
  const component = (p: P) => {
    'use no memo'
    mockKnown(p)
    return <MockText>known</MockText>
  }
  return {
    KnownFollowers: component,
    make: component,
    shouldShowKnownFollowers: (p: {followers: unknown[]} | undefined) =>
      mockKnownShow(p),
  }
})
jest.mock('#/components/DebugFieldDisplay', () => {
  const mock = {
    DebugFieldDisplay: (p: P) => {
      'use no memo'
      mockDebug(p)
      return null
    },
  }
  return {...mock, make: mock.DebugFieldDisplay}
})

const profile = {
  did: 'did:plc:owner',
  handle: 'owner.test',
  displayName: 'Owner',
} as unknown as Profile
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
  mockAuthorize = true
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

describe.each([['port', HeaderStandardButtons]] as const)(
  'standard buttons %s',
  (_name, Component) => {
    beforeEach(reset)
    const buttonProps: Parameters<typeof HeaderStandardButtons>[0] = {
      profile,
      moderation: mockDecision as unknown as Parameters<
        typeof HeaderStandardButtons
      >[0]['moderation'],
      moderationOpts,
    }

    test('matches native vs web self actions, hit target and ordering', async () => {
      i18n.loadAndActivate({locale: 'en', messages: en})
      mockSession = {hasSession: true, currentAccount: {did: profile.did}}
      const tree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component {...buttonProps} />
        </I18nProvider>,
      )
      const share = mockButton.mock.calls.find(
        ([p]) => p.testID === 'profileHeaderShareButton',
      )?.[0]
      expect(share).toMatchObject({
        size: 'small',
        color: 'secondary',
        shape: 'round',
        hitSlop: {top: 6, bottom: 6, left: 2, right: 2},
      })
      expect(mockInvite).toHaveBeenCalledWith({control: mockControl})
      expect(mockEdit).toHaveBeenCalledWith({profile, control: mockControl})
      mockTrace.length = 0
      ;(share?.onPress as () => void)()
      expect(mockTrace).toEqual([
        ['tap'],
        ['metric', 'invite:dialog:open', {logContext: 'ProfileHeader'}],
        ['open'],
      ])
      await tree.unmountAsync()
      mockNative = false
      mockButton.mockClear()
      mockInvite.mockClear()
      const web = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component {...buttonProps} />
        </I18nProvider>,
      )
      expect(mockButton.mock.calls.map(([p]) => p.testID)).toEqual([
        'profileHeaderEditProfileButton',
      ])
      expect(mockInvite).not.toHaveBeenCalled()
      await web.unmountAsync()
    })

    test.each([
      ['followers', true, false, false, true, true],
      ['followers', false, false, false, false, true],
      ['mutuals', true, true, true, true, true],
      ['mutuals', true, false, false, false, true],
      ['none', true, true, false, false, true],
      [undefined, true, false, false, true, true],
      [null, true, true, false, false, true],
      ['other', true, true, false, false, true],
      ['followers', false, false, true, false, false],
    ] as const)(
      'subscription eligibility %p, following=%p, followedBy=%p, minimal=%p',
      async (
        allowSubscriptions,
        following,
        followedBy,
        minimal,
        subscribe,
        message,
      ) => {
        i18n.loadAndActivate({locale: 'de', messages: de})
        const p = {
          ...profile,
          viewer: {
            following: following ? 'at://follow' : undefined,
            followedBy: followedBy ? 'at://back' : undefined,
          },
          associated: {activitySubscription: {allowSubscriptions}},
        } as unknown as Profile
        const tree = await renderAsync(
          <I18nProvider i18n={i18n}>
            <Component {...buttonProps} profile={p} minimal={minimal} />
          </I18nProvider>,
        )
        expect(mockSubscribe.mock.calls.length > 0).toBe(subscribe)
        if (subscribe)
          expect(latest(mockSubscribe)).toEqual({
            profile: p,
            moderationOpts,
            disableHint: minimal,
          })
        expect(mockMessage.mock.calls.length > 0).toBe(message)
        expect(mockButton.mock.calls.map(([v]) => v.testID)).toEqual(
          minimal && following ? [] : [following ? 'unfollowBtn' : 'followBtn'],
        )
        await tree.unmountAsync()
      },
    )

    test('preserves auth gate, ordered callbacks, success/error values and abort suppression', async () => {
      i18n.loadAndActivate({locale: 'en', messages: en})
      mockQueueFollow.mockImplementation(async () => {
        mockTrace.push(['queue'])
        await Promise.resolve()
      })
      const onFollow = () => mockTrace.push(['onFollow'])
      const tree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component {...buttonProps} onFollow={onFollow} />
        </I18nProvider>,
      )
      const press = latest(mockButton).onPress as () => void
      mockTrace.length = 0
      mockAuthorize = false
      await act(async () => {
        press()
        await Promise.resolve()
      })
      expect(mockTrace).toEqual([['confirm'], ['auth']])
      mockAuthorize = true
      mockTrace.length = 0
      await act(async () => {
        press()
        await Promise.resolve()
      })
      expect(mockTrace).toEqual([
        ['confirm'],
        ['auth'],
        ['queue'],
        ['onFollow'],
        ['ui', 'displayName'],
      ])
      expect(mockToast.mock.calls.at(-1)?.[0]).toBe('Following Owner')
      expect(mockToast.mock.calls.at(-1)?.[1]).toBeUndefined()
      const raw = {
        name: 'Custom',
        RE_EXN_ID: 'spoof',
        toString: jest.fn(() => 'raw'),
      }
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Native JS catches arbitrary rejection values.
      mockQueueFollow.mockRejectedValueOnce(raw)
      await act(async () => {
        press()
        await Promise.resolve()
      })
      expect(mockLog.mock.calls.at(-1)).toEqual([
        'Failed to follow',
        {message: 'raw'},
      ])
      expect(raw.toString).toHaveBeenCalledTimes(2)
      expect(mockToast.mock.calls.at(-1)).toEqual([
        'There was an issue! raw',
        {type: 'error'},
      ])
      mockLog.mockClear()
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Native JS checks name.
      mockQueueFollow.mockRejectedValueOnce({name: 'AbortError'})
      await act(async () => {
        press()
        await Promise.resolve()
      })
      expect(mockLog).not.toHaveBeenCalled()
      await tree.unmountAsync()
      const followingProfile = {
        ...profile,
        viewer: {following: 'at://follow'},
        displayName: '',
      } as unknown as Profile
      const unfollow = jest.fn()
      const utree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component
            {...buttonProps}
            profile={followingProfile}
            onUnfollow={unfollow}
          />
        </I18nProvider>,
      )
      const upress = latest(mockButton).onPress as () => void
      await act(async () => {
        upress()
        await Promise.resolve()
      })
      expect(mockQueueUnfollow).toHaveBeenCalledTimes(1)
      expect(unfollow).toHaveBeenCalledTimes(1)
      expect(mockToast.mock.calls.at(-1)).toEqual([
        'No longer following owner.test',
        {type: 'default'},
      ])
      await utree.unmountAsync()
    })

    test('blocking/list and no-session controls', async () => {
      i18n.loadAndActivate({locale: 'en', messages: en})
      mockSession = {hasSession: false, currentAccount: undefined}
      const blocked = {
        ...profile,
        viewer: {blocking: 'at://block'},
      } as unknown as Profile
      const tree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component {...buttonProps} profile={blocked} />
        </I18nProvider>,
      )
      expect(latest(mockButton)).toMatchObject({
        testID: 'unblockBtn',
        disabled: true,
      })
      mockButton.mockClear()
      await tree.unmountAsync()
      const listBlocked = {
        ...profile,
        viewer: {blocking: 'at://block', blockingByList: {uri: 'at://list'}},
      } as unknown as Profile
      const tree2 = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component {...buttonProps} profile={listBlocked} />
        </I18nProvider>,
      )
      expect(mockButton).not.toHaveBeenCalled()
      await tree2.unmountAsync()
      const blockedBy = {
        ...profile,
        viewer: {blockedBy: true},
      } as unknown as Profile
      const tree3 = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component {...buttonProps} profile={blockedBy} />
        </I18nProvider>,
      )
      expect(mockButton).not.toHaveBeenCalled()
      await tree3.unmountAsync()
    })
  },
)
