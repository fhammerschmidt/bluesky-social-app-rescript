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
import * as State from '../state'
import {StepSuggestedAccounts} from '../StepSuggestedAccounts'

type Actor = {
  did: string
  viewer?: {following?: string; blockedBy?: boolean; muted?: boolean}
}
const actors: Actor[] = [
  {did: 'self'},
  {did: 'a'},
  {did: 'blocked', viewer: {blockedBy: true}},
  {did: 'following', viewer: {following: 'at://already'}},
  {did: 'muted', viewer: {muted: true}},
  {did: 'b'},
]
let mockData: {actors: Actor[]; recId?: string} | undefined
let mockLoading = false
let mockError: unknown = null
let mockModeration: object | undefined
let mockRefetching = false
let mockLanguages: string[] = []
let mockWeb = false
let mockMobile = false
const mockPds = {}
const mockAppview = {}
const mockAccount = {did: 'self'}
const mockQuery = jest.fn(
  (_props: {
    category?: string | null
    search: boolean
    overrideInterests: string[]
  }) => {},
)
const mockRefetch = jest.fn(() => Promise.resolve({ok: true}))
const mockMetric = jest.fn((_name: string, _data: object) => {})
const mockAnalytics = {metric: mockMetric}
const mockLog = jest.fn((_name: string, _data: object) => {})
const mockToast = jest.fn((_message: string, _options: object) => {})
const mockBulk = jest.fn((_pds: object, _appview: object, _dids: string[]) =>
  Promise.resolve(new Map([['a', 'at://a']])),
)
const mockShadow = jest.fn(
  (_client: QueryClient, _did: string, _data: object) => {},
)
const mockFollow = jest.fn(
  (_props: {profile: Actor; onFollow: () => void}) => {},
)
const mockNames = {music: 'Music', science: 'Science', art: 'Art'}
const mockAtoms = new Proxy({}, {get: (_t, key) => ({atom: String(key)})})
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  tokens: {space: {xl: 24}},
  useBreakpoints: () => ({gtMobile: mockMobile}),
  useTheme: () => ({atoms: {border_contrast_low: {borderColor: 'black'}}}),
  web: (style: object) => style,
}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/logger', () => ({
  logger: {error: (name: string, data: object) => mockLog(name, data)},
}))
jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useLanguagePrefs: () => ({contentLanguages: mockLanguages}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
  usePdsClient: () => mockPds,
  useAppviewClient: () => mockAppview,
}))
jest.mock('#/lib/interests', () => ({
  popularInterests: ['music'],
  useInterestsDisplayNames: () => mockNames,
}))
jest.mock('#/state/cache/profileShadow', () => ({
  updateProfileShadow: (client: QueryClient, did: string, data: object) =>
    mockShadow(client, did, data),
}))
jest.mock('#/screens/Onboarding/onboardingFollow', () => ({
  bulkWriteFollows: (pds: object, appview: object, dids: string[]) =>
    mockBulk(pds, appview, dids),
}))
jest.mock('#/screens/Search/util/useSuggestedOnboardingUsers', () => ({
  useSuggestedOnboardingUsers: (props: {
    category?: string | null
    search: boolean
    overrideInterests: string[]
  }) => {
    mockQuery(props)
    return {
      data: mockData,
      isLoading: mockLoading,
      error: mockError,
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
  ) => (
    <MockPressable
      accessibilityRole="button"
      accessibilityLabel={props.label}
      accessibilityHint=""
      disabled={props.disabled}
      onPress={props.onPress}>
      {props.children}
    </MockPressable>
  ),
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
jest.mock('#/components/Toast', () => ({
  show: (message: string, options: object) => mockToast(message, options),
}))
jest.mock('#/components/InterestTabs', () => ({
  boostInterests: (boosts: string[]) => (a: string, b: string) =>
    Number(boosts.includes(b)) - Number(boosts.includes(a)),
  InterestTabs: ({
    interests,
    onSelectTab,
    selectedInterest,
  }: {
    interests: string[]
    onSelectTab: (tab: string) => void
    selectedInterest: string
  }) => (
    <MockView>
      <MockText testID="selected-interest">{selectedInterest}</MockText>
      {interests.map(interest => (
        <MockPressable
          key={interest}
          accessibilityRole="button"
          accessibilityLabel={'tab-' + interest}
          accessibilityHint=""
          onPress={() => onSelectTab(interest)}
        />
      ))}
    </MockView>
  ),
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Outer: ({children}: PropsWithChildren) => <>{children}</>,
  Header: ({children}: PropsWithChildren) => <>{children}</>,
  Avatar: () => null,
  NameAndHandle: ({profile}: {profile: Actor}) => (
    <MockText>{profile.did}</MockText>
  ),
  Description: () => null,
  FollowButton: (props: {profile: Actor; onFollow: () => void}) => {
    mockFollow(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={'card-' + props.profile.did}
        accessibilityHint=""
        onPress={props.onFollow}
      />
    )
  },
}))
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
const interests = ['science']
const state = {
  ...State.createInitialOnboardingState(),
  interestsStepResults: {selectedInterests: interests},
}
let queryClient: QueryClient
const Wrapper = ({children}: PropsWithChildren) => (
  <QueryClientProvider client={queryClient}>
    <I18nProvider i18n={i18n}>
      <State.Context.Provider value={{state, dispatch}}>
        {children}
      </State.Context.Provider>
    </I18nProvider>
  </QueryClientProvider>
)

beforeEach(() => {
  jest.clearAllMocks()
  mockData = undefined
  mockLoading = false
  mockError = null
  mockModeration = {}
  mockRefetching = false
  mockLanguages = []
  mockWeb = false
  mockMobile = false
  i18n.activate('en')
  queryClient = new QueryClient({defaultOptions: {mutations: {retry: false}}})
})
afterEach(() => queryClient.clear())

test('original locale and category policy, loading/error precedence, navigation and card metric identities', async () => {
  mockLoading = true
  const screen = await renderAsync(<StepSuggestedAccounts />, {
    wrapper: Wrapper,
  })
  expect(screen.getByText('Suggested for you')).toBeTruthy()
  expect(screen.getByTestId('loader')).toBeTruthy()
  expect(mockQuery.mock.calls.at(-1)?.[0]).toStrictEqual({
    category: null,
    search: false,
    overrideInterests: interests,
  })
  expect(mockQuery.mock.calls.at(-1)?.[0].overrideInterests).toBe(interests)
  mockLanguages = ['en-US']
  await screen.rerenderAsync(<StepSuggestedAccounts />)
  // Preserve the original language filter argument order, including regional tags.
  expect(mockQuery.mock.calls.at(-1)?.[0]).toStrictEqual({
    category: 'science',
    search: true,
    overrideInterests: interests,
  })
  expect(screen.getByText('all')).toBeTruthy()
  await fireEventAsync.press(screen.getByLabelText('tab-music'))
  expect(mockQuery.mock.calls.at(-1)?.[0].category).toBe('music')
  expect(mockMetric).toHaveBeenLastCalledWith(
    'onboarding:suggestedAccounts:tabPressed',
    {tab: 'music'},
  )
  mockLoading = false
  mockModeration = undefined
  mockError = {message: 'offline'}
  await screen.rerenderAsync(<StepSuggestedAccounts />)
  expect(screen.getByTestId('loader')).toBeTruthy()
  expect(mockLog).toHaveBeenLastCalledWith(
    'Failed to fetch suggested accounts during onboarding',
    {safeMessage: mockError},
  )
  mockModeration = {}
  mockRefetching = true
  await screen.rerenderAsync(<StepSuggestedAccounts />)
  expect(
    screen.getByText('An error occurred while fetching suggested accounts.'),
  ).toBeTruthy()
  expect(screen.getByLabelText('Retry')).toBeDisabled()
  await fireEventAsync.press(screen.getByLabelText('Skip to next step'))
  expect(dispatch).toHaveBeenLastCalledWith({type: 'next'})
  mockRefetching = false
  await screen.rerenderAsync(<StepSuggestedAccounts />)
  await fireEventAsync.press(screen.getByLabelText('Retry'))
  expect(mockRefetch).toHaveBeenCalledTimes(1)
  mockError = null
  mockData = {actors: []}
  await screen.rerenderAsync(<StepSuggestedAccounts />)
  expect(
    screen.getByText(
      "Sorry, we're unable to load account suggestions at this time.",
    ),
  ).toBeTruthy()
  mockData = {actors, recId: 'rec'}
  await screen.rerenderAsync(<StepSuggestedAccounts />)
  expect(
    mockFollow.mock.calls.findLast(([p]) => p.profile.did === 'a')?.[0].profile,
  ).toBe(actors[1])
  await fireEventAsync.press(screen.getByLabelText('card-a'))
  expect(mockMetric).toHaveBeenLastCalledWith('suggestedUser:follow', {
    logContext: 'Onboarding',
    location: 'Card',
    recSource: 'Search',
    recId: 'rec',
    position: 1,
    suggestedDid: 'a',
    category: 'music',
  })
  await fireEventAsync.press(screen.getByLabelText('Continue to next step'))
  expect(dispatch).toHaveBeenLastCalledWith({type: 'next'})
  act(() => {
    i18n.activate('de')
  })
  expect(screen.queryByText('Suggested for you')).toBeNull()
})

test('real mutation preserves filtered DID order, pending and completed shadow writes, success and repeat-disable', async () => {
  mockData = {actors}
  const screen = await renderAsync(<StepSuggestedAccounts />, {
    wrapper: Wrapper,
  })
  await fireEventAsync.press(screen.getByLabelText('Follow all accounts'))
  await waitFor(() =>
    expect(mockBulk).toHaveBeenCalledWith(mockPds, mockAppview, ['a', 'b']),
  )
  expect(mockShadow.mock.calls).toEqual([
    [queryClient, 'a', {followingUri: 'pending'}],
    [queryClient, 'b', {followingUri: 'pending'}],
  ])
  await waitFor(() =>
    expect(screen.getByLabelText('Continue to next step')).toBeDisabled(),
  )
  expect(
    mockMetric.mock.calls.filter(([name]) => name.includes('follow')),
  ).toEqual([
    [
      'onboarding:suggestedAccounts:followAllPressed',
      {tab: 'all', numAccounts: 2},
    ],
    [
      'suggestedUser:follow',
      {
        logContext: 'Onboarding',
        location: 'FollowAll',
        recSource: undefined,
        recId: undefined,
        position: 0,
        suggestedDid: 'a',
        category: null,
      },
    ],
    [
      'suggestedUser:follow',
      {
        logContext: 'Onboarding',
        location: 'FollowAll',
        recSource: undefined,
        recId: undefined,
        position: 1,
        suggestedDid: 'b',
        category: null,
      },
    ],
  ])
  await waitFor(
    () =>
      expect(mockToast).toHaveBeenCalledWith('Followed all accounts!', {
        type: 'success',
      }),
    {timeout: 2000},
  )
  expect(mockShadow.mock.calls.slice(-2)).toStrictEqual([
    [queryClient, 'a', {followingUri: 'at://a'}],
    [queryClient, 'b', {followingUri: undefined}],
  ])
  await waitFor(() =>
    expect(screen.getByLabelText('Continue to next step')).toBeEnabled(),
  )
  expect(screen.getByLabelText('Follow all accounts')).toBeDisabled()
})

test('real mutation preserves raw rejection, leaves pending writes and permits retry', async () => {
  const reason = Symbol('raw failure')
  mockBulk.mockRejectedValueOnce(reason)
  mockData = {actors}
  const screen = await renderAsync(<StepSuggestedAccounts />, {
    wrapper: Wrapper,
  })
  await fireEventAsync.press(screen.getByLabelText('Follow all accounts'))
  await waitFor(() =>
    expect(mockToast).toHaveBeenCalledWith(
      'Failed to follow all suggested accounts, please try again',
      {type: 'error'},
    ),
  )
  expect(mockLog).toHaveBeenCalledWith(
    'Failed to follow all suggested accounts during onboarding',
    {safeMessage: reason},
  )
  expect(mockShadow.mock.calls).toStrictEqual([
    [queryClient, 'a', {followingUri: 'pending'}],
    [queryClient, 'b', {followingUri: 'pending'}],
  ])
  await waitFor(() =>
    expect(screen.getByLabelText('Follow all accounts')).toBeEnabled(),
  )
})

test('web observers track first entry above threshold once and disconnect on cleanup', async () => {
  mockWeb = true
  mockData = {actors: [actors[1], actors[5]], recId: 'rec'}
  const observed: Array<{
    callback: (entries: Array<{isIntersecting: boolean}>) => void
    observe: ReturnType<typeof jest.fn>
    disconnect: ReturnType<typeof jest.fn>
  }> = []
  const original = globalThis.IntersectionObserver
  class Observer {
    observe = jest.fn()
    disconnect = jest.fn()
    constructor(
      callback: (entries: Array<{isIntersecting: boolean}>) => void,
      options: {threshold: number},
    ) {
      expect(options).toEqual({threshold: 0.5})
      observed.push({
        callback,
        observe: this.observe,
        disconnect: this.disconnect,
      })
    }
  }
  Object.defineProperty(globalThis, 'IntersectionObserver', {
    configurable: true,
    writable: true,
    value: Observer,
  })
  try {
    const screen = await renderAsync(<StepSuggestedAccounts />, {
      wrapper: Wrapper,
      createNodeMock: () => ({}),
    })
    expect(observed).toHaveLength(2)
    expect(observed.every(o => o.observe.mock.calls.length === 1)).toBe(true)
    observed[0].callback([])
    observed[0].callback([{isIntersecting: false}, {isIntersecting: true}])
    expect(mockMetric).not.toHaveBeenCalled()
    observed[0].callback([{isIntersecting: true}])
    observed[0].callback([{isIntersecting: true}])
    expect(mockMetric.mock.calls).toEqual([
      [
        'suggestedUser:seen',
        {
          logContext: 'Onboarding',
          recSource: undefined,
          recId: 'rec',
          position: 0,
          suggestedDid: 'a',
          category: null,
        },
      ],
    ])
    expect(observed[0].disconnect).toHaveBeenCalledTimes(1)
    await screen.unmountAsync()
    expect(observed[0].disconnect).toHaveBeenCalledTimes(2)
    expect(observed[1].disconnect).toHaveBeenCalledTimes(1)
  } finally {
    Object.defineProperty(globalThis, 'IntersectionObserver', {
      configurable: true,
      writable: true,
      value: original,
    })
  }
})

test('native cards wait 500ms, track each DID once across tabs and cancel pending timers', async () => {
  mockData = {actors: [actors[1], actors[5]], recId: 'rec'}
  jest.useFakeTimers()
  try {
    const screen = await renderAsync(<StepSuggestedAccounts />, {
      wrapper: Wrapper,
      createNodeMock: () => ({}),
    })
    act(() => {
      jest.advanceTimersByTime(499)
    })
    expect(mockMetric).not.toHaveBeenCalled()
    act(() => {
      jest.advanceTimersByTime(1)
    })
    expect(mockMetric.mock.calls).toEqual([
      [
        'suggestedUser:seen',
        {
          logContext: 'Onboarding',
          recSource: undefined,
          recId: 'rec',
          position: 0,
          suggestedDid: 'a',
          category: null,
        },
      ],
      [
        'suggestedUser:seen',
        {
          logContext: 'Onboarding',
          recSource: undefined,
          recId: 'rec',
          position: 1,
          suggestedDid: 'b',
          category: null,
        },
      ],
    ])
    mockData = {actors: []}
    await screen.rerenderAsync(<StepSuggestedAccounts />)
    mockData = {actors: [actors[1], actors[5], actors[2]]}
    await screen.rerenderAsync(<StepSuggestedAccounts />)
    act(() => {
      jest.advanceTimersByTime(500)
    })
    expect(
      mockMetric.mock.calls.filter(([name]) => name === 'suggestedUser:seen'),
    ).toHaveLength(3)
    expect(mockMetric).toHaveBeenLastCalledWith('suggestedUser:seen', {
      logContext: 'Onboarding',
      recSource: undefined,
      recId: undefined,
      position: 2,
      suggestedDid: 'blocked',
      category: null,
    })
    mockData = {actors: [{did: 'new'}]}
    await screen.rerenderAsync(<StepSuggestedAccounts />)
    await screen.unmountAsync()
    act(() => {
      jest.advanceTimersByTime(500)
    })
    expect(
      mockMetric.mock.calls.filter(([name]) => name === 'suggestedUser:seen'),
    ).toHaveLength(3)
  } finally {
    jest.useRealTimers()
  }
})
