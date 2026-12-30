import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, renderAsync} from '@testing-library/react-native'

import {getUserDisplayName} from '#/lib/getUserDisplayName'
import {type DialogControlProps} from '#/components/Dialog/types'
import {VerificationsDialog} from '#/components/verification/VerificationsDialog'
import {type FullVerificationState} from '#/components/verification/verificationState'
import {VerifierDialog} from '#/components/verification/VerifierDialog'
import {type app} from '#/lexicons'

type Profile = app.bsky.actor.defs.ProfileViewBasic
type Verification = app.bsky.actor.defs.VerificationView
const alice: Profile = {
  did: 'did:plc:a',
  handle: 'a.test',
  displayName: ' Alice ✓ ',
}
const bob: Profile = {did: 'did:plc:b', handle: 'b.test', displayName: 'Bob'}
const issue: Verification = {
  issuer: alice.did,
  uri: 'at://did:plc:a/app.bsky.graph.verification/abc',
  isValid: true,
  createdAt: '2026-01-01T00:00:00.000Z',
}
const unknownIssue: Verification = {
  ...issue,
  issuer: 'did:plc:unknown',
  uri: 'at://did:plc:unknown/app.bsky.graph.verification/abc',
  isValid: false,
}
const profile: Profile = {
  ...bob,
  verification: {
    verifiedStatus: 'valid',
    trustedVerifierStatus: 'none',
    verifications: [issue, unknownIssue],
  },
}
const state: FullVerificationState = {
  profile: {
    role: 'default',
    isVerified: true,
    showBadge: true,
    wasVerified: false,
    isViewer: false,
  },
  viewer: {role: 'verifier', isVerified: true, hasIssuedVerification: true},
}
const mockOpts: ModerationOpts = {
  userDid: alice.did,
  prefs: {
    adultContentEnabled: false,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
let mockAccount: {did: string} | undefined
let mockModerationOpts: ModerationOpts | undefined
let mockMobile = false
let mockControls = 0
let mockQueries: Record<string, {data?: Profile; error?: Error}> = {}
const mockCalls: unknown[] = []
const mockImageSources: unknown[] = []
const mockPromptProps: unknown[] = []
const outer: DialogControlProps = {
  id: 'outer',
  ref: {current: null},
  open: () => {
    mockCalls.push('outer-open')
  },
  close: () => {
    mockCalls.push('outer-close')
  },
}

jest.mock('#/alf', () => ({
  atoms: {
    w_full: {width: '100%'},
    gap_lg: {gap: 10},
    rounded_md: {borderRadius: 8},
    overflow_hidden: {overflow: 'hidden'},
    gap_sm: {gap: 6},
    text_2xl: {fontSize: 24},
    font_semi_bold: {fontWeight: '600'},
    text_md: {fontSize: 14},
    text_sm: {fontSize: 12},
    flex1: {flex: 1},
    flex_col: {flexDirection: 'column'},
    flex_row: {flexDirection: 'row'},
    align_center: {alignItems: 'center'},
  },
  useTheme: () => ({
    palette: {primary_500: '#b00'},
    atoms: {
      bg_contrast_25: {backgroundColor: '#eee'},
      text_contrast_medium: {color: '#555'},
    },
  }),
  useBreakpoints: () => ({gtMobile: !mockMobile}),
  web: (value: unknown) => (mockMobile ? undefined : value),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModerationOpts,
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: ({did}: {did: string}) => mockQueries[did] ?? {},
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (...args: unknown[]) => {
      mockCalls.push(args)
    },
  }),
}))
jest.mock('expo-image', () => ({
  Image: ({source, alt}: {source: unknown; alt: string}) => {
    mockImageSources.push(source)
    return <MockText>{alt}</MockText>
  },
}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (Icon: unknown) => Icon,
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Dialog/DialogContent', () => {
  const dialog = jest.requireMock<typeof import('#/components/Dialog')>(
    '#/components/Dialog',
  )
  return {HandleView$make: dialog.Handle, CloseView$make: dialog.Close}
})
jest.mock('#/components/Dialog', () => ({
  useDialogControl: (): DialogControlProps => {
    const id = String(mockControls++)
    return {
      id,
      ref: {current: null},
      open: () => {
        mockCalls.push(`open:${id}`)
      },
      close: () => {
        mockCalls.push(`close:${id}`)
      },
    }
  },
  Outer: ({children}: {children: React.ReactNode}) => (
    <MockView>{children}</MockView>
  ),
  Handle: () => <MockView testID="handle" />,
  Close: () => <MockView testID="close" />,
  ScrollableInner: ({
    label,
    children,
  }: {
    label: string
    children: React.ReactNode
  }) => <MockView testID={label}>{children}</MockView>,
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    children,
    onPress,
  }: {
    label: string
    children: React.ReactNode
    onPress: () => void
  }) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonIcon: () => <MockView testID="button-icon" />,
  ButtonText: ({children}: {children: React.ReactNode}) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Link', () => ({
  Link: ({
    label,
    children,
    onPress,
    to,
  }: {
    label: string
    children: React.ReactNode
    onPress: () => void
    to: string
  }) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint=""
      testID={to}
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: {children: React.ReactNode}) => (
    <MockView testID="warning">
      <MockText>{children}</MockText>
    </MockView>
  ),
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Outer: ({children}: {children: React.ReactNode}) => (
    <MockView>{children}</MockView>
  ),
  Header: ({children}: {children: React.ReactNode}) => (
    <MockView>{children}</MockView>
  ),
  AvatarPlaceholder: () => <MockView testID="avatar-placeholder" />,
  NameAndHandlePlaceholder: () => <MockView testID="name-placeholder" />,
  Avatar: ({profile}: {profile: Profile}) => (
    <MockView testID={`avatar:${profile.did}`} />
  ),
  Name: ({profile}: {profile: Profile}) => (
    <MockText>{profile.handle}</MockText>
  ),
  Link: ({
    profile,
    children,
    onPress,
  }: {
    profile: Profile
    children: React.ReactNode
    onPress: () => void
  }) => (
    <MockPressable testID={`profile-link:${profile.did}`} onPress={onPress}>
      {children}
    </MockPressable>
  ),
}))
jest.mock('#/components/verification/VerificationRemovePrompt', () => {
  const VerificationRemovePrompt = ({
    control,
    profile,
    verifications,
    onConfirm,
  }: {
    control: DialogControlProps
    profile: Profile
    verifications: Verification[]
    onConfirm: () => void
  }) => {
    'use no memo'
    mockPromptProps.push({control: control.id, profile, verifications})
    return (
      <MockPressable testID={`confirm:${control.id}`} onPress={onConfirm} />
    )
  }
  return {VerificationRemovePrompt, make: VerificationRemovePrompt}
})
const local = setupI18n({locale: 'en', messages: {en: {}}})
const wrap = (element: React.ReactElement) => (
  <I18nProvider i18n={local}>{element}</I18nProvider>
)
beforeEach(() => {
  mockAccount = {did: alice.did}
  mockModerationOpts = mockOpts
  mockMobile = false
  mockControls = 0
  mockQueries = {
    [alice.did]: {data: alice},
    'did:plc:unknown': {error: new Error('unknown')},
  }
  mockCalls.length = 0
  mockImageSources.length = 0
  mockPromptProps.length = 0
})

it('renders original display-name fallback and verifier illustration with nested inline icon', async () => {
  expect(getUserDisplayName(alice)).toBe('Alice')
  expect(getUserDisplayName({...alice, displayName: undefined})).toContain(
    '@a.test',
  )
  const screen = await renderAsync(
    wrap(
      <VerifierDialog
        profile={bob}
        control={outer}
        verificationState={state}
      />,
    ),
  )
  expect(screen.getByText('Bob is a trusted verifier')).toBeTruthy()
  expect(
    screen.getByText(/Accounts with a scalloped blue check mark/),
  ).toBeTruthy()
  expect(mockImageSources).toHaveLength(1)
  expect(mockImageSources[0]).toBeDefined()
  fireEvent.press(
    screen.getByLabelText('Learn more about verification on Bluesky'),
  )
  fireEvent.press(screen.getByLabelText('Close dialog'))
  expect(mockCalls).toEqual([
    ['verification:learn-more', {location: 'verifierDialog'}],
    'outer-close',
  ])
})

it('renders issuer rows, unknown verifier and invalid warning only for viewer, preserves close and prompt actions', async () => {
  const screen = await renderAsync(
    wrap(
      <VerificationsDialog
        profile={profile}
        control={outer}
        verificationState={{
          ...state,
          profile: {...state.profile, isViewer: true},
        }}
      />,
    ),
  )
  expect(screen.getByText('You are verified')).toBeTruthy()
  expect(screen.getByText('Unknown verifier')).toBeTruthy()
  expect(
    screen.getByText('Some of your verifications are invalid.'),
  ).toBeTruthy()
  expect(mockPromptProps).toEqual([
    {control: '0', profile, verifications: [issue]},
    {control: '1', profile, verifications: [unknownIssue]},
  ])
  fireEvent.press(screen.getByTestId(`profile-link:${alice.did}`))
  fireEvent.press(screen.getByLabelText('Remove verification'))
  expect(mockCalls).toEqual(['outer-close', 'open:0'])
  fireEvent.press(screen.getByTestId('confirm:0'))
  expect(mockCalls.at(-1)).toBe('outer-close')
})

it('shows loading placeholders and hides remove action when viewer cannot administer', async () => {
  mockAccount = {did: bob.did}
  mockQueries = {}
  const screen = await renderAsync(
    wrap(
      <VerificationsDialog
        profile={profile}
        control={outer}
        verificationState={state}
      />,
    ),
  )
  expect(screen.getAllByTestId('avatar-placeholder')).toHaveLength(2)
  expect(screen.getAllByTestId('name-placeholder')).toHaveLength(2)
  expect(screen.queryByLabelText('Remove verification')).toBeNull()
  expect(
    screen.queryByText('Some of your verifications are invalid.'),
  ).toBeNull()
})
