import {createElement, type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {createInitialOnboardingState} from '../state'
import {ValueProposition} from './ValueProposition'

let mockWide = false
let mockWeb = false
let mockEvents: unknown[] = []
let mockSetStep: (step: number) => void
let mockSkipHandler: () => unknown
const mockPromise = Promise.resolve()
const mockFinish = () => {
  mockEvents.push(['finish'])
  return mockPromise
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useBreakpoints: () => ({gtMobile: mockWide}),
}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (...args: unknown[]) => mockEvents.push(['metric', ...args]),
  }),
}))
jest.mock('#/screens/Onboarding/OnboardingLayout', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    OnboardingHeaderSlot: {Portal: View},
    OnboardingControls: {Portal: View},
  }
})
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/icons/SvgIconArrow', () => ({
  ArrowRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {Text, Pressable, View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ButtonText: Text,
    ButtonIcon: (props: object) =>
      R.createElement(View, {...props, testID: 'icon'}),
    Button: ({
      label,
      children,
      onPress,
      testID,
      disabled,
      ...props
    }: {
      label: string
      children: ReactNode
      onPress: () => unknown
      testID?: string
      disabled: boolean
    }) => {
      if (!testID) mockSkipHandler = onPress
      return R.createElement(
        Pressable,
        {
          ...props,
          accessibilityLabel: label,
          disabled,
          onPress,
          testID: testID ?? 'skip',
        },
        children,
      )
    },
  }
})
jest.mock('./ValuePropositionPager', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const ValuePropositionPager = ({
    step,
    setStep,
    avatarUri,
  }: {
    step: number
    setStep: (step: number) => void
    avatarUri?: string
  }) => {
    mockSetStep = setStep
    return R.createElement(View, {testID: 'pager', ...{step, avatarUri}})
  }
  return {ValuePropositionPager, make: ValuePropositionPager}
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
function capture(
  locale: (typeof locales)[number],
  wide: boolean,
  web: boolean,
  scenario: string,
) {
  mockWide = wide
  mockWeb = web
  mockEvents = []
  const state = createInitialOnboardingState({
    starterPacksStepEnabled: false,
    findContactsStepEnabled: false,
  })
  state.profileStepResults.imageUri = 'synthetic://avatar'
  state.activeStep = 'finished'
  const wrapper = (saving: boolean) =>
    createElement(
      I18nProvider,
      {i18n: locale},
      createElement(ValueProposition, {
        finishOnboarding: mockFinish,
        saving,
        state,
      }),
    )
  const r = render(wrapper(false))
  const snapshots: unknown[] = [normalize(r.toJSON())]
  let rawReturn: unknown
  if (scenario === 'skip') {
    act(() => {
      rawReturn = mockSkipHandler()
    })
  } else if (scenario === 'pager') {
    act(() => mockSetStep(2))
    snapshots.push(normalize(r.toJSON()))
    fireEvent.press(r.getByTestId('onboardingFinish'))
  } else {
    fireEvent.press(r.getByTestId('onboardingFinish'))
    snapshots.push(normalize(r.toJSON()))
    fireEvent.press(r.getByTestId('onboardingFinish'))
    snapshots.push(normalize(r.toJSON()))
    r.rerender(wrapper(true))
    snapshots.push(normalize(r.toJSON()))
    r.rerender(wrapper(false))
    fireEvent.press(r.getByTestId('onboardingFinish'))
  }
  r.unmount()
  return {
    snapshots,
    events: normalize(mockEvents),
    returnsPromise: rawReturn === mockPromise,
  }
}

test('mobile skip reports the skip metric and does not return the async callback value', () => {
  const result = capture(locales[0], false, false, 'skip')
  expect(result.events).toEqual([
    ['metric', 'onboarding:valueProp:skipPressed', {}],
    ['finish'],
  ])
  expect(result.returnsPromise).toBe(false)
})
test('wide skip returns the actual callback promise and has no separate skip metric', () => {
  const result = capture(locales[0], true, true, 'skip')
  expect(result.events).toEqual([['finish']])
  expect(result.returnsPromise).toBe(true)
})
test('wide web next retains staged metrics, hides skip at step two and displays saving', () => {
  const result = capture(locales[0], true, true, 'next')
  expect(result.events).toEqual([
    ['metric', 'onboarding:valueProp:stepOne:nextPressed', {}],
    ['metric', 'onboarding:valueProp:stepTwo:nextPressed', {}],
    ['finish'],
  ])
  const states = result.snapshots.map(s => JSON.stringify(s))
  expect(states[0]).toContain('"avatarUri":"synthetic://avatar"')
  expect(states[0]).toContain('"step":0')
  expect(states[1]).toContain('"step":1')
  expect(states[2]).toContain('"step":2')
  expect(states[2]).not.toContain('"testID":"skip"')
  expect(states[3]).toContain('Finalizing')
  expect(states[3]).toContain('"disabled":true')
})
test('pager can navigate directly to final slide without synthesizing next metrics', () => {
  const result = capture(locales[1], true, false, 'pager')
  expect(result.events).toEqual([['finish']])
  expect(JSON.stringify(result.snapshots[1])).toContain('"testID":"skip"')
})
