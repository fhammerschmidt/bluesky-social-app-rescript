import {type ComponentProps, type PropsWithChildren} from 'react'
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
import {ExternalMediaPreferencesScreen} from './ExternalMediaPreferences'
import {FollowingFeedPreferencesScreen} from './FollowingFeedPreferences'
import {ThreadPreferencesScreen} from './ThreadPreferences'

type Prefs = {
  hideReplies?: boolean | null
  hideReposts?: boolean | null
  hideQuotePosts?: boolean | null
  lab_mergeFeedEnabled?: boolean | null
}
let mockServer: {feedViewPrefs?: Prefs | null} | undefined
let mockVariables: Prefs | null | undefined
let mockSort: string | undefined
let mockView: 'linear' | 'tree'
let mockSources: Record<string, 'show' | 'hide' | undefined> | null | undefined
let mockNative = true
const mockFeedMutation = jest.fn((_value: Prefs) => {})
const mockSetSort = jest.fn((_value: string) => {})
const mockSetView = jest.fn((_value: string) => {})
const mockThreadOptions = jest.fn((_value: {save: boolean}) => {})
const mockSetExternal = jest.fn((_source: string, _value: string) => {})
const mockNativeCall = jest.fn((value: unknown) =>
  mockNative ? value : undefined,
)
const mockAtoms = new Proxy(
  {},
  {
    get: (_target, key) =>
      key === 'pl_xl'
        ? {paddingLeft: 24}
        : key === 'gap_sm'
          ? {gap: 8}
          : {atom: String(key)},
  },
)
const mockTheme = {
  palette: {contrast_500: 'gray', contrast_300: 'silver', negative_500: 'red'},
  atoms: {
    text: {color: 'black'},
    text_contrast_medium: {color: 'gray'},
    border_contrast_low: {borderColor: 'edge'},
  },
}
type ItemProps = PropsWithChildren<{
  name: string
  label: string
  type?: string
  value?: boolean
  onChange?: (value: boolean) => void
  style?: unknown
}>
type GroupProps = PropsWithChildren<{
  label: string
  type: string
  values: string[]
  onChange: (values: string[]) => void
}>
const mockItem = jest.fn((_props: ItemProps) => {})
const mockGroup = jest.fn((_props: GroupProps) => {})
const mockAdmonition = jest.fn(
  (_props: PropsWithChildren<{type: string; style: unknown}>) => {},
)
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  native: (value: unknown) => mockNativeCall(value),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({})}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: mockServer}),
  useSetFeedViewPreferencesMutation: () => ({
    mutate: mockFeedMutation,
    variables: mockVariables,
  }),
}))
jest.mock('#/state/queries/preferences/useThreadPreferences', () => ({
  ...jest.requireActual<
    typeof import('#/state/queries/preferences/useThreadPreferences')
  >('#/state/queries/preferences/useThreadPreferences'),
  useThreadPreferences: (options: {save: boolean}) => {
    mockThreadOptions(options)
    return {
      sort: mockSort,
      view: mockView,
      setSort: mockSetSort,
      setView: mockSetView,
    }
  },
}))
jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useExternalEmbedsPrefs: () => mockSources,
  useSetExternalEmbedPref: () => mockSetExternal,
}))
jest.mock('#/components/Layout', () => ({
  Screen: ({children, testID}: PropsWithChildren<{testID?: string}>) => (
    <MockView testID={testID}>{children}</MockView>
  ),
  Header: {
    Outer: ({children}: PropsWithChildren) => <>{children}</>,
    BackButton: () => null,
    Content: ({children}: PropsWithChildren) => <>{children}</>,
    TitleText: ({children}: PropsWithChildren) => (
      <MockText>{children}</MockText>
    ),
    Slot: () => null,
  },
  Content: ({children}: PropsWithChildren) => <>{children}</>,
}))
jest.mock('#/components/Button', () => ({
  Button: () => null,
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Link', () => ({Link: () => null}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: (props: PropsWithChildren<{type: string; style: unknown}>) => {
    mockAdmonition(props)
    return <MockText>{props.children}</MockText>
  },
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBubble', () => ({
  Bubbles_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBeaker', () => ({
  Beaker_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconQuote', () => ({
  CloseQuote_Stroke2_Corner1_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconRepost', () => ({
  Repost_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTree', () => ({
  Tree_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/forms/Toggle', () => ({
  Group: (props: GroupProps) => {
    mockGroup(props)
    return <MockView>{props.children}</MockView>
  },
  Item: (props: ItemProps) => {
    mockItem(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={() => props.onChange?.(!props.value)}>
        {props.children}
      </MockPressable>
    )
  },
  Radio: () => null,
  Platform: () => null,
  LabelText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const Wrapper = ({children}: PropsWithChildren) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
const feedProps = {} as ComponentProps<typeof FollowingFeedPreferencesScreen>
const threadProps = {} as ComponentProps<typeof ThreadPreferencesScreen>
const mediaProps = {} as ComponentProps<typeof ExternalMediaPreferencesScreen>
beforeEach(() => {
  jest.clearAllMocks()
  mockServer = undefined
  mockVariables = undefined
  mockSort = undefined
  mockView = 'linear'
  mockSources = undefined
  mockNative = true
  i18n.activate('en')
})
function item(name: string) {
  const p = mockItem.mock.calls.findLast(([p]) => p.name === name)?.[0]
  if (!p) throw Error('Missing item ' + name)
  return p
}

test('Following feed keeps absent/default, false-vs-null fallback, lazy reads and exact mutation properties', async () => {
  const screen = await renderAsync(
    <Wrapper>
      <FollowingFeedPreferencesScreen {...feedProps} />
    </Wrapper>,
  )
  expect(screen.getByTestId('followingFeedPreferencesScreen')).toBeTruthy()
  expect(mockAdmonition.mock.calls.at(-1)?.[0].type).toBe('tip')
  const names = ['show-replies', 'show-reposts', 'show-quotes', 'merge-feed']
  expect(names.map(name => item(name).value)).toEqual([true, true, true, false])
  const readReplies = jest.fn(() => true),
    readReposts = jest.fn(() => true),
    readQuotes = jest.fn(() => true),
    readMerge = jest.fn(() => true)
  mockServer = {
    feedViewPrefs: {
      get hideReplies() {
        return readReplies()
      },
      get hideReposts() {
        return readReposts()
      },
      get hideQuotePosts() {
        return readQuotes()
      },
      get lab_mergeFeedEnabled() {
        return readMerge()
      },
    },
  }
  mockVariables = {
    hideReplies: false,
    hideReposts: null,
    hideQuotePosts: undefined,
    lab_mergeFeedEnabled: false,
  }
  await screen.rerenderAsync(
    <Wrapper>
      <FollowingFeedPreferencesScreen {...feedProps} />
    </Wrapper>,
  )
  expect(names.map(name => item(name).value)).toEqual([
    true,
    false,
    false,
    false,
  ])
  expect(readReplies).not.toHaveBeenCalled()
  expect(readMerge).not.toHaveBeenCalled()
  expect(readReposts).toHaveBeenCalledTimes(1)
  expect(readQuotes).toHaveBeenCalledTimes(1)
  for (const name of names) {
    expect(item(name).type).toBe('checkbox')
    await fireEventAsync.press(screen.getByLabelText(item(name).label))
  }
  expect(mockFeedMutation.mock.calls).toStrictEqual([
    [{hideReplies: true}],
    [{hideReposts: false}],
    [{hideQuotePosts: false}],
    [{lab_mergeFeedEnabled: true}],
  ])
  mockServer = {feedViewPrefs: null}
  mockVariables = null
  await screen.rerenderAsync(
    <Wrapper>
      <FollowingFeedPreferencesScreen {...feedProps} />
    </Wrapper>,
  )
  expect(names.map(name => item(name).value)).toEqual([true, true, true, false])
})

test('Thread preference sort uses actual normalization and empty selection; tree callback retains exact values', async () => {
  mockSort = 'oldest'
  mockView = 'tree'
  const screen = await renderAsync(
    <Wrapper>
      <ThreadPreferencesScreen {...threadProps} />
    </Wrapper>,
  )
  expect(screen.getByTestId('threadPreferencesScreen')).toBeTruthy()
  expect(mockThreadOptions).toHaveBeenLastCalledWith({save: true})
  expect(mockGroup.mock.calls.at(-1)?.[0]).toMatchObject({
    type: 'radio',
    values: ['oldest'],
  })
  expect(item('threaded-mode')).toMatchObject({value: true, type: 'checkbox'})
  const change = mockGroup.mock.calls.at(-1)?.[0].onChange
  for (const values of [['newest'], ['bogus'], []]) change?.(values)
  expect(mockSetSort.mock.calls).toEqual([['newest'], ['top'], ['top']])
  await fireEventAsync.press(screen.getByLabelText('Tree view'))
  expect(mockSetView).toHaveBeenLastCalledWith('linear')
  mockSort = ''
  mockView = 'linear'
  await screen.rerenderAsync(
    <Wrapper>
      <ThreadPreferencesScreen {...threadProps} />
    </Wrapper>,
  )
  expect(mockGroup.mock.calls.at(-1)?.[0].values).toEqual([])
  await fireEventAsync.press(screen.getByLabelText('Tree view'))
  expect(mockSetView).toHaveBeenLastCalledWith('tree')
  act(() => {
    i18n.activate('de')
  })
  expect(screen.queryByText('Sort replies')).toBeNull()
})

test('external media uses actual ordered provider list and excludes exempt media on native and web; exact preference changes', async () => {
  mockSources = {youtube: 'show', spotify: 'hide', tenor: 'show', klipy: 'show'}
  const screen = await renderAsync(
    <Wrapper>
      <ExternalMediaPreferencesScreen {...mediaProps} />
    </Wrapper>,
  )
  expect(screen.getByTestId('externalMediaPreferencesScreen')).toBeTruthy()
  expect(mockAdmonition.mock.calls.at(-1)?.[0].type).toBe('info')
  const providers = [
    'YouTube',
    'YouTube Shorts',
    'Vimeo',
    'Twitch',
    'GIPHY',
    'Spotify',
    'Apple Music',
    'SoundCloud',
    'Flickr',
    'Bandcamp',
    'FreeMix',
  ]
  expect(mockItem.mock.calls.map(([p]) => p.name)).toEqual(providers)
  expect(item('YouTube')).toMatchObject({type: 'checkbox', value: true})
  expect(item('Spotify')).toMatchObject({type: 'checkbox', value: false})
  expect(screen.queryByLabelText('Tenor')).toBeNull()
  expect(screen.queryByLabelText('KLIPY')).toBeNull()
  expect(mockNativeCall).toHaveBeenCalledTimes(23) // one separator before + one per provider, plus one style per provider
  await fireEventAsync.press(screen.getByLabelText('YouTube'))
  await fireEventAsync.press(screen.getByLabelText('Spotify'))
  expect(mockSetExternal.mock.calls).toEqual([
    ['youtube', 'hide'],
    ['spotify', 'show'],
  ])
  await screen.unmountAsync()
  mockSources = null
  mockNative = false
  mockItem.mockClear()
  mockNativeCall.mockClear()
  const webScreen = await renderAsync(
    <Wrapper>
      <ExternalMediaPreferencesScreen {...mediaProps} />
    </Wrapper>,
  )
  expect(mockItem.mock.calls.map(([p]) => p.name)).toEqual(providers)
  expect(item('YouTube').value).toBe(false)
  expect(mockNativeCall).toHaveBeenCalledTimes(23)
  expect(
    mockNativeCall.mock.results.every(result => result.value === undefined),
  ).toBe(true)
  await fireEventAsync.press(webScreen.getByLabelText('YouTube'))
  expect(mockSetExternal).toHaveBeenLastCalledWith('youtube', 'show')
})
