import {
  type Insets,
  Pressable as MockPressable,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  fireEvent,
  renderAsync,
  renderHookAsync,
} from '@testing-library/react-native'

import {castAsShadow} from '#/state/cache/types'
import {type DialogControlProps} from '#/components/Dialog/types'
import {VerificationCheck} from '#/components/verification/VerificationCheck'
import {
  shouldShowVerificationCheckButton,
  VerificationCheckButton,
} from '#/components/verification/VerificationCheckButton'
import {
  type FullVerificationState,
  useFullVerificationState,
  useSimpleVerificationState,
} from '#/components/verification/verificationState'
import {type app} from '#/lexicons'

type Profile = app.bsky.actor.defs.ProfileViewBasic
type Verification = app.bsky.actor.defs.VerificationState
const alice: Profile = {did: 'did:plc:a', handle: 'a.test'}
const bob: Profile = {did: 'did:plc:b', handle: 'b.test'}
const issue: app.bsky.actor.defs.VerificationView = {
  issuer: alice.did,
  uri: 'at://did:plc:a/app.bsky.graph.verification/abc',
  isValid: true,
  createdAt: '2026-01-01T00:00:00.000Z',
}
const verified: Profile = {
  ...bob,
  verification: {
    verifiedStatus: 'valid',
    trustedVerifierStatus: 'none',
    verifications: [issue],
  },
}
const verifier: Profile = {
  ...alice,
  verification: {
    verifiedStatus: 'none',
    trustedVerifierStatus: 'valid',
    verifications: [],
  },
}
let mockAccount: {did: string} | undefined
let mockViewer: Profile | undefined
let mockPrefs: {hideBadges: boolean} | undefined
let mockControls = 0
const mockEvents: unknown[] = []
const mockIconProps: unknown[] = []
const mockInsets = {top: 20, bottom: 20, left: 20, right: 20}
const local = setupI18n({locale: 'en', messages: {en: {}}})
const wrap = (element: React.ReactElement) => (
  <I18nProvider i18n={local}>{element}</I18nProvider>
)

jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: {verificationPrefs: mockPrefs}}),
}))
jest.mock('#/state/queries/useCurrentAccountProfile', () => ({
  useCurrentAccountProfile: () => mockViewer,
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (...args: unknown[]) => {
      mockEvents.push(args)
    },
  }),
}))
jest.mock('#/alf', () => ({
  atoms: {
    justify_end: {justifyContent: 'flex-end'},
    align_end: {alignItems: 'flex-end'},
  },
  useTheme: () => ({
    palette: {primary_500: '#b00'},
    atoms: {bg_contrast_100: {backgroundColor: '#aaa'}},
  }),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: (): DialogControlProps => {
    const id = String(mockControls++)
    return {
      id,
      ref: {current: null},
      open: () => {
        mockEvents.push(`open:${id}`)
      },
      close: () => {},
    }
  },
}))
jest.mock('#/components/verification/VerificationsDialog', () => ({
  VerificationsDialog: ({control}: {control: DialogControlProps}) => (
    <MockView testID={`verification-dialog:${control.id}`} />
  ),
  make: ({control}: {control: DialogControlProps}) => (
    <MockView testID={`verification-dialog:${control.id}`} />
  ),
}))
jest.mock('#/components/verification/VerifierDialog', () => ({
  VerifierDialog: ({control}: {control: DialogControlProps}) => (
    <MockView testID={`verifier-dialog:${control.id}`} />
  ),
  make: ({control}: {control: DialogControlProps}) => (
    <MockView testID={`verifier-dialog:${control.id}`} />
  ),
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    children,
    onPress,
    hitSlop,
  }: {
    label: string
    children: (state: {hovered: boolean}) => React.ReactNode
    onPress: (evt: {preventDefault: () => void}) => void
    hitSlop: Insets
  }) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint=""
      hitSlop={hitSlop}
      onPress={() =>
        onPress({
          preventDefault: () => {
            mockEvents.push('preventDefault')
          },
        })
      }>
      {children({hovered: true})}
    </MockPressable>
  ),
}))
jest.mock('#/components/icons/SvgIconVerifiedCheck', () => ({
  VerifiedCheck: (props: {testID?: string}) => {
    mockIconProps.push(props)
    return <MockView testID={props.testID ?? 'verified-icon'} />
  },
}))
jest.mock('#/components/icons/SvgIconVerifierCheck', () => ({
  VerifierCheck: (props: {testID?: string}) => {
    mockIconProps.push(props)
    return <MockView testID={props.testID ?? 'verifier-icon'} />
  },
}))

beforeEach(() => {
  mockAccount = {did: alice.did}
  mockViewer = verifier
  mockPrefs = {hideBadges: false}
  mockControls = 0
  mockEvents.length = 0
  mockIconProps.length = 0
})

it('keeps state memoization and trusted verifier/default role object shape', async () => {
  const simple = await renderHookAsync(() =>
    useSimpleVerificationState({profile: verifier}),
  )
  expect(simple.result.current).toEqual({
    role: 'verifier',
    isVerified: true,
    showBadge: true,
  })
  const previous = simple.result.current
  await simple.rerenderAsync(undefined)
  expect(simple.result.current).toBe(previous)
  await simple.unmountAsync()
  const full = await renderHookAsync(() =>
    useFullVerificationState({profile: verified}),
  )
  expect(full.result.current).toEqual({
    profile: {
      role: 'default',
      isVerified: true,
      showBadge: true,
      wasVerified: false,
      isViewer: false,
    },
    viewer: {role: 'verifier', isVerified: true, hasIssuedVerification: true},
  })
  const original = full.result.current
  await full.rerenderAsync(undefined)
  expect(full.result.current).toBe(original)
  await full.unmountAsync()
  mockPrefs = {hideBadges: true}
  mockViewer = bob
  const hidden = await renderHookAsync(() =>
    useFullVerificationState({
      profile: {
        ...verified,
        verification: {
          ...(verified.verification as Verification),
          verifiedStatus: 'invalid',
        },
      },
    }),
  )
  expect(hidden.result.current.profile).toEqual({
    role: 'default',
    isVerified: false,
    showBadge: false,
    wasVerified: true,
    isViewer: false,
  })
  expect(hidden.result.current.viewer).toEqual({
    role: 'default',
    isVerified: false,
  })
})

it('only forwards actual SVG props and chooses the verifier icon', async () => {
  const screen = await renderAsync(
    <VerificationCheck verifier width={17} fill="#abc" testID="forwarded" />,
  )
  expect(screen.getByTestId('forwarded')).toBeTruthy()
  expect(mockIconProps[0]).toEqual({
    width: 17,
    fill: '#abc',
    testID: 'forwarded',
  })
  expect(mockIconProps[0]).not.toHaveProperty('verifier')
})

it('dispatches the correct dialog after prevention and analytics event', async () => {
  const screen = await renderAsync(
    wrap(
      <VerificationCheckButton
        profile={castAsShadow(verified)}
        width={17}
        hitSlop={mockInsets}
      />,
    ),
  )
  fireEvent.press(screen.getByLabelText("View this user's verifications"))
  expect(mockEvents).toEqual([
    'preventDefault',
    ['verification:badge:click', {}],
    'open:0',
  ])
  await screen.unmountAsync()
  mockControls = 0
  mockEvents.length = 0
  const self = await renderAsync(
    wrap(
      <VerificationCheckButton
        profile={castAsShadow(verifier)}
        width={17}
        hitSlop={mockInsets}
      />,
    ),
  )
  fireEvent.press(self.getByLabelText('View your verifications'))
  expect(mockEvents).toEqual([
    'preventDefault',
    ['verification:badge:click', {}],
    'open:1',
  ])
})

it('preserves hidden badge policy and previously issued verification visibility', () => {
  const state: FullVerificationState = {
    profile: {
      role: 'default',
      isVerified: false,
      wasVerified: true,
      isViewer: false,
      showBadge: false,
    },
    viewer: {role: 'default', isVerified: false},
  }
  expect(shouldShowVerificationCheckButton(state)).toBe(false)
  expect(
    shouldShowVerificationCheckButton({
      ...state,
      profile: {...state.profile, isViewer: true},
    }),
  ).toBe(true)
  expect(
    shouldShowVerificationCheckButton({
      ...state,
      viewer: {role: 'verifier', isVerified: true, hasIssuedVerification: true},
    }),
  ).toBe(true)
})
