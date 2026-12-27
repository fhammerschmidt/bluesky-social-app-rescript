import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  fireEventAsync,
  renderAsync,
  renderHookAsync,
} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {
  SuggestedAccountsTabBar,
  SuggestedProfileCard,
  useLoadEnoughProfiles,
} from '../modules/ExploreSuggestedAccounts'

type LoadProps = Parameters<typeof useLoadEnoughProfiles>[0]
type ProfileProps = Parameters<typeof SuggestedProfileCard>[0]
let mockWeb = true
let mockPrefs: {interests?: {tags?: string[]}} | undefined
const mockEvents: unknown[][] = []
const mockMetric = jest.fn(
  (event: string, payload: Record<string, unknown>) => {
    mockEvents.push([event, payload])
  },
)
const mockInfo = jest.fn((message: string) => {
  mockEvents.push(['log', message])
})
const mockFetch = jest.fn(() => {
  mockEvents.push(['fetch'])
  return Promise.resolve()
})
const mockTab = jest.fn((_props: Record<string, unknown>) => {})
const mockSelection = jest.fn((value: string | null) => {
  mockEvents.push(['selected', value])
})
const mockProfileLink = jest.fn((_props: Record<string, unknown>) => {})
const mockAvatar = jest.fn((_props: Record<string, unknown>) => {})
const mockName = jest.fn((_props: Record<string, unknown>) => {})
const mockFollow = jest.fn((_props: Record<string, unknown>) => {})
const mockDescription = jest.fn((_props: Record<string, unknown>) => {})
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  useTheme: () => ({atoms: {border_contrast_low: {borderColor: 'grey'}}}),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/logger', () => ({
  logger: {info: (message: string) => mockInfo(message)},
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: mockPrefs}),
}))
jest.mock('#/components/InterestTabs', () => {
  const actual = jest.requireActual<typeof import('#/components/InterestTabs')>(
    '#/components/InterestTabs',
  )
  return {
    boostInterests: actual.boostInterests,
    InterestTabs: (
      props: Record<string, unknown> & {onSelectTab: (tab: string) => void},
    ) => {
      mockTab(props)
      return (
        <>
          <MockPressable
            accessibilityRole="button"
            accessibilityLabel="select all"
            accessibilityHint=""
            onPress={() => props.onSelectTab('all')}
          />
          <MockPressable
            accessibilityRole="button"
            accessibilityLabel="select books"
            accessibilityHint=""
            onPress={() => props.onSelectTab('books')}
          />
        </>
      )
    },
  }
})
jest.mock('#/components/ProfileCardMain', () => ({
  Link: (
    props: Record<string, unknown> & {
      children: (state: {hovered: boolean; pressed: boolean}) => React.ReactNode
      onPress: () => void
    },
  ) => {
    mockProfileLink(props)
    return (
      <MockPressable
        accessibilityRole="link"
        accessibilityLabel="profile"
        accessibilityHint=""
        onPress={props.onPress}>
        {props.children({hovered: true, pressed: false})}
      </MockPressable>
    )
  },
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Header: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Avatar: (props: Record<string, unknown>) => {
    mockAvatar(props)
    return null
  },
  NameAndHandle: (props: Record<string, unknown>) => {
    mockName(props)
    return null
  },
  FollowButton: (props: Record<string, unknown> & {onFollow: () => void}) => {
    mockFollow(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel="follow"
        accessibilityHint=""
        onPress={props.onFollow}
      />
    )
  },
  Description: (props: Record<string, unknown>) => {
    mockDescription(props)
    return <MockText>description</MockText>
  },
}))
jest.mock('#/components/SubtleHover', () => ({SubtleHover: () => null}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function Wrapper({children}: PropsWithChildren) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
const actor = (did: string, following?: string) => ({
  did,
  viewer: following ? {following} : undefined,
})
const three = {
  pages: [
    {actors: [actor('a'), actor('b', 'at://follow')]},
    {actors: [actor('c'), actor('d')]},
  ],
  pageParams: [],
} as unknown as LoadProps['data']
const four = {
  pages: [{actors: [actor('a'), actor('b'), actor('c'), actor('d')]}],
  pageParams: [],
} as unknown as LoadProps['data']
const loadBase: LoadProps = {
  interest: 'books',
  data: three,
  isLoading: true,
  isFetchingNextPage: false,
  hasNextPage: true,
  fetchNextPage: mockFetch,
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockWeb = true
  mockPrefs = undefined
  i18n.activate('en')
})
test('actual un-followed threshold and no extra fetch while loading or unchanged', async () => {
  const {result, rerenderAsync} = await renderHookAsync(
    (props: LoadProps) => useLoadEnoughProfiles(props),
    {initialProps: loadBase},
  )
  expect(result.current.isReady).toBe(false)
  expect(mockFetch).not.toHaveBeenCalled()
  await rerenderAsync({...loadBase, isLoading: false, isFetchingNextPage: true})
  expect(result.current.isReady).toBe(false)
  expect(mockFetch).not.toHaveBeenCalled()
  await rerenderAsync({...loadBase, isLoading: false})
  expect(mockEvents).toEqual([
    ['log', 'Not enough suggested accounts - fetching more'],
    ['fetch'],
  ])
  await rerenderAsync({...loadBase, isLoading: false})
  expect(mockFetch).toHaveBeenCalledTimes(1)
  await rerenderAsync({...loadBase, isLoading: false, data: four})
  expect(result.current.isReady).toBe(true)
  await rerenderAsync({...loadBase, isLoading: false, interest: null})
  expect(result.current.isReady).toBe(true)
  await rerenderAsync({...loadBase, isLoading: false, interest: ''})
  expect(result.current.isReady).toBe(true)
})
test('actual InterestTabs comparator: personalized order, label fallback and metrics before selection', async () => {
  mockPrefs = {interests: {tags: ['books', 'animals']}}
  const shell = await renderAsync(
    <SuggestedAccountsTabBar
      selectedInterest={null}
      onSelectInterest={mockSelection}
    />,
    {wrapper: Wrapper},
  )
  const first = mockTab.mock.calls.at(-1)?.[0]
  expect((first?.interests as string[]).slice(0, 5)).toEqual([
    'all',
    'books',
    'animals',
    'art',
    'gaming',
  ])
  expect(first?.selectedInterest).toBe('all')
  expect(first?.interestsDisplayNames).toMatchObject({
    all: 'For You',
    books: 'Books',
  })
  await fireEventAsync.press(shell.getByRole('button', {name: 'select all'}))
  await fireEventAsync.press(shell.getByRole('button', {name: 'select books'}))
  expect(mockEvents).toEqual([
    ['explore:suggestedAccounts:tabPressed', {tab: 'all'}],
    ['selected', null],
    ['explore:suggestedAccounts:tabPressed', {tab: 'books'}],
    ['selected', 'books'],
  ])
  await shell.rerenderAsync(
    <SuggestedAccountsTabBar
      selectedInterest=""
      hideDefaultTab
      onSelectInterest={mockSelection}
    />,
  )
  const hidden = mockTab.mock.calls.at(-1)?.[0]
  expect((hidden?.interests as string[]).slice(0, 3)).toEqual([
    'books',
    'animals',
    'art',
  ])
  expect(hidden?.selectedInterest).toBe('books')
  expect(hidden?.interestsDisplayNames).not.toHaveProperty('all')
  await shell.rerenderAsync(
    <SuggestedAccountsTabBar
      selectedInterest="art"
      defaultTabLabel="Custom"
      onSelectInterest={mockSelection}
    />,
  )
  expect(mockTab.mock.calls.at(-1)?.[0]).toMatchObject({
    selectedInterest: 'art',
    interestsDisplayNames: {all: 'Custom'},
  })
})
test('profile and moderation identity, platform link flag and complete rec metrics', async () => {
  const profile = {
    did: 'did:plc:a',
    handle: 'a.test',
  } as ProfileProps['profile']
  const moderationOpts = {} as ProfileProps['moderationOpts']
  const shell = await renderAsync(
    <SuggestedProfileCard
      profile={profile}
      moderationOpts={moderationOpts}
      position={3}
      recId="rec"
    />,
  )
  expect(mockProfileLink.mock.calls.at(-1)?.[0].profile).toBe(profile)
  expect(mockAvatar.mock.calls.at(-1)?.[0]).toMatchObject({
    profile,
    moderationOpts,
    disableLink: true,
  })
  expect(mockName.mock.calls.at(-1)?.[0]).toMatchObject({
    profile,
    moderationOpts,
  })
  expect(mockFollow.mock.calls.at(-1)?.[0]).toMatchObject({
    profile,
    moderationOpts,
    withIcon: false,
    logContext: 'ExploreSuggestedAccounts',
  })
  expect(mockDescription.mock.calls.at(-1)?.[0]).toMatchObject({
    profile,
    numberOfLines: 2,
  })
  await fireEventAsync.press(shell.getByRole('link', {name: 'profile'}))
  await fireEventAsync.press(shell.getByRole('button', {name: 'follow'}))
  expect(mockEvents).toEqual([
    [
      'suggestedUser:press',
      {
        logContext: 'Explore',
        recId: 'rec',
        position: 3,
        suggestedDid: 'did:plc:a',
        category: null,
      },
    ],
    [
      'suggestedUser:follow',
      {
        logContext: 'Explore',
        location: 'Card',
        recId: 'rec',
        position: 3,
        suggestedDid: 'did:plc:a',
        category: null,
      },
    ],
  ])
  mockWeb = false
  await shell.rerenderAsync(
    <SuggestedProfileCard
      profile={profile}
      moderationOpts={moderationOpts}
      position={4}
    />,
  )
  expect(mockAvatar.mock.calls.at(-1)?.[0]).toMatchObject({disableLink: false})
})
