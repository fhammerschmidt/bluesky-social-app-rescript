import {createElement, type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {capitalize} from '#/lib/strings/capitalize'
import {messages as de} from '#/locale/locales/de/messages'
import {StepInterests} from '../StepInterests'
import {InterestButton} from './InterestButton'

const mockEvents: unknown[] = []
let mockRequired = false
let mockSelected: string[] = []
let mockError: unknown
let mockThemeName = 'light'
let mockItemContext = {
  hovered: false,
  focused: false,
  pressed: false,
  selected: false,
}
let mockChange: (selected: string[]) => void
const mockPalette = {
  contrast_50: '#50',
  contrast_100: '#100',
  contrast_200: '#200',
  contrast_800: '#800',
  contrast_900: '#900',
}
const mockAnalytics = {
  features: {
    OnboardingInterestsRequiredEnable: 'flag',
    enabled(key: string) {
      mockEvents.push(['flag', key, this === mockAnalytics.features])
      return mockRequired
    },
  },
  metric(name: string, payload: unknown) {
    mockEvents.push(['metric', name, payload])
  },
}
function mockThrow(reason: unknown): never {
  // oxlint-disable-next-line typescript/only-throw-error -- verify raw failure
  throw reason
}
const mockDispatch = (action: unknown) => {
  mockEvents.push(['dispatch', action])
  if (mockError) mockThrow(mockError)
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => ({name: mockThemeName, palette: mockPalette}),
  native: (style: unknown) => style,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/logger', () => ({
  logger: {
    info: (...args: unknown[]) => mockEvents.push(['info', ...args]),
    error: (...args: unknown[]) => mockEvents.push(['error', ...args]),
  },
}))
jest.mock('#/screens/Onboarding/state', () => ({
  useOnboardingInternalState: () => ({
    state: {interestsStepResults: {selectedInterests: mockSelected}},
    dispatch: mockDispatch,
  }),
}))
jest.mock('#/screens/Onboarding/OnboardingLayout', () => {
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    OnboardingPosition: View,
    OnboardingTitleText: Text,
    OnboardingDescriptionText: Text,
    OnboardingControls: {Portal: View},
  }
})
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {Text, Pressable, View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ButtonText: Text,
    ButtonIcon: View,
    Button: ({
      label,
      children,
      onPress,
      disabled,
      ...props
    }: {
      label: string
      children: ReactNode
      onPress: () => void
      disabled: boolean
    }) =>
      R.createElement(
        Pressable,
        {...props, accessibilityLabel: label, disabled, onPress},
        children,
      ),
  }
})
jest.mock('#/components/forms/Toggle', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    useItemContext: () => mockItemContext,
    Group: ({
      values,
      onChange,
      children,
      label,
    }: {
      values: string[]
      onChange: (selected: string[]) => void
      children: ReactNode
      label: string
    }) => {
      mockChange = onChange
      return R.createElement(
        View,
        {testID: 'toggle', ...{values, label}},
        children,
      )
    },
    Item: ({
      name,
      label,
      children,
    }: {
      name: string
      label: string
      children: ReactNode
    }) => R.createElement(View, {testID: 'item-' + name, ...{label}}, children),
  }
})
jest.mock('#/components/Tooltip', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const mock = {
    Outer: ({
      children,
      visible,
      position,
      onVisibleChange,
    }: {
      children: ReactNode
      visible: boolean
      position: string
      onVisibleChange: (visible: boolean) => void
    }) =>
      R.createElement(
        View,
        {testID: 'tooltip', ...{visible, position, onVisibleChange}},
        children,
      ),
    Target: View,
    BubbleText: Text,
  }
  return {
    ...mock,
    OuterView$make: mock.Outer,
    TargetView$make: mock.Target,
    BubbleTextView$make: mock.BubbleText,
  }
})
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
function normalize(value: unknown): unknown {
  if (typeof value === 'function') return 'function'
  if (Array.isArray(value)) return value.map(normalize)
  if (value !== null && typeof value === 'object')
    return Object.fromEntries(
      Object.entries(value).map(([k, v]) => [k, normalize(v)]),
    )
  return value
}
function capture(locale: (typeof locales)[number], scenario: string) {
  mockRequired = scenario !== 'optional'
  mockSelected = scenario === 'previous' ? ['art'] : []
  mockError = scenario === 'error' ? Symbol.for('save failure') : undefined
  mockEvents.length = 0
  const r = render(
    createElement(I18nProvider, {i18n: locale}, createElement(StepInterests)),
  )
  const snapshots: unknown[] = [normalize(r.toJSON())]
  if (mockRequired && mockSelected.length === 0) {
    const target = r.root.findAll(
      node =>
        node.props.accessibilityRole === 'button' &&
        typeof node.props.onPress === 'function',
    )
    expect(target.length).toBeGreaterThan(0)
    fireEvent.press(target[0])
    snapshots.push(normalize(r.toJSON()))
    act(() => mockChange(['animals', 'tech']))
    snapshots.push(normalize(r.toJSON()))
  }
  fireEvent.press(r.getByTestId('onboardingContinue'))
  r.unmount()
  return {snapshots, events: normalize(mockEvents)}
}

test.each(['optional', 'required', 'previous', 'error'])(
  'onboarding interests preserves tooltip gating, dispatch and native failure: %s',
  scenario => {
    const {snapshots, events} = capture(locales[0], scenario)
    expect(events).toEqual([
      ['flag', 'flag', true],
      ...(scenario === 'required' || scenario === 'error'
        ? [['metric', 'onboarding:interests:disabledNextPressed', {}]]
        : []),
      [
        'dispatch',
        {
          type: 'setInterestsStepResults',
          selectedInterests:
            scenario === 'optional'
              ? []
              : scenario === 'previous'
                ? ['art']
                : ['animals', 'tech'],
        },
      ],
      ...(scenario === 'error'
        ? [
            ['info', 'onboarding: error saving interests'],
            ['error', Symbol.for('save failure')],
          ]
        : [
            ['dispatch', {type: 'next'}],
            [
              'metric',
              'onboarding:interests:nextPressed',
              {
                selectedInterests:
                  scenario === 'optional'
                    ? []
                    : scenario === 'previous'
                      ? ['art']
                      : ['animals', 'tech'],
                selectedInterestsLength:
                  scenario === 'optional' ? 0 : scenario === 'previous' ? 1 : 2,
              },
            ],
          ]),
    ])
    expect(JSON.stringify(snapshots[0])).toContain('onboardingInterests')
    if (scenario === 'required' || scenario === 'error') {
      expect(JSON.stringify(snapshots[0])).toContain('"visible":false')
      expect(JSON.stringify(snapshots[1])).toContain('"visible":true')
      expect(JSON.stringify(snapshots[2])).not.toContain('"testID":"tooltip"')
    }
  },
)
test.each(['light', 'dark'])(
  'interest button preserves selected hover and text style in %s theme',
  theme => {
    mockThemeName = theme
    mockItemContext = {
      hovered: true,
      focused: false,
      pressed: false,
      selected: true,
    }
    const r = render(
      createElement(
        I18nProvider,
        {i18n: locales[1]},
        createElement(InterestButton, {interest: 'art'}),
      ),
    )
    const out = JSON.stringify(normalize(r.toJSON()))
    expect(out).toContain(theme === 'light' ? '#200' : '#50')
    expect(out).toContain('#900')
    expect(out).toContain('#800')
    expect(out).toContain('#100')
    r.unmount()
  },
)
test('capitalize preserves JS Unicode code-unit behavior', () => {
  for (const str of [
    '',
    'a',
    'abc',
    'école',
    'ßa',
    '𐐷x',
    '\ud800a',
    '\u0301a',
    '😀a',
    'ıstanbul',
    'ﬃsh',
    'ABC',
  ]) {
    expect(capitalize(str)).toBe(str.charAt(0).toUpperCase() + str.slice(1))
  }
})
