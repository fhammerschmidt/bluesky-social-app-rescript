import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {
  act,
  fireEventAsync,
  renderAsync,
  waitFor,
} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {
  type Action,
  type State as ContactState,
} from '#/components/contacts/contactsFlowState'
import * as State from '../state'
import {StepFindContacts} from '../StepFindContacts'
import {StepFindContactsIntro} from '../StepFindContactsIntro'

const mockMetric = jest.fn(
  (_name: string, _props: Record<string, unknown>) => {},
)
const mockAnalytics = {metric: mockMetric}
const mockAvailable = jest.fn<Promise<boolean>, []>()
const mockLink = jest.fn((_props: Record<string, unknown>) => {})
const mockImage = jest.fn((_props: Record<string, unknown>) => {})
const mockButton = jest.fn((_props: Record<string, unknown>) => {})
const mockTransition = jest.fn((_props: {direction: string}) => {})
const mockSafe = jest.fn((_props: Record<string, unknown>) => {})
const mockAnimation = jest.fn((_props: Record<string, unknown>) => {})
type FlowProps = {
  state: ContactState
  dispatch: (action: Action) => void
  onCancel: () => void
  onBack: () => void
  context: string
}
const mockFlow = jest.fn((_props: FlowProps) => {})
const mockAtoms = new Proxy({}, {get: (_t, key) => ({atom: String(key)})})
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => ({palette: {primary_50: '#eef'}}),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('expo-contacts/legacy', () => ({
  isAvailableAsync: () => mockAvailable(),
}))
jest.mock('#/lib/constants', () => ({
  urls: {
    website: {
      blog: {
        findFriendsAnnouncement:
          'https://bsky.social/about/blog/12-16-2025-find-friends',
      },
    },
  },
}))
jest.mock('#/screens/Onboarding/OnboardingLayout', () => ({
  OnboardingPosition: () => null,
  OnboardingTitleText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  OnboardingDescriptionText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  OnboardingControls: {
    Portal: ({children}: PropsWithChildren) => <>{children}</>,
  },
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Link', () => ({
  InlineLinkText: (props: PropsWithChildren<Record<string, unknown>>) => {
    mockLink(props)
    return <MockText>{props.children}</MockText>
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (
    props: PropsWithChildren<{
      label: string
      disabled?: boolean
      onPress: () => void
    }>,
  ) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={props.label}
        accessibilityHint=""
        disabled={props.disabled}
        onPress={props.onPress}>
        {props.children}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('expo-image', () => ({
  Image: (props: Record<string, unknown>) => {
    mockImage(props)
    return <MockView testID="hero-image" />
  },
}))
jest.mock('react-native-safe-area-context', () => ({
  SafeAreaView: (props: PropsWithChildren<Record<string, unknown>>) => {
    mockSafe(props)
    return <>{props.children}</>
  },
}))
jest.mock('react-native-reanimated', () => ({
  LayoutAnimationConfig: (
    props: PropsWithChildren<Record<string, unknown>>,
  ) => {
    mockAnimation(props)
    return <>{props.children}</>
  },
}))
jest.mock('#/components/ScreenTransition', () => ({
  ScreenTransition: (props: PropsWithChildren<{direction: string}>) => {
    mockTransition(props)
    return <>{props.children}</>
  },
}))
jest.mock('#/components/contacts/FindContactsFlow', () => {
  const Flow = (props: FlowProps) => {
    'use no memo'
    mockFlow(props)
    return (
      <>
        <MockPressable
          accessibilityRole="button"
          accessibilityLabel="back"
          accessibilityHint=""
          onPress={props.onBack}
        />
        <MockPressable
          accessibilityRole="button"
          accessibilityLabel="cancel"
          accessibilityHint=""
          onPress={props.onCancel}
        />
      </>
    )
  }
  return {FindContactsFlow: Flow, make: Flow}
})
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const dispatch = jest.fn()
const state = State.createInitialOnboardingState()
const Wrapper = ({children}: PropsWithChildren) => (
  <I18nProvider i18n={i18n}>
    <State.Context.Provider value={{state, dispatch}}>
      {children}
    </State.Context.Provider>
  </I18nProvider>
)
beforeEach(() => {
  jest.clearAllMocks()
  i18n.activate('en')
})
afterEach(() => jest.useRealTimers())

test('contact intro real query loading/unavailable/available, asset options, locale and navigation', async () => {
  const client = new QueryClient({defaultOptions: {queries: {retry: false}}})
  let resolve = (_value: boolean) => {}
  mockAvailable.mockReturnValueOnce(
    new Promise(r => {
      resolve = r
    }),
  )
  const Providers = ({children}: PropsWithChildren) => (
    <Wrapper>
      <QueryClientProvider client={client}>{children}</QueryClientProvider>
    </Wrapper>
  )
  const screen = await renderAsync(<StepFindContactsIntro />, {
    wrapper: Providers,
  })
  expect(screen.getByText('Bluesky is more fun with friends')).toBeTruthy()
  expect(screen.getByText('Learn more')).toBeTruthy()
  expect(screen.getByLabelText('Import contacts')).toBeDisabled()
  expect(screen.queryByText(/Contact sync is not available/)).toBeNull()
  expect(mockMetric).toHaveBeenCalledWith('onboarding:contacts:presented', {})
  expect(mockImage.mock.calls.at(-1)?.[0]).toMatchObject({
    accessibilityIgnoresInvertColors: true,
    useAppleWebpCodec: true,
    alt: 'An illustration depicting user avatars flowing from a contact book into the Bluesky app',
    style: expect.arrayContaining([{aspectRatio: 1278 / 661}]),
  })
  expect(mockImage.mock.calls.at(-1)?.[0].source).toBeDefined()
  expect(mockLink.mock.calls.at(-1)?.[0]).toMatchObject({
    to: 'https://bsky.social/about/blog/12-16-2025-find-friends',
    label: 'Learn more about importing contacts',
  })
  await act(async () => {
    resolve(false)
    await Promise.resolve()
  })
  await waitFor(() =>
    expect(screen.getByText(/Contact sync is not available/)).toBeTruthy(),
  )
  await fireEventAsync.press(screen.getByLabelText('Skip'))
  expect(dispatch).toHaveBeenLastCalledWith({type: 'skip-contacts'})
  act(() => {
    client.setQueryData(['contacts-available'], true)
  })
  await waitFor(() =>
    expect(screen.getByLabelText('Import contacts')).toBeEnabled(),
  )
  await fireEventAsync.press(screen.getByLabelText('Import contacts'))
  expect(dispatch).toHaveBeenLastCalledWith({type: 'next'})
  expect(mockMetric).toHaveBeenCalledTimes(1)
  act(() => {
    i18n.activate('de')
  })
  expect(screen.queryByText('Bluesky is more fun with friends')).toBeNull()
  expect(mockLink.mock.calls.at(-1)?.[0].label).not.toBe(
    'Learn more about importing contacts',
  )
  client.clear()
})

test('contact flow wrapper forwards original raw state and dispatch, metrics and exact backward reset', async () => {
  jest.useFakeTimers()
  const flowDispatch = jest.fn()
  const initial: ContactState = {
    step: '2: verify number',
    phoneCountryCode: 'US',
    phoneNumber: '5550000',
    lastSentAt: null,
  }
  const screen = await renderAsync(
    <StepFindContacts flowState={initial} flowDispatch={flowDispatch} />,
    {wrapper: Wrapper},
  )
  expect(mockFlow.mock.calls.at(-1)?.[0].state).toBe(initial)
  expect(mockFlow.mock.calls.at(-1)?.[0].dispatch).toBe(flowDispatch)
  expect(mockFlow.mock.calls.at(-1)?.[0].context).toBe('Onboarding')
  expect(mockSafe.mock.calls.at(-1)?.[0].edges).toEqual([
    'left',
    'top',
    'right',
  ])
  expect(mockAnimation.mock.calls.at(-1)?.[0]).toMatchObject({
    skipEntering: true,
    skipExiting: true,
  })
  expect(mockTransition.mock.calls.at(-1)?.[0].direction).toBe('Forward')
  expect(mockMetric).toHaveBeenCalledWith('onboarding:contacts:begin', {})
  await fireEventAsync.press(screen.getByLabelText('back'))
  expect(flowDispatch).toHaveBeenLastCalledWith({type: 'BACK'})
  expect(mockTransition.mock.calls.at(-1)?.[0].direction).toBe('Backward')
  act(() => {
    jest.runOnlyPendingTimers()
  })
  expect(mockTransition.mock.calls.at(-1)?.[0].direction).toBe('Forward')
  await fireEventAsync.press(screen.getByLabelText('cancel'))
  expect(mockMetric).toHaveBeenLastCalledWith(
    'onboarding:contacts:skipPressed',
    {},
  )
  expect(dispatch).toHaveBeenLastCalledWith({type: 'next'})
  const final: ContactState = {
    step: '4: view matches',
    contacts: [],
    matches: [],
    dismissedMatches: [],
  }
  await screen.rerenderAsync(
    <StepFindContacts flowState={final} flowDispatch={flowDispatch} />,
  )
  await fireEventAsync.press(screen.getByLabelText('cancel'))
  expect(mockMetric).toHaveBeenCalledTimes(2)
  expect(dispatch).toHaveBeenLastCalledWith({type: 'next'})
  await fireEventAsync.press(screen.getByLabelText('back'))
  expect(dispatch).toHaveBeenLastCalledWith({type: 'prev'})
})
