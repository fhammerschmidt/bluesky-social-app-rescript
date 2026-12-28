import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import * as State from '../state'
import {StepSuggestedStarterpacks} from '../StepSuggestedStarterpacks'

const packs = [
  {uri: 'at://did:plc:a/app.bsky.graph.starterpack/1'},
  {uri: 'at://did:plc:b/app.bsky.graph.starterpack/2'},
]
let mockData: {starterPacks: typeof packs; recId?: string} | null | undefined
let mockLoading = false
let mockError = false
let mockRefetching = false
let mockModeration: object | undefined
let mockMobile = false
const refetchResult = Promise.resolve({ok: true})
const mockRefetch = jest.fn(() => refetchResult)
const mockQuery = jest.fn(
  (_props: {enabled: boolean; overrideInterests: string[]}) => {},
)
const mockCard = jest.fn(
  (_props: {view: unknown; recId?: string; position: number}) => {},
)
const mockButton = jest.fn(
  (_props: {label: string; onPress: () => unknown; disabled?: boolean}) => {},
)
const mockAtoms = new Proxy({}, {get: (_t, key) => ({atom: String(key)})})
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useBreakpoints: () => ({gtMobile: mockMobile}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/state/queries/useOnboardingSuggestedStarterPacksQuery', () => ({
  useOnboardingSuggestedStarterPacksQuery: (props: {
    enabled: boolean
    overrideInterests: string[]
  }) => {
    mockQuery(props)
    return {
      data: mockData,
      isLoading: mockLoading,
      isError: mockError,
      isRefetching: mockRefetching,
      refetch: mockRefetch,
    }
  },
}))
jest.mock('#/screens/Onboarding/OnboardingLayout', () => ({
  OnboardingPosition: () => null,
  OnboardingTitleText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  OnboardingControls: {
    Portal: ({children}: PropsWithChildren) => <>{children}</>,
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (
    props: PropsWithChildren<{
      label: string
      onPress: () => unknown
      disabled?: boolean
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
  ButtonIcon: () => null,
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockView testID="loader" />,
}))
jest.mock(
  '#/screens/Onboarding/StepSuggestedStarterpacks/OnboardingStarterPackCard',
  () => {
    const make = (props: {view: unknown; recId?: string; position: number}) => {
      mockCard(props)
      return <MockView testID={`pack-${props.position}`} />
    }
    return {StarterPackCard: make, make}
  },
)
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (Icon: unknown) => Icon,
}))
jest.mock('react-native-svg', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    __esModule: true,
    default: View,
    Path: () => null,
    Circle: () => null,
    Rect: () => null,
  }
})
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const dispatch = jest.fn()
const interests = ['music', 'science']
const state = {
  ...State.createInitialOnboardingState(),
  interestsStepResults: {selectedInterests: interests},
}
const Wrapper = ({children}: PropsWithChildren) => (
  <I18nProvider i18n={i18n}>
    <State.Context.Provider value={{state, dispatch}}>
      {children}
    </State.Context.Provider>
  </I18nProvider>
)
beforeEach(() => {
  jest.clearAllMocks()
  mockData = undefined
  mockLoading = false
  mockError = false
  mockRefetching = false
  mockModeration = {}
  mockMobile = false
  i18n.activate('en')
})

test('recommendation step preserves loading/error precedence, raw card identities, recId own fields and footer actions', async () => {
  mockLoading = true
  const screen = await renderAsync(<StepSuggestedStarterpacks />, {
    wrapper: Wrapper,
  })
  expect(screen.getByText('Find people to follow')).toBeTruthy()
  expect(screen.getByTestId('loader')).toBeTruthy()
  expect(mockQuery.mock.calls.at(-1)?.[0]).toMatchObject({enabled: true})
  expect(mockQuery.mock.calls.at(-1)?.[0].overrideInterests).toBe(interests)
  expect(screen.getByLabelText('Continue to next step')).toBeEnabled()
  mockLoading = false
  mockModeration = undefined
  mockError = true
  await screen.rerenderAsync(<StepSuggestedStarterpacks />)
  expect(screen.getByTestId('loader')).toBeTruthy()
  expect(screen.getByLabelText('Retry')).toBeEnabled()
  expect(
    mockButton.mock.calls.findLast(([p]) => p.label === 'Retry')?.[0].onPress(),
  ).toBe(refetchResult)
  expect(mockRefetch).toHaveBeenCalledTimes(1)
  mockModeration = {}
  mockRefetching = true
  await screen.rerenderAsync(<StepSuggestedStarterpacks />)
  expect(
    screen.getByText('An error occurred while fetching suggested accounts.'),
  ).toBeTruthy()
  expect(screen.getByLabelText('Retry')).toBeDisabled()
  await fireEventAsync.press(screen.getByLabelText('Skip to next step'))
  expect(dispatch).toHaveBeenLastCalledWith({type: 'next'})
  mockError = false
  mockRefetching = false
  mockData = {starterPacks: packs, recId: 'rec-1'}
  mockMobile = true
  await screen.rerenderAsync(<StepSuggestedStarterpacks />)
  expect(screen.getByTestId('pack-0')).toBeTruthy()
  expect(screen.getByTestId('pack-1')).toBeTruthy()
  expect(mockCard.mock.calls.slice(-2).map(([p]) => p)).toStrictEqual([
    {view: packs[0], position: 0, recId: 'rec-1'},
    {view: packs[1], position: 1, recId: 'rec-1'},
  ])
  expect(mockCard.mock.calls.at(-2)?.[0].view).toBe(packs[0])
  mockData = {starterPacks: packs}
  await screen.rerenderAsync(<StepSuggestedStarterpacks />)
  expect(Object.hasOwn(mockCard.mock.calls.at(-1)?.[0] ?? {}, 'recId')).toBe(
    true,
  )
  expect(mockCard.mock.calls.at(-1)?.[0].recId).toBeUndefined()
  mockData = null
  await screen.rerenderAsync(<StepSuggestedStarterpacks />)
  expect(screen.queryByTestId('pack-0')).toBeNull()
  await fireEventAsync.press(screen.getByLabelText('Continue to next step'))
  expect(dispatch).toHaveBeenLastCalledWith({type: 'next'})
  act(() => {
    i18n.activate('de')
  })
  expect(screen.queryByText('Find people to follow')).toBeNull()
})
