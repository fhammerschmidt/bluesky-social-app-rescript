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
import {type SearchFilters} from '../searchParams'
import {type useActions} from '../searchShellActions'
import {SearchScreenShell} from '../Shell'

type MockViewProps = import('react-native').ViewProps
let mockWeb = false
let mockGtMobile = false
let mockQuery = 'cats'
let mockFilters: SearchFilters = {lang: 'de'}
let mockHasFilters = true
let mockRoute = {name: 'Search', params: {tab: 'latest'}}
const mockSetFilters = jest.fn<void, [SearchFilters]>()
const mockMetric = jest.fn()
const mockToast = jest.fn()
const mockClipboard = jest.fn<Promise<boolean>, [string]>()
const mockFocusEffects: Array<() => void | (() => void)> = []
const mockSubscribe = jest.fn(() => () => {})
const mockZoom = jest.fn()
const mockAutocomplete = jest.fn(() => ({
  items: [{type: 'profile'}],
  isFetching: false,
}))
const mockInput = jest.fn((_props: Record<string, unknown>) => {})
const mockInner = jest.fn((_props: Record<string, unknown>) => {})
const mockAdvanced = jest.fn((_props: Record<string, unknown>) => {})
const mockDetected = jest.fn((_props: Record<string, unknown>) => {})
const mockResults = jest.fn((_props: Record<string, unknown>) => {})
const mockHistory = jest.fn((_props: Record<string, unknown>) => {})
const mockAnimation = jest.fn((_props: Record<string, unknown>) => {})
const mockActions = jest.fn((_props: Parameters<typeof useActions>[0]) => {})
const mockNoop = () => {}
const mockUpdateHistory = jest.fn()
const mockProfiles = [
  {did: 'did:plc:a'},
  {did: 'did:plc:b'},
  {did: 'did:plc:c'},
]
const mockHistoryValues = {
  termHistory: ['old'],
  accountHistory: ['did:plc:c', 'did:plc:a'],
  accountHistoryProfiles: {profiles: mockProfiles},
  updateSearchHistory: mockUpdateHistory,
  updateProfileHistory: mockNoop,
  deleteSearchHistoryItem: mockNoop,
  deleteProfileHistoryItem: mockNoop,
  clearAllHistory: mockNoop,
}
jest.mock('react-native', () => {
  const React = jest.requireActual<typeof import('react')>('react')
  const actual =
    jest.requireActual<typeof import('react-native')>('react-native')
  const View = React.forwardRef<
    {getBoundingClientRect: () => {height: number}},
    MockViewProps
  >(function MockMeasuredView(props, ref) {
    'use no memo'
    React.useImperativeHandle(
      ref,
      () => ({getBoundingClientRect: () => ({height: 88})}),
      [],
    )
    return React.createElement(actual.View, props)
  })
  return Object.create(actual, {
    View: {value: View, enumerable: true},
    Platform: {get: () => actual.Platform, enumerable: true},
  })
})
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_NATIVE() {
    return !mockWeb
  },
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({mockAtom: String(key)})}),
  native: (value: unknown) => (mockWeb ? undefined : value),
  web: (value: unknown) => (mockWeb ? value : undefined),
  platform: (style: {web: unknown; native: unknown}) =>
    mockWeb ? style.web : style.native,
  tokens: {space: {xs: 4}},
  useTheme: () => ({atoms: {bg: {backgroundColor: 'black'}}}),
  useBreakpoints: () => ({gtMobile: mockGtMobile}),
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => ({}),
  useRoute: () => mockRoute,
  useIsFocused: () => true,
  useFocusEffect: (callback: () => void | (() => void)) =>
    mockFocusEffects.push(callback),
}))
jest.mock('#/lib/hooks/useViewportZoomLock', () => ({
  useViewportZoomLock: (props: unknown) => mockZoom(props),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: {did: 'did:plc:me'}}),
}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => ({})}))
jest.mock('#/state/events', () => ({listenSoftReset: () => mockSubscribe()}))
jest.mock('#/components/Autocomplete', () => ({
  useAutocomplete: (...args: []) => mockAutocomplete(...args),
}))
jest.mock('../searchQueryManager', () => ({
  useNavigation: () => ({}),
  useRoute: () => mockRoute,
  get isWeb() {
    return mockWeb
  },
  getTabIndex: (tab: string) => (tab === 'latest' ? 1 : 0),
  useQueryManager: () => ({
    query: mockQuery,
    filters: mockFilters,
    hasFilters: mockHasFilters,
    fromMe: false,
    setFilters: mockSetFilters,
  }),
}))
jest.mock('../searchHistoryState', () => ({
  useHistory: () => mockHistoryValues,
}))
jest.mock('../searchShellActions', () => ({
  useActions: (props: Parameters<typeof useActions>[0]) => {
    mockActions(props)
    return {
      onPressClearQuery: () => props.updateSearchText(''),
      onChangeText: props.updateSearchText,
      onPressCancelSearch: () => props.setShowAutocomplete(false),
      onSubmit: () => mockNoop,
      onSubmitAdvanced: mockNoop,
      onAutocompleteResultPress: mockNoop,
      handleHistoryItemClick: mockNoop,
      handleProfileClick: mockNoop,
      onSelectProfile: mockNoop,
      onSelectSearch: mockNoop,
      onSoftReset: mockNoop,
      onSearchInputFocus: () => props.setShowAutocomplete(true),
      focusSearchInput: mockNoop,
    }
  },
}))
jest.mock('#/components/Layout', () => ({
  Screen: ({children, testID}: PropsWithChildren<{testID: string}>) => (
    <MockView testID={testID}>{children}</MockView>
  ),
  Center: ({children}: PropsWithChildren) => children,
  Header: {
    Outer: ({children}: PropsWithChildren) => (
      <MockView testID="header">{children}</MockView>
    ),
    MenuButton: () => <MockText>menu button</MockText>,
    BackButton: () => <MockText>back button</MockText>,
    Content: ({children}: PropsWithChildren) => children,
    TitleText: ({children}: PropsWithChildren) => (
      <MockText>{children}</MockText>
    ),
    Slot: () => null,
  },
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    children,
    onPress,
    label,
  }: PropsWithChildren<{onPress: () => void; label: string}>) => (
    <MockPressable
      accessibilityRole="button"
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonIcon: () => null,
}))
jest.mock('#/components/icons/SvgIconArrow', () => ({
  ArrowLeft_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconArrowShareRight', () => ({
  ArrowShareRight_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (props: PropsWithChildren<Record<string, unknown>>) => {
      mockAnimation(props)
      return <MockView>{props.children}</MockView>
    },
  },
  FadeInDown: {easing: () => 'enter'},
  FadeOutDown: {easing: () => 'exit'},
  Easing: {out: (x: unknown) => x, cubic: 'cubic'},
}))
jest.mock('expo-clipboard', () => ({
  setStringAsync: (value: string) => mockClipboard(value),
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('../components/SearchAutocompleteInput', () => ({
  SearchAutocompleteInput: (props: Record<string, unknown>) => {
    mockInput(props)
    return <MockView testID="autocomplete-input" />
  },
}))
jest.mock('../components/AdvancedSearchDialog', () => ({
  AdvancedSearchDialog: (props: Record<string, unknown>) => {
    mockAdvanced(props)
    return <MockView testID="advanced" />
  },
}))
jest.mock('../components/DetectedLanguagesAdmonition', () => ({
  DetectedLanguagesAdmonition: (props: Record<string, unknown>) => {
    mockDetected(props)
    return <MockView testID="detected" />
  },
}))
jest.mock('../components/SearchHistory', () => ({
  SearchHistory: (props: Record<string, unknown>) => {
    mockHistory(props)
    return <MockView testID="history" />
  },
}))
jest.mock('../components/AutocompleteResults', () => ({
  AutocompleteResults: (props: Record<string, unknown>) => {
    mockResults(props)
    return <MockView testID="results" />
  },
}))
jest.mock('../SearchScreenInner', () => ({
  SearchScreenInner: (props: Record<string, unknown>) => {
    mockInner(props)
    return <MockView testID="inner" />
  },
}))

const i18n = setupI18n({locale: 'en', messages: {en, de}})
function Wrapper({children}: PropsWithChildren) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
type PropsMock = jest.Mock<void, [Record<string, unknown>]>
const last = (fn: PropsMock): Record<string, unknown> => {
  const props = fn.mock.calls.at(-1)?.[0]
  if (!props) throw new Error('Expected rendered props')
  return props
}
const call = (fn: PropsMock, key: string, ...args: unknown[]) => {
  const callback = last(fn)[key]
  if (typeof callback !== 'function') throw new Error(key)
  return (callback as (...args: unknown[]) => unknown)(...args)
}
const renderShell = (
  props: Partial<Parameters<typeof SearchScreenShell>[0]> = {},
) =>
  renderAsync(<SearchScreenShell queryParam="" testID="shell" {...props} />, {
    wrapper: Wrapper,
    createNodeMock: () => ({getBoundingClientRect: () => ({height: 88})}),
  })
beforeEach(() => {
  jest.clearAllMocks()
  mockWeb = false
  mockGtMobile = false
  mockQuery = 'cats'
  mockFilters = {lang: 'de'}
  mockHasFilters = true
  mockRoute = {name: 'Search', params: {tab: 'latest'}}
  mockFocusEffects.length = 0
  mockClipboard.mockResolvedValue(true)
  i18n.activate('en')
})

test('native search initial tab and query, filters, language clear and clipboard outcomes', async () => {
  const shell = await renderShell({isExplore: true, navButton: 'back'})
  expect(shell.getByText('Explore')).toBeTruthy()
  expect(shell.getByText('back button')).toBeTruthy()
  expect(mockAutocomplete).toHaveBeenLastCalledWith({
    type: 'profile',
    query: 'cats',
  })
  expect(last(mockInput)).toMatchObject({
    value: 'cats',
    placeholder: 'Search',
    fixedParams: false,
    hotkey: true,
    hitSlop: {top: 0},
  })
  expect(last(mockInner)).toMatchObject({
    activeTab: 1,
    query: 'cats',
    filters: {lang: 'de'},
    headerHeight: 0,
  })
  expect(last(mockDetected)).toMatchObject({
    query: 'cats',
    sort: 'latest',
    enabled: true,
  })
  expect(last(mockAdvanced)).toMatchObject({disabled: false, q: 'cats'})
  call(mockDetected, 'onPressLanguage', '')
  expect(mockSetFilters.mock.calls.at(-1)?.[0]).toStrictEqual({lang: undefined})
  act(() => {
    call(mockInner, 'setActiveTab', 2)
  })
  expect(last(mockAdvanced)).toMatchObject({disabled: true})
  expect(last(mockDetected)).toMatchObject({sort: 'top', enabled: false})
  await fireEventAsync.press(
    shell.getByRole('button', {name: 'Share this search'}),
  )
  expect(mockClipboard).toHaveBeenLastCalledWith(
    'https://bsky.app/search?q=cats&lang=de',
  )
  expect(mockMetric).toHaveBeenLastCalledWith('search:shareLink:press', {
    filterCount: 1,
  })
  expect(mockToast).toHaveBeenLastCalledWith('Copied link to clipboard', {
    type: 'success',
  })
  mockClipboard.mockRejectedValueOnce(new Error('no clipboard'))
  await fireEventAsync.press(
    shell.getByRole('button', {name: 'Share this search'}),
  )
  expect(mockToast).toHaveBeenLastCalledWith('Failed to copy link', {
    type: 'error',
  })
  expect(mockZoom).toHaveBeenCalledWith({enabled: true})
  expect(typeof mockFocusEffects.at(-1)?.()).toBe('function')
  expect(mockSubscribe).toHaveBeenCalled()
})

test('web desktop header hidden, measured sticky height, focus effect, history order and native transition absence', async () => {
  mockWeb = true
  mockGtMobile = true
  const shell = await renderShell({inputPlaceholder: 'custom'})
  expect(shell.queryByTestId('header')).toBeNull()
  expect(last(mockInput)).toMatchObject({placeholder: 'custom', value: 'cats'})
  expect(mockAutocomplete).toHaveBeenLastCalledWith({
    type: 'profile',
    query: '',
  })
  expect(last(mockInner)).toMatchObject({headerHeight: 88})
  expect(shell.getByTestId('advanced')).toBeTruthy()
  act(() => {
    call(mockInput, 'onFocus')
  })
  expect(shell.queryByTestId('advanced')).toBeNull()
  expect(shell.getByTestId('history')).toBeTruthy()
  expect(last(mockHistory).selectedProfiles).toEqual([
    mockProfiles[0],
    mockProfiles[2],
  ])
  expect(last(mockAnimation)).toMatchObject({
    entering: undefined,
    exiting: undefined,
    accessibilityViewIsModal: true,
    accessibilityRole: 'list',
  })
  await fireEventAsync.press(shell.getByRole('button', {name: 'Cancel search'}))
  expect(shell.queryByTestId('history')).toBeNull()
  mockQuery = 'dogs'
  await shell.rerenderAsync(
    <SearchScreenShell
      queryParam=""
      testID="shell"
      inputPlaceholder="custom"
    />,
  )
  act(() => {
    mockFocusEffects.at(-2)?.()
  })
  expect(last(mockInput)).toMatchObject({value: 'dogs'})
})

test('native focused inline results, then empty recent history; fixed params suppress overlay', async () => {
  const shell = await renderShell()
  act(() => {
    call(mockInput, 'onFocus')
  })
  expect(shell.getByTestId('results')).toBeTruthy()
  expect(last(mockResults)).toMatchObject({
    searchText: 'cats',
    isFetching: false,
  })
  expect(last(mockAnimation)).toMatchObject({
    entering: 'enter',
    exiting: 'exit',
  })
  act(() => {
    call(mockInput, 'onChangeText', '')
  })
  expect(shell.getByTestId('history')).toBeTruthy()
  expect(shell.queryByTestId('results')).toBeNull()
  await shell.rerenderAsync(
    <SearchScreenShell
      queryParam=""
      testID="shell"
      fixedParams={{lang: 'en'}}
    />,
  )
  expect(last(mockInput)).toMatchObject({fixedParams: true})
  expect(shell.queryByTestId('history')).toBeNull()
  expect(shell.queryByTestId('results')).toBeNull()
})

// The canonical query module exposes the same original mock.
jest.mock('#/components/Autocomplete/AutocompleteQuery', () =>
  jest.requireMock('#/components/Autocomplete'),
)
