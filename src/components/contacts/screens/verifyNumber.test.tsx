import {createElement, type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, fireEvent, render, waitFor} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {app as mockApp} from '#/lexicons'
import {FindContactsGoBackContext} from '../contactsFlowState'
import {VerifyNumber} from './VerifyNumber'

const mockEvents: unknown[] = []
let mockFailure: unknown
let mockDeferred = false
let mockComplete: () => void = () => {}
let mockOtp:
  | {
      label: string
      value: string
      onChange: (code: string) => void
      onComplete: (code: string) => void
    }
  | undefined
const mockTheme = {
  atoms: {text_contrast_medium: {color: '#333'}},
  palette: {positive_500: '#0b0', negative_500: '#b00'},
}
function mockMethod(method: unknown) {
  if (method === mockApp.bsky.contact.verifyPhone) return 'verifyPhone'
  if (method === mockApp.bsky.contact.startPhoneVerification)
    return 'startPhoneVerification'
  throw new Error('Unexpected non-synthetic SDK method')
}
const mockClient = {
  call: (method: unknown, params: unknown) => {
    const name = mockMethod(method)
    mockEvents.push(['call', name, params, Date.now()])
    const value =
      name === 'verifyPhone'
        ? {token: 'synthetic-verification-token'}
        : {unused: true}
    if (mockDeferred) {
      return new Promise((resolve, reject) => {
        mockComplete = () => {
          if (mockFailure) {
            // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw native rejections
            reject(mockFailure)
          } else resolve(value)
        }
      })
    }
    if (mockFailure) {
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw native rejections
      return Promise.reject(mockFailure)
    }
    return Promise.resolve(value)
  },
}
jest.mock('#/state/session', () => ({useAppviewClient: () => mockClient}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (...args: unknown[]) =>
      mockEvents.push(['metric', ...args, Date.now()]),
  }),
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockEvents.push(['log', ...args])},
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (err: unknown) => String(err),
  isNetworkError: (err: unknown) => err === 'network',
}))
jest.mock('#/lib/xrpcErrorPolicy', () => ({
  matchXrpcError: (reason: unknown, method: unknown) => {
    mockEvents.push(['match', mockMethod(method)])
    return typeof reason === 'string' ? reason : undefined
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  useGutters: (value: unknown) => ({gutters: value}),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/icons/SvgIconCircleCheck', () => ({
  CircleCheck_Stroke2_Corner0_Rounded: (props: unknown) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').View,
        {...(props as object), testID: 'check'},
      ),
}))
jest.mock('#/components/icons/SvgIconWarning', () => ({
  Warning_Stroke2_Corner0_Rounded: (props: unknown) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').View,
        {...(props as object), testID: 'warning'},
      ),
}))
jest.mock('#/components/icons/SvgIconArrowRotate', () => ({
  ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {Text, Pressable, View} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ButtonText: Text,
    ButtonIcon: () => R.createElement(View, {testID: 'button-icon'}),
    Button: ({
      label,
      disabled,
      onPress,
      children,
      ...rest
    }: {
      label: string
      disabled?: boolean
      onPress: () => void
      children: ReactNode
    }) =>
      R.createElement(
        Pressable,
        {
          ...rest,
          accessibilityRole: 'button',
          accessibilityLabel: label,
          disabled,
          onPress,
          testID: 'button-' + label,
        },
        children,
      ),
  }
})
jest.mock('#/components/Layout', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Content: View,
    Header: {
      Outer: View,
      BackButton: (props: {onPress?: () => void}) =>
        R.createElement(Pressable, {testID: 'back', ...props}),
      Content: View,
      Slot: View,
    },
  }
})
jest.mock('#/screens/Onboarding/OnboardingLayout', () => ({
  OnboardingPosition: () => null,
}))
jest.mock('../components/OTPInput', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {TextInput} =
      jest.requireActual<typeof import('react-native')>('react-native')
  const component = (props: NonNullable<typeof mockOtp>) => {
    mockOtp = props
    return R.createElement(TextInput, {
      accessibilityLabel: props.label,
      value: props.value,
      onChangeText: props.onChange,
      testID: 'otp',
    })
  }
  return {OTPInput: component, make: component}
})
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
function normalize(value: unknown): unknown {
  if (typeof value === 'function') return '[callback]'
  if (value instanceof Error) return {name: value.name, message: value.message}
  if (Array.isArray(value)) return value.map(normalize)
  if (value && typeof value === 'object')
    return Object.fromEntries(
      Object.entries(value).map(([k, v]) => [k, normalize(v)]),
    )
  return value
}
type Scenario = {
  action: 'verify' | 'resend' | 'countdown'
  failure?: unknown
  pending?: boolean
  directComplete?: boolean
  context?: 'Onboarding' | 'Standalone'
  lastSentAt?: number
  afterError?: boolean
}

async function exercise(scenario: Scenario, locale: (typeof locales)[number]) {
  jest.useFakeTimers().setSystemTime(new Date('2026-01-01T00:00:00Z'))
  const start = Date.now()
  mockEvents.length = 0
  mockFailure = scenario.failure
  mockDeferred = !!scenario.pending
  const query = new QueryClient({
    defaultOptions: {mutations: {retry: false, gcTime: Infinity}},
  })
  const clearSpy = jest.spyOn(global, 'clearInterval')
  const props = {
    state: {
      step: '2: verify number' as const,
      phoneCountryCode: 'US' as const,
      phoneNumber: '2025550123',
      lastSentAt:
        scenario.lastSentAt === undefined
          ? null
          : new Date(start - scenario.lastSentAt),
    },
    dispatch: (value: unknown) =>
      mockEvents.push(['dispatch', value, Date.now()]),
    context: scenario.context ?? ('Onboarding' as const),
    onSkip: () => mockEvents.push('skip'),
  }
  const tree = render(
    <QueryClientProvider client={query}>
      <I18nProvider i18n={locale}>
        <FindContactsGoBackContext.Provider
          value={() => mockEvents.push('back')}>
          {createElement(VerifyNumber, props)}
        </FindContactsGoBackContext.Provider>
      </I18nProvider>
    </QueryClientProvider>,
  )
  const snapshots: unknown[] = [normalize(tree.toJSON())]
  const button = () => tree.getAllByRole('button').at(-1)!
  try {
    fireEvent.press(tree.getByTestId('back'), {
      preventDefault: () => mockEvents.push('preventDefault'),
    })
    if (scenario.action === 'countdown') {
      fireEvent.press(button())
      expect(mockEvents).toEqual(['preventDefault', 'back'])
      await act(async () => {
        jest.advanceTimersByTime(1000)
        await Promise.resolve()
      })
      snapshots.push(normalize(tree.toJSON()))
      await act(async () => {
        jest.advanceTimersByTime(29000)
        await Promise.resolve()
      })
      snapshots.push(normalize(tree.toJSON()))
      fireEvent.press(button())
    } else if (scenario.action === 'verify') {
      act(() => {
        if (!scenario.directComplete) mockOtp!.onChange('123456')
        mockOtp!.onComplete('123456')
      })
    } else fireEvent.press(button())
    await waitFor(() =>
      expect(mockEvents.some(x => Array.isArray(x) && x[0] === 'call')).toBe(
        true,
      ),
    )
    if (scenario.pending) {
      await waitFor(() => expect(query.isMutating()).toBe(1))
      snapshots.push(normalize(tree.toJSON()))
      await act(async () => {
        mockComplete()
        await Promise.resolve()
      })
    }
    await waitFor(() => expect(query.isMutating()).toBe(0))
    await act(async () => {
      jest.advanceTimersByTime(0)
      await Promise.resolve()
    })
    snapshots.push(normalize(tree.toJSON()))
    if (scenario.afterError) {
      mockFailure = undefined
      mockDeferred = false
      fireEvent.press(button())
      await waitFor(() =>
        expect(
          mockEvents.filter(x => Array.isArray(x) && x[0] === 'call'),
        ).toHaveLength(2),
      )
      await waitFor(() => expect(query.isMutating()).toBe(0))
      await act(async () => {
        jest.advanceTimersByTime(0)
        await Promise.resolve()
      })
      snapshots.push(normalize(tree.toJSON()))
    }
    if (
      scenario.action === 'verify' &&
      (!scenario.failure ||
        (scenario.afterError &&
          scenario.failure === 'network' &&
          scenario.directComplete))
    ) {
      expect(mockEvents).not.toContainEqual([
        'dispatch',
        expect.anything(),
        expect.anything(),
      ])
      await act(async () => {
        jest.advanceTimersByTime(1000)
        await Promise.resolve()
      })
      snapshots.push(normalize(tree.toJSON()))
    }
    if (scenario.context !== 'Standalone')
      fireEvent.press(tree.getAllByRole('button')[0])
    const events = mockEvents.slice()
    const data = query
      .getMutationCache()
      .getAll()
      .map(mutation => mutation.state.data)
    tree.unmount()
    return {
      snapshots,
      events,
      data,
      intervalCleared: clearSpy.mock.calls.length > 0,
    }
  } finally {
    query.clear()
    clearSpy.mockRestore()
    jest.useRealTimers()
  }
}
function timestamp(value: unknown) {
  if (!Array.isArray(value) || typeof value.at(-1) !== 'number')
    throw new Error('Expected timestamped synthetic event')
  return value.at(-1) as number
}
test('verification success metric precedes dispatch by exactly one second and cleans up timer', async () => {
  for (const locale of locales) {
    const result = await exercise({action: 'verify', pending: true}, locale)
    const metric = result.events[3]
    const dispatch = result.events[4]
    expect(metric).toEqual([
      'metric',
      'contacts:phone:phoneVerified',
      {entryPoint: 'Onboarding'},
      expect.any(Number),
    ])
    expect(dispatch).toEqual([
      'dispatch',
      {
        type: 'VERIFY_PHONE_NUMBER_SUCCESS',
        payload: {token: 'synthetic-verification-token'},
      },
      expect.any(Number),
    ])
    expect(timestamp(dispatch) - timestamp(metric)).toBe(1000)
    expect(result.data).toEqual(['synthetic-verification-token'])
    expect(result.intervalCleared).toBe(true)
  }
})
test('real cooldown rounds display, blocks an early press, and clears interval', async () => {
  const result = await exercise(
    {action: 'countdown', lastSentAt: 0},
    locales[0],
  )
  expect(JSON.stringify(result.snapshots[0])).toContain('00:30')
  expect(JSON.stringify(result.snapshots[1])).toContain('00:29')
  expect(JSON.stringify(result.snapshots[2])).not.toContain('00:00')
  expect(result.events).toContainEqual([
    'dispatch',
    {type: 'RESEND_VERIFICATION_CODE'},
    expect.any(Number),
  ])
  expect(result.events).toContainEqual(['toast', 'A new code has been sent'])
  expect(result.data).toEqual([undefined])
  expect(result.intervalCleared).toBe(true)
  const fractional = await exercise(
    {action: 'countdown', lastSentAt: 29500},
    locales[0],
  )
  expect(JSON.stringify(fractional.snapshots[0])).toContain('00:01')
})
test('verification and resend errors preserve correct action and raw failure identity', async () => {
  for (const [failure, expected] of [
    ['network', 'button-Retry'],
    ['InvalidCode', 'This code is invalid. Resend to get a new code.'],
    ['InvalidPhone', 'The verification provider was unable'],
    ['RateLimitExceeded', 'Too many attempts.'],
    [
      new Error('synthetic verify failure'),
      'An error occurred. Error: synthetic verify failure',
    ],
  ] as const) {
    const result = await exercise(
      {action: 'verify', failure, directComplete: true},
      locales[0],
    )
    expect(JSON.stringify(result.snapshots.at(-1))).toContain(expected)
    expect(result.events).not.toContainEqual([
      'metric',
      expect.anything(),
      expect.anything(),
      expect.anything(),
    ])
    if (failure instanceof Error)
      expect(result.events).toContainEqual([
        'log',
        'Verify phone number failed',
        {safeMessage: failure},
      ])
  }
  for (const [failure, expected] of [
    ['network', 'A network error occurred'],
    ['InvalidPhone', 'The verification provider was unable'],
    ['RateLimitExceeded', 'Too many codes sent.'],
    [
      new Error('synthetic resend failure'),
      'An error occurred. Error: synthetic resend failure',
    ],
  ] as const) {
    const result = await exercise({action: 'resend', failure}, locales[0])
    expect(JSON.stringify(result.snapshots.at(-1))).toContain(expected)
    expect(result.events).not.toContainEqual([
      'dispatch',
      expect.anything(),
      expect.anything(),
    ])
    if (failure instanceof Error)
      expect(result.events).toContainEqual([
        'log',
        'Resend failed',
        {safeMessage: failure},
      ])
  }
})
test('invalid code can resend and retry keeps the original cleared-input behavior', async () => {
  const resend = await exercise(
    {action: 'verify', failure: 'InvalidCode', afterError: true},
    locales[0],
  )
  expect(resend.events).toContainEqual([
    'call',
    'startPhoneVerification',
    {phone: '+12025550123'},
    expect.any(Number),
  ])
  const retry = await exercise(
    {
      action: 'verify',
      failure: 'network',
      afterError: true,
      directComplete: true,
    },
    locales[0],
  )
  expect(retry.events).toContainEqual([
    'call',
    'verifyPhone',
    {code: '', phone: '+12025550123'},
    expect.any(Number),
  ])
})
test('normal OTP change and completion batches retain the original error-reset behavior', async () => {
  const result = await exercise(
    {action: 'verify', failure: 'network', afterError: true},
    locales[0],
  )
  expect(JSON.stringify(result.snapshots[1])).not.toContain(
    'A network error occurred',
  )
  expect(JSON.stringify(result.snapshots[1])).not.toContain('button-Retry')
  expect(result.events).toContainEqual([
    'call',
    'startPhoneVerification',
    {phone: '+12025550123'},
    expect.any(Number),
  ])
})
test('standalone success omits skip and uses corresponding metric entry point', async () => {
  const result = await exercise(
    {action: 'verify', context: 'Standalone'},
    locales[1],
  )
  expect(result.events).not.toContain('skip')
  expect(result.events).toContainEqual([
    'metric',
    'contacts:phone:phoneVerified',
    {entryPoint: 'Standalone'},
    expect.any(Number),
  ])
})
