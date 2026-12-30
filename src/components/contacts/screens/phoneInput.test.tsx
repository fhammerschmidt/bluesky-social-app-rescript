import {createElement, type ReactNode} from 'react'
import {Keyboard} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, fireEvent, render, waitFor} from '@testing-library/react-native'
import examples from 'libphonenumber-js/examples.mobile.json'
import {getExampleNumber} from 'libphonenumber-js/max'

import {messages as de} from '#/locale/locales/de/messages'
import {app as mockApp} from '#/lexicons'
import {FindContactsGoBackContext} from '../contactsFlowState'
import {PhoneInput} from './PhoneInput'

const mockEvents: unknown[] = []
let mockFailure: unknown
let mockDeferred = false
let mockComplete: () => void = () => {}
let mockPlatform: 'ios' | 'android' = 'ios'
let mockLocation: unknown = {countryCode: 'US'}
let mockDev = false
const mockTheme = {
  atoms: {text_contrast_medium: {color: '#333'}},
  palette: {negative_500: '#b00'},
}
const mockClient = {
  call: (method: unknown, params: unknown) => {
    mockEvents.push([
      'call',
      method === mockApp.bsky.contact.startPhoneVerification
        ? 'startPhoneVerification'
        : method,
      params,
    ])
    if (mockDeferred)
      return new Promise((resolve, reject) => {
        mockComplete = () => {
          if (mockFailure) {
            // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw native rejections
            reject(mockFailure)
          } else {
            resolve({synthetic: true})
          }
        }
      })
    if (mockFailure) {
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw native rejections
      return Promise.reject(mockFailure)
    }
    return Promise.resolve({synthetic: true})
  },
}
jest.mock('#/state/session', () => ({useAppviewClient: () => mockClient}))
jest.mock('#/geolocation/geolocationProvider', () => ({
  useGeolocation: () => mockLocation,
}))
jest.mock('#/env', () => ({
  get IS_DEV() {
    return mockDev
  },
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (...args: unknown[]) => mockEvents.push(['metric', ...args]),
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
    mockEvents.push([
      'match',
      method === mockApp.bsky.contact.startPhoneVerification
        ? 'startPhoneVerification'
        : method,
    ])
    return typeof reason === 'string' ? reason : undefined
  },
}))
jest.mock('#/lib/constants', () => ({
  urls: {
    website: {
      support: {findFriendsPrivacyPolicy: 'https://example.test/privacy'},
    },
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  tokens: {space: {xl: 24}},
  useTheme: () => mockTheme,
  useGutters: (value: unknown) => ({gutters: value}),
  platform: (value: Record<string, unknown>) => value[mockPlatform],
  android: (value: unknown) => (mockPlatform === 'android' ? value : undefined),
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => ({top: 36, bottom: 32, left: 0, right: 0}),
}))
jest.mock('react-native-keyboard-controller', () => ({
  KeyboardAvoidingView:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {Text, Pressable, View} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ButtonText: Text,
    ButtonIcon: () => R.createElement(View, {testID: 'loading'}),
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
jest.mock('#/components/forms/TextField', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {Text, TextInput, View} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    LabelText: Text,
    Root: View,
    Input: (props: React.ComponentProps<typeof TextInput>) =>
      R.createElement(TextInput, {...props, testID: 'phone-input'}),
  }
})
jest.mock('#/components/InternationalPhoneCodeSelect', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {Pressable, Text} =
      jest.requireActual<typeof import('react-native')>('react-native')
  const component = ({
    value,
    onChange,
  }: {
    value: string
    onChange: (value: string) => void
  }) =>
    R.createElement(
      Pressable,
      {
        testID: 'country-picker',
        onPress: () => onChange('GB'),
        accessibilityLabel: value,
      },
      R.createElement(Text, {}, value),
    )
  return {InternationalPhoneCodeSelect: component, make: component}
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
jest.mock('#/components/Link', () => ({
  InlineLinkText:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/screens/Onboarding/OnboardingLayout', () => ({
  OnboardingPosition: () => null,
}))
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
  state?: React.ComponentProps<typeof PhoneInput>['state']
  country?: string
  text?: string
  failure?: unknown
  pending?: boolean
  picker?: boolean
  editAfter?: boolean
  context?: 'Onboarding' | 'Standalone'
  location?: unknown
  submit?: boolean
}
const britishExample = getExampleNumber('GB', examples)!
const scenarios: Scenario[] = [
  {text: '2025550123', pending: true},
  {
    state: {step: '1: phone input', phoneCountryCode: 'CN', phoneNumber: '123'},
    submit: true,
  },
  {text: britishExample.number},
  {text: '12', editAfter: true},
  {text: '2025550123', failure: 'network', editAfter: true},
  {text: '2025550123', failure: 'RateLimitExceeded'},
  {text: '2025550123', failure: 'InvalidPhone'},
  {text: '2025550123', failure: new Error('synthetic failure')},
  {picker: true, text: britishExample.nationalNumber},
  {
    state: {
      step: '1: phone input',
      phoneCountryCode: 'US',
      phoneNumber: '2025550123',
    },
    context: 'Standalone',
    location: {countryCode: 'GB'},
  },
  {location: null, submit: false},
]
async function exercise(
  scenario: Scenario,
  locale: (typeof locales)[number],
  platform: typeof mockPlatform,
) {
  mockEvents.length = 0
  mockFailure = scenario.failure
  mockDeferred = !!scenario.pending
  mockPlatform = platform
  mockLocation =
    scenario.location === undefined ? {countryCode: 'US'} : scenario.location
  const query = new QueryClient({defaultOptions: {mutations: {retry: false}}})
  const spy = jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {
    mockEvents.push('keyboard.dismiss')
  })
  const dispatch = (value: unknown) => mockEvents.push(['dispatch', value])
  const onSkip = () => mockEvents.push('skip')
  const goBack = () => mockEvents.push('back')
  const props = {
    state: scenario.state ?? {step: '1: phone input' as const},
    dispatch,
    context: scenario.context ?? ('Onboarding' as const),
    onSkip,
  }
  const tree = render(
    <QueryClientProvider client={query}>
      <I18nProvider i18n={locale}>
        <FindContactsGoBackContext.Provider value={goBack}>
          {createElement(PhoneInput, props)}
        </FindContactsGoBackContext.Provider>
      </I18nProvider>
    </QueryClientProvider>,
  )
  const snapshots: unknown[] = [normalize(tree.toJSON())]
  try {
    fireEvent.press(tree.getByTestId('back'), {
      preventDefault: () => mockEvents.push('preventDefault'),
    })
    if (scenario.picker) fireEvent.press(tree.getByTestId('country-picker'))
    if (scenario.text !== undefined)
      fireEvent.changeText(tree.getByTestId('phone-input'), scenario.text)
    snapshots.push(normalize(tree.toJSON()))
    if (scenario.submit !== false) {
      fireEvent(tree.getByTestId('phone-input'), 'submitEditing')
      if (scenario.pending) {
        await waitFor(() =>
          expect(
            mockEvents.some(x => Array.isArray(x) && x[0] === 'call'),
          ).toBe(true),
        )
        await waitFor(() =>
          expect(tree.queryByTestId('loading')).not.toBeNull(),
        )
        snapshots.push(normalize(tree.toJSON()))
        await act(async () => {
          mockComplete()
          await Promise.resolve()
        })
      }
      await waitFor(() => expect(query.isMutating()).toBe(0))
      await act(async () => {
        await new Promise(resolve => setTimeout(resolve, 10))
      })
      snapshots.push(normalize(tree.toJSON()))
    }
    if (scenario.editAfter) {
      fireEvent.changeText(tree.getByTestId('phone-input'), '1234')
      snapshots.push(normalize(tree.toJSON()))
    }
    if (props.context === 'Onboarding')
      fireEvent.press(tree.getAllByRole('button')[0])
    return {
      snapshots,
      events: mockEvents.slice(),
      data: query
        .getMutationCache()
        .getAll()
        .map(mutation => mutation.state.data),
    }
  } finally {
    tree.unmount()
    query.clear()
    spy.mockRestore()
  }
}
test('valid number submits synthetic SDK request, clears keyboard and dispatches before metric', async () => {
  const result = await exercise(scenarios[0], locales[0], 'ios')
  expect(result.events).toEqual([
    'preventDefault',
    'back',
    'keyboard.dismiss',
    ['call', 'startPhoneVerification', {phone: '+12025550123'}],
    [
      'dispatch',
      {
        type: 'SUBMIT_PHONE_NUMBER',
        payload: {phoneCountryCode: 'US', phoneNumber: '2025550123'},
      },
    ],
    ['metric', 'contacts:phone:phoneEntered', {entryPoint: 'Onboarding'}],
    'skip',
  ])
  expect(result.data).toEqual([undefined])
  expect(JSON.stringify(result.snapshots)).toContain('"testID":"loading"')
})
test('unsupported country and invalid short number never call SDK', async () => {
  for (const index of [1, 3]) {
    const result = await exercise(scenarios[index], locales[0], 'android')
    expect(result.events).toEqual(['preventDefault', 'back', 'skip'])
    expect(result.data).toEqual([])
  }
})
test('paste and country change preserve normalized phone submission and platform props', async () => {
  for (const index of [2, 8]) {
    const result = await exercise(scenarios[index], locales[0], 'android')
    expect(result.events).toContainEqual([
      'call',
      'startPhoneVerification',
      {phone: britishExample.number},
    ])
    const snapshots = JSON.stringify(result.snapshots)
    expect(snapshots).toContain('"keyboardType":"phone-pad"')
    expect(snapshots).toContain('"returnKeyType":"next"')
  }
})
test('network, rate-limit, invalid-phone and unexpected failures keep form open and raw error identity', async () => {
  const messages = [
    'A network error occurred',
    'Rate limit exceeded',
    'The verification provider was unable',
    'An error occurred. Error: synthetic failure',
  ]
  for (const [offset, message] of messages.entries()) {
    const scenario = scenarios[offset + 4]
    const result = await exercise(scenario, locales[0], 'ios')
    expect(JSON.stringify(result.snapshots)).toContain(message)
    expect(result.events).not.toContainEqual([
      'metric',
      'contacts:phone:phoneEntered',
      {entryPoint: 'Onboarding'},
    ])
    expect(result.events).not.toContainEqual(['dispatch', expect.anything()])
    if (offset === 3)
      expect(result.events).toContainEqual([
        'log',
        'Verify phone number failed',
        {safeMessage: scenario.failure},
      ])
  }
})
test('standalone and locale/provider defaults retain existing screen controls', async () => {
  const result = await exercise(scenarios[9], locales[1], 'android')
  expect(result.events).not.toContain('skip')
  expect(result.events).toContainEqual([
    'metric',
    'contacts:phone:phoneEntered',
    {entryPoint: 'Standalone'},
  ])
  const fallback = await exercise(scenarios[10], locales[1], 'ios')
  expect(fallback.events).toEqual(['preventDefault', 'back', 'skip'])
  expect(JSON.stringify(fallback.snapshots)).toContain(
    '"accessibilityLabel":"US"',
  )
})
