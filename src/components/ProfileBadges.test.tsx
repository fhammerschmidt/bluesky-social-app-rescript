import {
  type Insets,
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {BetaBadge, BetaBadgeButton} from '#/components/BetaBadge'
import {BotBadgeButton, isBotAccount} from '#/components/BotBadge'
import {type DialogControlProps} from '#/components/Dialog/types'
import {ProfileBadges} from '#/components/ProfileBadges'
import {type app} from '#/lexicons'

const own: app.bsky.actor.defs.ProfileViewBasic = {
  did: 'did:plc:a',
  handle: 'a.test',
  labels: [
    {
      src: 'did:plc:a',
      uri: 'did:plc:a',
      val: 'bot',
      cts: '2026-01-01T00:00:00Z',
    },
  ],
}
const other: app.bsky.actor.defs.ProfileViewBasic = {
  did: 'did:plc:b',
  handle: 'b.test',
  labels: [
    {
      src: 'did:plc:a',
      uri: 'did:plc:b',
      val: 'bot',
      cts: '2026-01-01T00:00:00Z',
    },
  ],
}
let mockAccount: {did: string} | undefined
let mockBeta = false
let mockVerification = {role: 'verifier', showBadge: true}
let mockShadow: app.bsky.actor.defs.ProfileViewBasic | undefined
let mockScale = 1.5
let mockNativeScale = 2
let mockHovered = false
const mockEvents: unknown[] = []
let mockCloseCallback: (() => void) | undefined
const mockControl: DialogControlProps = {
  id: 'dialog',
  ref: {current: null},
  open: () => {
    mockEvents.push('open')
  },
  close: callback => {
    mockEvents.push('close')
    mockCloseCallback = callback
  },
}
const mockInsets = {top: 20, bottom: 20, left: 20, right: 20}
const mockSetters: Array<(value: boolean) => void> = []

jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: {bskyAppState: {isBetaUser: mockBeta}}}),
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useProfileShadow: (profile: app.bsky.actor.defs.ProfileViewBasic) =>
    mockShadow ?? profile,
}))
jest.mock('#/components/verification/verificationState', () => ({
  useSimpleVerificationState: () => mockVerification,
}))
jest.mock('#/alf/util/dimensions', () => ({
  useNativeFontScale: () => mockNativeScale,
}))
jest.mock('#/alf', () => ({
  atoms: {
    rounded_full: {borderRadius: 999},
    gap_2xs: {gap: 2},
    gap_xs: {gap: 4},
    px_2xs: {paddingHorizontal: 2},
    flex_row: {flexDirection: 'row'},
    align_center: {alignItems: 'center'},
  },
  useAlf: () => ({fonts: {scaleMultiplier: mockScale}}),
  useTheme: () => ({
    palette: {primary_50: '#aaa', primary_500: '#b00'},
    atoms: {
      text_contrast_medium: {color: '#444'},
      text_contrast_high: {color: '#111'},
    },
  }),
  web: (value: unknown) => value,
}))
jest.mock('#/components/verification/VerificationCheck', () => ({
  VerificationCheck: ({
    verifier,
    width,
  }: {
    verifier: boolean
    width: number
  }) => <MockView testID={`verification:${String(verifier)}:${width}`} />,
  make: ({verifier, width}: {verifier: boolean; width: number}) => (
    <MockView testID={`verification:${String(verifier)}:${width}`} />
  ),
}))
jest.mock('#/components/verification/VerificationCheckButton', () => ({
  VerificationCheckButton: ({
    width,
    hitSlop,
  }: {
    width: number
    hitSlop: Insets
  }) => <MockPressable testID={`verification:${width}`} hitSlop={hitSlop} />,
  make: ({width, hitSlop}: {width: number; hitSlop: Insets}) => (
    <MockPressable testID={`verification:${width}`} hitSlop={hitSlop} />
  ),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (Icon: unknown) => Icon,
}))
jest.mock('#/components/Tooltip', () => {
  const mock = {
    Outer: ({
      children,
      visible,
      onVisibleChange,
    }: {
      children: React.ReactNode
      visible: boolean
      onVisibleChange: (value: boolean) => void
    }) => {
      mockSetters.push(onVisibleChange)
      return (
        <MockView testID={`tooltip:${String(visible)}`}>{children}</MockView>
      )
    },
    Target: ({children}: {children: React.ReactNode}) => (
      <MockView>{children}</MockView>
    ),
    BubbleText: ({
      children,
      label,
    }: {
      children: React.ReactNode
      label: string
    }) => (
      <MockText accessibilityLabel={label} accessibilityHint="">
        {children}
      </MockText>
    ),
  }
  return {
    ...mock,
    OuterView$make: mock.Outer,
    TargetView$make: mock.Target,
    BubbleTextView$make: mock.BubbleText,
  }
})
jest.mock('#/components/Pressable', () => ({
  Pressable: ({
    children,
    accessibilityLabel,
    onPress,
    style,
    hitSlop,
  }: {
    children: React.ReactNode
    accessibilityLabel: string
    onPress: () => void
    style: (state: {
      hovered: boolean
    }) => import('react-native').StyleProp<import('react-native').ViewStyle>
    hitSlop: Insets
  }) => (
    <MockPressable
      accessibilityLabel={accessibilityLabel}
      accessibilityHint=""
      hitSlop={hitSlop}
      onPress={onPress}
      style={style({hovered: mockHovered})}>
      {children}
    </MockPressable>
  ),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  Outer: ({children}: {children: React.ReactNode}) => (
    <MockView>{children}</MockView>
  ),
  ScrollableInner: ({
    children,
    label,
  }: {
    children: React.ReactNode
    label: string
  }) => (
    <MockView accessibilityLabel={label} accessibilityHint="">
      {children}
    </MockView>
  ),
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    children,
    label,
    onPress,
    hitSlop,
  }: {
    children: React.ReactNode | ((s: {hovered: boolean}) => React.ReactNode)
    label: string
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
      {typeof children === 'function'
        ? children({hovered: mockHovered})
        : children}
    </MockPressable>
  ),
  ButtonText: ({children}: {children: React.ReactNode}) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (...args: unknown[]) => {
      mockEvents.push(args)
    },
  }),
}))
jest.mock('#/Navigation', () => ({
  navigate: (route: unknown) => {
    mockEvents.push(route)
  },
}))

const local = setupI18n({locale: 'en', messages: {en: {}}})
const wrap = (element: React.ReactElement) => (
  <I18nProvider i18n={local}>{element}</I18nProvider>
)
beforeEach(() => {
  mockAccount = {did: own.did}
  mockBeta = true
  mockVerification = {role: 'verifier', showBadge: true}
  mockShadow = undefined
  mockScale = 1.5
  mockNativeScale = 2
  mockHovered = false
  mockEvents.length = 0
  mockSetters.length = 0
  mockCloseCallback = undefined
})

it('only accepts a self-applied bot label and renders beta badge solely for opted-in self', async () => {
  expect(isBotAccount(own)).toBe(true)
  expect(isBotAccount(other)).toBe(false)
  const ownScreen = await renderAsync(
    wrap(<BetaBadge profile={own} width={8} padding={2} />),
  )
  expect(ownScreen.toJSON()).toBeTruthy()
  await ownScreen.unmountAsync()
  const otherScreen = await renderAsync(
    wrap(<BetaBadge profile={other} width={8} padding={2} />),
  )
  expect(otherScreen.toJSON()).toBeNull()
})

it('toggles tooltip and keeps the original stable native setter callback', async () => {
  const screen = await renderAsync(
    wrap(
      <BetaBadgeButton
        profile={own}
        width={8}
        padding={2}
        hitSlop={mockInsets}
      />,
    ),
  )
  const first = mockSetters[0]
  expect(screen.getByTestId('tooltip:false')).toBeTruthy()
  fireEvent.press(
    screen.getAllByLabelText('Beta features enabled', {exact: true})[0],
  )
  expect(screen.getByTestId('tooltip:true')).toBeTruthy()
  expect(mockSetters.at(-1)).toBe(first)
  act(() => {
    first(false)
  })
  expect(screen.getByTestId('tooltip:false')).toBeTruthy()
})

it('preserves bot press event order and navigation after dialog closes', async () => {
  const screen = await renderAsync(
    wrap(<BotBadgeButton profile={own} width={16} hitSlop={mockInsets} />),
  )
  fireEvent.press(screen.getAllByLabelText('Automated account')[0])
  expect(mockEvents).toEqual([
    'preventDefault',
    ['bot:badge:click', {}],
    'open',
  ])
  fireEvent.press(screen.getByLabelText('Open settings'))
  expect(mockEvents.at(-1)).toBe('close')
  act(() => {
    mockCloseCallback?.()
  })
  expect(mockEvents.at(-1)).toEqual({
    name: 'AutomationLabelSettings',
    params: undefined,
  })
})

it('scales badges and distributes touch padding across visible neighboring badges', async () => {
  const screen = await renderAsync(
    wrap(<ProfileBadges profile={own} interactive size="sm" />),
  )
  const verification = screen.getByTestId('verification:36')
  expect(verification.props.hitSlop).toEqual({
    top: 20,
    bottom: 20,
    left: 20,
    right: 1,
  })
  const beta = screen.getAllByLabelText('Beta features enabled')[0]
  expect(beta.props.hitSlop).toEqual({top: 20, bottom: 20, left: 1, right: 1})
  const bot = screen.getAllByLabelText('Automated account')[0]
  expect(bot.props.hitSlop).toEqual({top: 20, bottom: 20, left: 1, right: 20})
})
