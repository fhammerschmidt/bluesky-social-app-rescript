import {type PropsWithChildren} from 'react'
import {Pressable as MockPressable, Text as MockText} from 'react-native'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type AutocompleteItem} from '#/components/Autocomplete/types'
import {AutocompleteResults} from '../AutocompleteResults'
import {SearchProfileCard} from '../SearchProfileCard'

let mockNative = true
const mockOrder: string[] = []
const mockProfile = {did: 'did:plc:a', handle: 'alice.test'} as const
const mockModeration: ModerationOpts = {
  userDid: 'did:plc:owner',
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
let mockOpts: unknown = mockModeration
const mockQueryClient = {}
const mockCache = jest.fn((_qc: unknown, _profile: unknown) =>
  mockOrder.push('cache'),
)
const mockMetric = jest.fn((_event: string, _data: unknown) =>
  mockOrder.push('metric'),
)
const mockTopicsHook = jest.fn((_query: string) => {})
const mockTopic = {
  type: 'topic',
  key: 'topic',
  value: 'cats',
  postCount: 3,
  trending: false,
  startsSection: true,
  endsSection: true,
} as const
let mockTopics: AutocompleteItem[] = [mockTopic]
const mockItems: AutocompleteItem[] = [
  {type: 'tag', key: 'tag', tag: 'tag', value: 'tag'},
  {type: 'profile', key: 'alice', value: 'alice.test', profile: mockProfile},
]
type LinkProps = {
  label: string
  to?: string
  testID?: string
  onPress?: () => void
  children?:
    | React.ReactNode
    | ((state: {hovered: boolean; pressed: boolean}) => React.ReactNode)
}
const mockLink = jest.fn((_props: LinkProps) => {})
const mockAvatar = jest.fn((_p: Record<string, unknown>) => {})
const mockTopicSuggestion = jest.fn((_p: unknown) => {})

jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({mockAtom: String(key)})}),
  native: (value: unknown) => (mockNative ? value : undefined),
  useTheme: () => ({
    atoms: {
      border_contrast_low: {},
      bg_contrast_25: {},
      bg_contrast_50: {},
      text: {},
    },
  }),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('@tanstack/react-query', () => ({
  useQueryClient: () => mockQueryClient,
}))
jest.mock('#/state/queries/unstableProfileCache', () => ({
  unstableCacheProfileView: (qc: unknown, profile: unknown) =>
    mockCache(qc, profile),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockOpts,
}))
jest.mock('#/lib/routes/links', () => ({
  makeProfileLink: (p: {did: string}) => '/profile/' + p.did,
  makeTopicLink: (value: string) => '/topic/' + value,
}))
jest.mock('#/components/Autocomplete/TopicAutocomplete', () => ({
  useTopicAutocomplete: (query: string) => {
    mockTopicsHook(query)
    return mockTopics
  },
}))
jest.mock('#/components/Autocomplete/AutocompleteItemTopic', () => {
  const TopicSuggestion = ({
    topic,
    children,
  }: {
    topic: typeof mockTopic
    children: (label: string, content: React.ReactNode) => React.ReactNode
  }) => {
    'use no memo'
    mockTopicSuggestion(topic)
    return children('Topic: ' + topic.value, <MockText>{topic.value}</MockText>)
  }
  return {TopicSuggestion, Suggestion$make: TopicSuggestion}
})
jest.mock('#/components/Layout', () => ({
  Content: ({children}: PropsWithChildren) => children,
}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockText>loading</MockText>,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Outer: ({children}: PropsWithChildren) => children,
  Header: ({children}: PropsWithChildren) => children,
  Avatar: (props: Record<string, unknown>) => {
    mockAvatar(props)
    return null
  },
  NameAndHandle: ({profile}: {profile: {handle: string}}) => (
    <MockText>{profile.handle}</MockText>
  ),
}))
jest.mock('#/components/Link', () => ({
  Link: (props: LinkProps) => {
    mockLink(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}
        testID={props.testID}>
        {typeof props.children === 'function'
          ? props.children({hovered: true, pressed: false})
          : props.children}
      </MockPressable>
    )
  },
}))

function provider(locale: 'en' | 'de') {
  const i18n = setupI18n({locale, messages: {en, de}})
  return ({children}: PropsWithChildren) => (
    <I18nProvider i18n={i18n}>{children}</I18nProvider>
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockOrder.length = 0
  mockNative = true
  mockOpts = mockModeration
  mockTopics = [mockTopic]
})

describe('search autocomplete results', () => {
  it('shows loading only without topics, and preserves item index, cache and callback order', async () => {
    mockTopics = []
    const onSubmit = jest.fn()
    const onProfileClick = jest.fn((_p: unknown) => mockOrder.push('profile'))
    const onResultPress = jest.fn(() => mockOrder.push('result'))
    const screen = await renderAsync(
      <AutocompleteResults
        items={[]}
        isFetching
        searchText="cats /"
        onSubmit={onSubmit}
        onResultPress={onResultPress}
        onProfileClick={onProfileClick}
      />,
      {wrapper: provider('en')},
    )
    expect(screen.getByText('loading')).toBeTruthy()
    mockTopics = [mockTopic]
    await screen.rerenderAsync(
      <AutocompleteResults
        items={mockItems}
        isFetching={false}
        searchText="cats /"
        onSubmit={onSubmit}
        onResultPress={onResultPress}
        onProfileClick={onProfileClick}
      />,
    )
    expect(screen.queryByText('loading')).toBeNull()
    expect(mockTopicsHook).toHaveBeenLastCalledWith('cats /')
    expect(mockTopicSuggestion).toHaveBeenLastCalledWith(mockTopic)
    fireEvent.press(screen.getByLabelText('Search for “cats /”'))
    expect(onSubmit).toHaveBeenCalledTimes(1)
    fireEvent.press(screen.getByRole('button', {name: 'Topic: cats'}))
    expect(onResultPress).toHaveBeenCalledTimes(1)
    mockOrder.length = 0
    fireEvent.press(screen.getByTestId('searchAutoCompleteResult-alice.test'))
    expect(mockCache).toHaveBeenCalledWith(mockQueryClient, mockProfile)
    expect(mockMetric).toHaveBeenCalledWith('search:autocomplete:press', {
      profileDid: 'did:plc:a',
      position: 1,
    })
    expect(onProfileClick).toHaveBeenCalledWith(mockProfile)
    expect(mockOrder).toEqual(['cache', 'metric', 'profile', 'result'])
    expect(mockAvatar.mock.lastCall![0]).toMatchObject({
      profile: mockProfile,
      moderationOpts: mockModeration,
    })
    mockOpts = undefined
    await screen.rerenderAsync(
      <AutocompleteResults
        items={mockItems}
        isFetching={false}
        searchText="cats"
        onSubmit={onSubmit}
        onResultPress={onResultPress}
        onProfileClick={onProfileClick}
      />,
    )
    expect(
      screen.queryByTestId('searchAutoCompleteResult-alice.test'),
    ).toBeNull()
    expect(screen.getByRole('button', {name: 'Topic: cats'})).toBeTruthy()
  })
  it('web search uses encoded link and preserves localized profile link and cache callback', async () => {
    mockNative = false
    mockTopics = []
    const onSubmit = jest.fn()
    const screen = await renderAsync(
      <AutocompleteResults
        items={mockItems}
        isFetching={false}
        searchText="cats / ü"
        onSubmit={onSubmit}
        onResultPress={() => {}}
        onProfileClick={() => {}}
      />,
      {wrapper: provider('en')},
    )
    expect(
      mockLink.mock.calls.find(
        ([p]) => p.label === 'Search for “cats / ü”',
      )?.[0],
    ).toMatchObject({to: '/search?q=cats%20%2F%20%C3%BC'})
    expect(
      screen.getByRole('button', {name: "View alice.test's profile"}),
    ).toBeTruthy()
    const onPress = jest.fn()
    const card = await renderAsync(
      <SearchProfileCard
        profile={mockProfile}
        moderationOpts={mockModeration}
        onPress={onPress}
      />,
      {wrapper: provider('de')},
    )
    fireEvent.press(card.getByTestId('searchAutoCompleteResult-alice.test'))
    expect(mockCache).toHaveBeenLastCalledWith(mockQueryClient, mockProfile)
    expect(onPress).toHaveBeenCalledTimes(1)
    expect(mockLink.mock.lastCall![0].label).toContain('alice.test')
    expect(mockLink.mock.lastCall![0].label).not.toBe(
      "View alice.test's profile",
    )
    expect(onSubmit).not.toHaveBeenCalled()
  })
})
