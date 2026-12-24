import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ProfileHeaderLabeler} from './ProfileHeaderLabeler'

type Props = Parameters<typeof ProfileHeaderLabeler>[0]
type P = Record<string, unknown>
let mockIos = true
let mockNative = true
let mockSession: unknown
let mockBlur = false
let mockAppLabeler = false
let mockGerm = false
let mockLikePending = false
let mockUnlikePending = false
const mockTrace: unknown[][] = []
const mockLike = jest.fn((_p: unknown) => Promise.resolve({uri: 'at://liked'}))
const mockUnlike = jest.fn(async (_p: unknown) => {})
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
const mockShell = jest.fn((_p: P) => {})
const mockButton = jest.fn((_p: P) => {})
const mockLink = jest.fn((_p: P) => {})
const mockLinks = jest.fn((_p: P) => {})
const mockDescription = jest.fn((_p: P) => {})
const mockGermButton = jest.fn((_p: P) => {})
const mockMetrics = jest.fn((_p: P) => {})
const mockToast = jest.fn((_message: string, _opts?: unknown) => {})
const mockLog = jest.fn((_message: string, _data?: unknown) => {})
const mockHaptics = {
  tap: jest.fn(() => {
    mockTrace.push(['tap'])
  }),
  confirm: jest.fn(),
}
const mockAnalytics = {
  metric: jest.fn(),
  logger: {error: (m: string, p: unknown) => mockLog(m, p)},
}
const mockControl = {open: jest.fn(), close: jest.fn()}
const mockTheme = {
  palette: {
    negative_400: '#ff3344',
    contrast_25: '#ddd',
    contrast_50: '#ccc',
    contrast_700: '#444',
    white: '#fff',
  },
  atoms: {
    text_contrast_medium: {color: '#666'},
    text_contrast_high: {color: '#333'},
  },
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
  useTheme: () => mockTheme,
  tokens: {color: {temp_purple: '#742aad', temp_purple_dark: '#492170'}},
}))
jest.mock('#/state/session', () => ({
  useSession: () => mockSession,
  useRequireAuth: () => (_cb: () => Promise<void>) => {},
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/lib/haptics', () => ({useHaptics: () => mockHaptics}))
jest.mock('#/lib/moderation', () => ({isAppLabeler: () => mockAppLabeler}))
jest.mock('#/state/cache/profile-shadow', () => ({
  useProfileShadow: (p: unknown) => mockShadow(p),
}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateProfile: (p: unknown, o: unknown) => mockModerate(p, o),
}))
jest.mock('#/state/queries/like', () => ({
  useLikeMutation: () => ({mutateAsync: mockLike, isPending: mockLikePending}),
  useUnlikeMutation: () => ({
    mutateAsync: mockUnlike,
    isPending: mockUnlikePending,
  }),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: undefined}),
}))
jest.mock('#/state/queries/labeler', () => ({
  useLabelerSubscriptionMutation: () => ({
    mutateAsync: jest.fn(),
    variables: undefined,
    reset: jest.fn(),
  }),
}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => mockControl,
  Outer: () => null,
  Content: () => null,
  TitleText: () => null,
  DescriptionText: () => null,
  Actions: () => null,
  Action: () => null,
}))
jest.mock('#/components/Button', () => ({
  Button: (p: PropsWithChildren<P>) => {
    'use no memo'
    mockButton(p)
    const children = p.children
    return (
      <MockView>
        {typeof children === 'function'
          ? (children as (p: unknown) => React.ReactNode)({
              hovered: false,
              focused: false,
              pressed: false,
            })
          : children}
      </MockView>
    )
  },
  ButtonIcon: () => null,
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Link', () => ({
  Link: (p: P) => {
    'use no memo'
    mockLink(p)
    return (
      <MockView>
        {(p.children as (p: unknown) => React.ReactNode)({
          hovered: false,
          focused: false,
          pressed: false,
        })}
      </MockView>
    )
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (m: string, o?: unknown) => mockToast(m, o),
}))
jest.mock('#/view/com/profile/ProfileMenu', () => ({ProfileMenu: () => null}))
jest.mock('#/components/dms/MessageProfileButton', () => ({
  MessageProfileButton: () => null,
}))
jest.mock('#/features/inviteFriends', () => ({InviteFriendsDialog: () => null}))
jest.mock('./EditProfileDialog', () => ({EditProfileDialog: () => null}))
jest.mock('#/components/icons/SvgIconHeart2', () => ({
  Heart2_Filled_Stroke2_Corner0_Rounded: (p: P) => (
    <MockText>{'filled:' + String(p.fill)}</MockText>
  ),
  Heart2_Stroke2_Corner0_Rounded: (p: P) => (
    <MockText>{'outline:' + String(p.fill)}</MockText>
  ),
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

const profile = {
  did: 'did:plc:owner',
  handle: 'owner.test',
  displayName: 'Owner',
} as Props['profile']
const labeler = {
  uri: 'at://labeler',
  cid: 'cid',
  creator: {handle: 'creator.test', did: 'did:plc:creator'},
  likeCount: 1,
} as unknown as Props['labeler']
const description = {text: 'sample'} as NonNullable<Props['descriptionRT']>
const moderationOpts = {} as Props['moderationOpts']
const props: Props = {
  profile,
  labeler,
  descriptionRT: description,
  moderationOpts,
}
function last(fn: jest.Mock<void, [P]>): P {
  const value = fn.mock.calls.at(-1)?.[0]
  if (!value) throw new Error('Missing component call')
  return value
}
function likeButton(): P {
  const value = mockButton.mock.calls
    .filter(([p]) => p.testID === 'toggleLikeBtn')
    .at(-1)?.[0]
  if (!value) throw new Error('Missing like button')
  return value
}
function reset() {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockIos = true
  mockNative = true
  mockSession = {currentAccount: {did: 'did:plc:viewer'}, hasSession: true}
  mockBlur = false
  mockAppLabeler = false
  mockGerm = false
  mockLikePending = false
  mockUnlikePending = false
  mockLike.mockResolvedValue({uri: 'at://liked'})
  mockUnlike.mockResolvedValue(undefined)
}
describe.each([['port', ProfileHeaderLabeler]] as const)(
  'labeler profile %s',
  (_name, Component) => {
    beforeEach(reset)
    test.each(['en', 'de'])(
      'preserves actual rendered like/unlike, plural and raw rejection semantics (%s)',
      async locale => {
        i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
        const germ = {showButtonTo: 'everyone'}
        const p = {
          ...profile,
          associated: {germ},
        } as unknown as Props['profile']
        mockGerm = true
        const tree = await renderAsync(
          <I18nProvider i18n={i18n}>
            <Component {...props} profile={p} />
          </I18nProvider>,
        )
        expect(mockShadow).toHaveBeenCalledWith(p)
        expect(last(mockShell)).toMatchObject({
          profile: p,
          moderation: mockDecision,
          hideBackButton: false,
        })
        expect(last(mockDescription)).toMatchObject({
          value: description,
          authorHandle: p.handle,
          numberOfLines: 15,
          enableTags: true,
          shouldProxyLinks: true,
        })
        expect(last(mockDescription)).not.toHaveProperty('selectable')
        expect(last(mockLinks)).toMatchObject({profile: p, hidden: false})
        expect(mockGermShown).toHaveBeenCalledWith(germ, p, 'did:plc:viewer')
        expect(last(mockGermButton)).toEqual({profile: p, germ})
        expect(mockMetrics).not.toHaveBeenCalled()
        expect(last(mockLink).to).toEqual({
          screen: 'ProfileLabelerLikedBy',
          params: {name: 'creator.test'},
        })
        expect(last(mockLink).label).toBe(
          locale === 'en' ? 'Liked by 1 user' : 'Gefällt 1 Nutzer',
        )
        expect(
          tree.getByText(
            locale === 'en' ? 'Liked by 1 user' : 'Gefällt 1 Nutzer',
          ),
        ).toBeTruthy()
        expect(tree.getByText('outline:#666')).toBeTruthy()
        const firstPress = likeButton().onPress as () => Promise<void>
        mockLike.mockImplementationOnce(input => {
          mockTrace.push(['like', input])
          return Promise.resolve({uri: 'at://liked'})
        })
        mockTrace.length = 0
        await act(async () => {
          await firstPress()
        })
        expect(mockTrace.slice(0, 2)).toEqual([
          ['tap'],
          ['like', {uri: labeler.uri, cid: labeler.cid}],
        ])
        expect(tree.getByText('filled:#ff3344')).toBeTruthy()
        expect(last(mockLink).label).toBe(
          locale === 'en' ? 'Liked by 2 users' : 'Gefällt 2 Nutzern',
        )
        expect(
          tree.getByText(
            locale === 'en' ? 'Liked by 2 users' : 'Gefällt 2 Nutzern',
          ),
        ).toBeTruthy()
        const secondPress = likeButton().onPress as () => Promise<void>
        expect(secondPress).not.toBe(firstPress)
        await act(async () => {
          await secondPress()
        })
        expect(mockUnlike).toHaveBeenCalledWith({uri: 'at://liked'})
        expect(tree.getByText('outline:#666')).toBeTruthy()
        const raw = {message: {raw: true}, RE_EXN_ID: 'spoof'}
        // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Preserve raw native JS catch.
        mockLike.mockRejectedValueOnce(raw)
        await act(async () => {
          await (likeButton().onPress as () => Promise<void>)()
        })
        expect(mockLog.mock.calls.at(-1)?.[0]).toBe(
          'Failed to toggle labeler like',
        )
        expect(
          (mockLog.mock.calls.at(-1)?.[1] as {message: unknown}).message,
        ).toBe(raw.message)
        expect(mockToast.mock.calls.at(-1)?.[1]).toEqual({type: 'error'})
        expect(tree.getByText('outline:#666')).toBeTruthy()
        await tree.unmountAsync()
      },
    )
    test('preserves own metrics and hides app labeler/placeholder actions', async () => {
      i18n.loadAndActivate({locale: 'en', messages: en})
      mockSession = {hasSession: true, currentAccount: {did: profile.did}}
      mockAppLabeler = true
      mockIos = false
      mockNative = false
      mockBlur = true
      const tree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component {...props} />
        </I18nProvider>,
      )
      expect(mockMetrics).toHaveBeenCalledWith({profile})
      expect(mockDescription).not.toHaveBeenCalled()
      expect(last(mockLinks).hidden).toBe(true)
      expect(
        mockButton.mock.calls.some(([p]) => p.testID === 'toggleLikeBtn'),
      ).toBe(false)
      expect(mockLink).not.toHaveBeenCalled()
      await tree.unmountAsync()
      mockMetrics.mockClear()
      mockLinks.mockClear()
      const p = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component {...props} isPlaceholderProfile />
        </I18nProvider>,
      )
      expect(mockMetrics).not.toHaveBeenCalled()
      expect(mockLinks).not.toHaveBeenCalled()
      await p.unmountAsync()
    })
    test('bootstraps existing like, fallback creator DID, disabled state', async () => {
      i18n.loadAndActivate({locale: 'en', messages: en})
      mockSession = {hasSession: false}
      mockLikePending = true
      const initial = {
        ...labeler,
        creator: {...labeler.creator, handle: ''},
        viewer: {like: 'at://existing'},
        likeCount: 0,
      } as unknown as Props['labeler']
      const tree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component {...props} labeler={initial} />
        </I18nProvider>,
      )
      expect(likeButton().disabled).toBe(true)
      expect(last(mockLink).to).toEqual({
        screen: 'ProfileLabelerLikedBy',
        params: {name: 'did:plc:creator'},
      })
      expect(last(mockLink).label).toBe('Liked by 0 users')
      expect(tree.getByText('filled:#ff3344')).toBeTruthy()
      await tree.unmountAsync()
    })
  },
)
