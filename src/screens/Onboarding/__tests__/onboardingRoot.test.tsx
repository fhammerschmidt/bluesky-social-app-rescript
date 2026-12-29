import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {fireEventAsync, renderAsync} from '@testing-library/react-native'

import {Onboarding} from '../../Onboarding'
import {
  type OnboardingState,
  useOnboardingInternalState as mockUseOnboardingInternalState,
} from '../state'

let mockLanguages: string[] = []
let mockEnv = 'production'
let mockNative = true
let mockGeo = true
let mockDisabled = false
const mockEnabled = jest.fn((_flag: string) => mockDisabled)
const mockAnalytics = {
  features: {
    enabled: mockEnabled,
    ImportContactsOnboardingDisable: 'contact-disable',
  },
}
const mockAtoms = new Proxy({}, {get: (_t, key) => ({atom: String(key)})})
const mockTransition = jest.fn((_props: {direction: string}) => {})
const mockFlowState = {step: '1: phone input'}
const mockFlowDispatch = jest.fn()
const mockRendered = jest.fn((_step: string, _state: OnboardingState) => {})
function mockScreen(name: string) {
  return function MockStep() {
    'use no memo'
    const {state, dispatch} = mockUseOnboardingInternalState()
    mockRendered(name, state)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={name}
        accessibilityHint=""
        onPress={() => dispatch({type: 'next'})}>
        <MockText>{name}</MockText>
      </MockPressable>
    )
  }
}
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => ({atoms: {bg: {backgroundColor: 'white'}}}),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useLanguagePrefs: () => ({contentLanguages: mockLanguages}),
}))
jest.mock('#/env', () => ({
  get ENV() {
    return mockEnv
  },
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/components/contacts/countryAllowlist', () => ({
  useIsFindContactsFeatureEnabledBasedOnGeolocation: () => mockGeo,
}))
jest.mock('#/components/contacts/contactsFlowState', () => ({
  useFindContactsFlowState: () => [mockFlowState, mockFlowDispatch],
}))
jest.mock('#/components/Portal', () => {
  const Component = ({children}: PropsWithChildren) => {
    'use no memo'
    return <>{children}</>
  }
  return {Portal: Component, make: Component}
})
jest.mock('#/components/ScreenTransition', () => ({
  ScreenTransition: (props: PropsWithChildren<{direction: string}>) => {
    mockTransition(props)
    return <>{props.children}</>
  },
}))
jest.mock('#/screens/Onboarding/OnboardingLayout', () => ({
  Layout: ({children}: PropsWithChildren) => (
    <MockView testID="layout">{children}</MockView>
  ),
  OnboardingControls: {
    Provider: ({children}: PropsWithChildren) => <>{children}</>,
  },
  OnboardingHeaderSlot: {
    Provider: ({children}: PropsWithChildren) => <>{children}</>,
  },
}))
jest.mock('#/screens/Onboarding/StepProfile', () => {
  const make = mockScreen('profile')
  return {StepProfile: make, make}
})
jest.mock('#/screens/Onboarding/StepInterests', () => ({
  StepInterests: mockScreen('interests'),
}))
jest.mock('#/screens/Onboarding/StepSuggestedAccounts', () => ({
  StepSuggestedAccounts: mockScreen('suggested-accounts'),
}))
jest.mock('#/screens/Onboarding/StepSuggestedStarterpacks', () => {
  const make = mockScreen('suggested-starterpacks')
  return {make, StepSuggestedStarterpacks: make}
})
jest.mock('#/screens/Onboarding/StepFindContactsIntro', () => {
  const make = mockScreen('find-contacts-intro')
  return {StepFindContactsIntro: make, make}
})
jest.mock('#/screens/Onboarding/StepFinished', () => {
  const make = mockScreen('finished')
  return {StepFinished: make, make}
})
const mockForwardedFlow = jest.fn(
  (_props: {
    flowState: typeof mockFlowState
    flowDispatch: typeof mockFlowDispatch
  }) => {},
)
jest.mock('#/screens/Onboarding/StepFindContacts', () => {
  const Step = mockScreen('find-contacts')
  const make = (props: {
    flowState: typeof mockFlowState
    flowDispatch: typeof mockFlowDispatch
  }) => {
    mockForwardedFlow(props)
    return <Step />
  }
  return {StepFindContacts: make, make}
})
jest.mock('#/logger', () => ({logger: {debug: () => {}}}))
beforeEach(() => {
  jest.clearAllMocks()
  mockLanguages = []
  mockEnv = 'production'
  mockNative = true
  mockGeo = true
  mockDisabled = false
})

test.each([
  {
    languages: [],
    native: true,
    geo: true,
    disabled: false,
    env: 'production',
    packs: true,
    contacts: true,
  },
  {
    languages: ['en-US'],
    native: false,
    geo: true,
    disabled: false,
    env: 'production',
    packs: false,
    contacts: false,
  },
  {
    languages: ['fr', 'EN'],
    native: false,
    geo: true,
    disabled: false,
    env: 'production',
    packs: true,
    contacts: false,
  },
  {
    languages: ['fr'],
    native: true,
    geo: false,
    disabled: false,
    env: 'production',
    packs: false,
    contacts: false,
  },
  {
    languages: ['fr', 'EN-gb'],
    native: true,
    geo: true,
    disabled: true,
    env: 'production',
    packs: false,
    contacts: false,
  },
  {
    languages: ['eng'],
    native: true,
    geo: true,
    disabled: false,
    env: 'production',
    packs: false,
    contacts: true,
  },
  {
    languages: ['en'],
    native: true,
    geo: true,
    disabled: false,
    env: 'e2e',
    packs: false,
    contacts: false,
  },
])(
  'actual route initialization uses BCP-47 and feature gates: %j',
  async config => {
    mockLanguages = config.languages
    mockNative = config.native
    mockGeo = config.geo
    mockDisabled = config.disabled
    mockEnv = config.env
    const screen = await renderAsync(<Onboarding />)
    const expected = [
      'profile',
      'interests',
      'suggested-accounts',
      ...(config.packs ? ['suggested-starterpacks'] : []),
      ...(config.contacts ? ['find-contacts-intro', 'find-contacts'] : []),
      'finished',
    ]
    const initial = mockRendered.mock.calls.at(-1)?.[1]
    expect(initial?.screens['suggested-starterpacks']).toBe(config.packs)
    expect(initial?.screens['find-contacts']).toBe(config.contacts)
    for (const [index, step] of expected.entries()) {
      expect(screen.getByText(step)).toBeTruthy()
      expect(screen.queryByTestId('layout') !== null).toBe(
        step !== 'find-contacts',
      )
      if (step === 'find-contacts') {
        expect(mockForwardedFlow.mock.calls.at(-1)?.[0].flowState).toBe(
          mockFlowState,
        )
        expect(mockForwardedFlow.mock.calls.at(-1)?.[0].flowDispatch).toBe(
          mockFlowDispatch,
        )
      }
      if (index !== expected.length - 1)
        await fireEventAsync.press(screen.getByLabelText(step))
    }
    expect(
      mockTransition.mock.calls.every(([p]) => p.direction === 'Forward'),
    ).toBe(true)
    if (config.env === 'e2e' || !config.native || !config.geo)
      expect(mockEnabled).not.toHaveBeenCalled()
    else expect(mockEnabled).toHaveBeenCalledWith('contact-disable')
  },
)

test('changing language preferences after mounting does not reset existing reducer step availability', async () => {
  mockLanguages = ['en']
  const screen = await renderAsync(<Onboarding />)
  await fireEventAsync.press(screen.getByLabelText('profile'))
  mockLanguages = ['fr']
  await screen.rerenderAsync(<Onboarding />)
  expect(screen.getByText('interests')).toBeTruthy()
  expect(
    mockRendered.mock.calls.at(-1)?.[1].screens['suggested-starterpacks'],
  ).toBe(true)
})
