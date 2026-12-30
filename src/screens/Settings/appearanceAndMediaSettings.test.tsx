import {
  type ComponentProps,
  createContext,
  type PropsWithChildren,
  useContext as mockUseContext,
} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {AppearanceSettingsScreen} from './AppearanceSettings'
import {ContentAndMediaSettingsScreen} from './ContentAndMediaSettings'

let mockNative = true
const mockSetMode = jest.fn((_value: string) => {})
const mockSetDark = jest.fn((_value: string) => {})
const mockSetFamily = jest.fn((_value: string) => {})
const mockSetScale = jest.fn((_value: string) => {})
type ThemePrefs = {colorMode: string; darkTheme?: string | null}
let mockPrefs: ThemePrefs = {colorMode: 'system'}
const mockThemePrefsContext = createContext<ThemePrefs>(mockPrefs)
type Fonts = {
  family: string
  scale: string
  setFontFamily: typeof mockSetFamily
  setFontScale: typeof mockSetScale
}
let mockFonts: Fonts = {
  family: 'theme',
  scale: '0',
  setFontFamily: mockSetFamily,
  setFontScale: mockSetScale,
}
const mockFontsContext = createContext<Fonts>(mockFonts)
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
  palette: {
    negative_500: 'red',
    primary_500: 'blue',
    white: 'white',
    contrast_500: 'gray',
    contrast_300: 'silver',
  },
  atoms: {
    text: {color: 'black'},
    text_contrast_medium: {color: 'gray'},
    text_link: {color: 'navy'},
    text_contrast_low: {color: 'gray'},
    bg_contrast_25: {backgroundColor: 'hover'},
    border_contrast_low: {borderColor: 'edge'},
  },
}
type SegmentedRootProps = PropsWithChildren<{
  type: string
  label: string
  value: string
  onChange: (value: string) => void
}>
type SegmentedItemProps = PropsWithChildren<{label: string; value: string}>
const mockSegmented = jest.fn((_props: SegmentedRootProps) => {})
const mockSegmentedItem = jest.fn((_props: SegmentedItemProps) => {})
type AnimatedProps = PropsWithChildren<{
  entering?: unknown
  exiting?: unknown
  layout?: unknown
}>
const mockAnimated = jest.fn((_props: AnimatedProps) => {})
const mockAnimationConfig = jest.fn(
  (_props: {skipEntering?: boolean; skipExiting?: boolean}) => {},
)
type LinkProps = {
  to: string
  label: string
  children?: React.ReactNode | ((args: object) => React.ReactNode)
}
const mockLink = jest.fn((_props: LinkProps) => {})
const mockMetric = jest.fn((_name: string, _metadata: object) => {})
const mockError = jest.fn(
  (_message: string, _metadata: {safeMessage: unknown}) => {},
)
const mockEnabled = jest.fn((_flag: string) => mockFeature)
let mockFeature = true
const mockAnalytics = {
  features: {PostViewCountsEnable: 'view-flag', enabled: mockEnabled},
  metric: mockMetric,
  logger: {error: mockError},
}
let mockProfilePrefs: {bskyAppState: {hidePostViewCounts?: boolean}} | undefined
let mockSaving = false
const mockMutate = jest.fn(
  (_hide: boolean, _opts: {onError: (error: unknown) => void}) => {},
)
const mockToast = jest.fn((_text: string) => {})
let mockBrowser: boolean | null | undefined
let mockAutoplay: boolean | null | undefined
const mockSetBrowser = jest.fn((_enabled: boolean) => {})
const mockSetAutoplay = jest.fn((_disabled: boolean) => {})
let mockTrendingEnabled = false
let mockTrendingDisabled = false
let mockTrendingVideosDisabled = true
const mockSetTrending = jest.fn((_disabled: boolean) => {})
const mockSetTrendingVideos = jest.fn((_disabled: boolean) => {})
type ToggleProps = PropsWithChildren<{
  name: string
  label: string
  value: boolean
  disabled?: boolean
  testID?: string
  onChange: (value: boolean) => void
}>
const mockToggle = jest.fn((_props: ToggleProps) => {})

jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  useAlf: () => ({fonts: mockUseContext(mockFontsContext)}),
  native: (value: unknown) => (mockNative ? value : undefined),
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_WEB() {
    return !mockNative
  },
}))
jest.mock('#/state/ShellState', () => ({
  useThemePrefs: () => mockUseContext(mockThemePrefsContext),
  useSetThemePrefs: () => ({
    setColorMode: mockSetMode,
    setDarkTheme: mockSetDark,
  }),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: mockProfilePrefs}),
  useSetHidePostViewCountsMutation: () => ({
    mutate: mockMutate,
    isPending: mockSaving,
  }),
}))
jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useAutoplayDisabled: () => mockAutoplay,
  useSetAutoplayDisabled: () => mockSetAutoplay,
}))
jest.mock('#/state/preferences/InAppBrowser', () => ({
  useInAppBrowser: () => mockBrowser,
  useSetInAppBrowser: () => mockSetBrowser,
}))
jest.mock('#/state/preferences/TrendingPreferences', () => ({
  useTrendingSettings: () => ({
    trendingDisabled: mockTrendingDisabled,
    trendingVideoDisabled: mockTrendingVideosDisabled,
  }),
  useTrendingSettingsApi: () => ({
    setTrendingDisabled: mockSetTrending,
    setTrendingVideoDisabled: mockSetTrendingVideos,
  }),
}))
jest.mock('#/state/serviceConfigProvider', () => ({
  useTrendingConfig: () => ({enabled: mockTrendingEnabled}),
}))
jest.mock('#/components/Toast', () => ({
  show: (text: string) => mockToast(text),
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
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Button', () => ({
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  Button: ({children}: PropsWithChildren) => <>{children}</>,
}))
jest.mock('#/components/Link', () => ({
  Link: (props: LinkProps) => {
    mockLink(props)
    return (
      <MockView testID={'link' + props.to}>
        {typeof props.children === 'function'
          ? props.children({hovered: false, pressed: false})
          : props.children}
      </MockView>
    )
  },
}))
jest.mock('#/components/forms/SegmentedControl', () => ({
  Root: (props: SegmentedRootProps) => {
    mockSegmented(props)
    return (
      <MockView testID={'segmented-' + props.label}>{props.children}</MockView>
    )
  },
  Item: (props: SegmentedItemProps) => {
    mockSegmentedItem(props)
    return <>{props.children}</>
  },
  ItemText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/forms/Toggle', () => ({
  Item: (props: ToggleProps) => {
    mockToggle(props)
    return <MockView testID={'toggle-' + props.name}>{props.children}</MockView>
  },
  Platform: () => null,
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (props: AnimatedProps) => {
      mockAnimated(props)
      return <MockView>{props.children}</MockView>
    },
  },
  FadeInUp: {animation: 'in'},
  FadeOutUp: {animation: 'out'},
  LinearTransition: {animation: 'linear'},
  LayoutAnimationConfig: (
    props: PropsWithChildren<{skipEntering?: boolean; skipExiting?: boolean}>,
  ) => {
    mockAnimationConfig(props)
    return <>{props.children}</>
  },
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPhone', () => ({
  Phone_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconMoon', () => ({
  Moon_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTextSize', () => ({
  TextSize_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTitleCase', () => ({
  TitleCase_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBubbles', () => ({
  Bubbles_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconCircle', () => ({
  CircleInfo_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconEye', () => ({
  Eye_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconHashtag', () => ({
  Hashtag_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconHome', () => ({
  Home_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconMacintosh', () => ({
  Macintosh_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPlay', () => ({
  Play_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTrending', () => ({
  Trending2_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconWindow', () => ({
  Window_Stroke2_Corner2_Rounded: () => null,
}))

const i18n = setupI18n({locale: 'en', messages: {en, de}})
const Wrapper = ({children}: PropsWithChildren) => (
  <mockThemePrefsContext.Provider value={mockPrefs}>
    <mockFontsContext.Provider value={mockFonts}>
      <I18nProvider i18n={i18n}>{children}</I18nProvider>
    </mockFontsContext.Provider>
  </mockThemePrefsContext.Provider>
)
const appearanceProps = {} as ComponentProps<typeof AppearanceSettingsScreen>
const mediaProps = {} as ComponentProps<typeof ContentAndMediaSettingsScreen>
beforeEach(() => {
  jest.clearAllMocks()
  mockNative = true
  mockPrefs = {colorMode: 'system'}
  mockFonts = {
    family: 'theme',
    scale: '0',
    setFontFamily: mockSetFamily,
    setFontScale: mockSetScale,
  }
  mockFeature = true
  mockProfilePrefs = undefined
  mockSaving = false
  mockBrowser = null
  mockAutoplay = undefined
  mockTrendingEnabled = false
  mockTrendingDisabled = false
  mockTrendingVideosDisabled = true
  i18n.activate('en')
})

test('appearance preserves all controlled values, native transitions and exact setter calls', async () => {
  const screen = await renderAsync(
    <AppearanceSettingsScreen {...appearanceProps} />,
    {wrapper: Wrapper},
  )
  expect(screen.getByTestId('preferencesThreadsScreen')).toBeTruthy()
  expect(screen.getByText('Appearance')).toBeTruthy()
  expect(
    mockSegmented.mock.calls.slice(-4).map(([p]) => [p.label, p.value, p.type]),
  ).toEqual([
    ['Color mode', 'system', 'radio'],
    ['Dark theme', 'dim', 'radio'],
    ['Font', 'theme', 'radio'],
    ['Font size', '0', 'radio'],
  ])
  expect(mockSegmentedItem.mock.calls.map(([p]) => p.value)).toEqual([
    'system',
    'light',
    'dark',
    'dim',
    'dark',
    'system',
    'theme',
    '-1',
    '0',
    '1',
  ])
  expect(mockAnimationConfig.mock.calls.at(-1)?.[0]).toMatchObject({
    skipEntering: true,
    skipExiting: true,
  })
  const builders = jest.requireMock<{
    FadeInUp: object
    FadeOutUp: object
    LinearTransition: object
  }>('react-native-reanimated')
  const transition = mockAnimated.mock.calls.findLast(([p]) =>
    Object.hasOwn(p, 'entering'),
  )?.[0]
  expect(transition?.entering).toBe(builders.FadeInUp)
  expect(transition?.exiting).toBe(builders.FadeOutUp)
  expect(
    mockAnimated.mock.calls.findLast(([p]) => Object.hasOwn(p, 'layout'))?.[0]
      .layout,
  ).toBe(builders.LinearTransition)
  act(() => {
    const [mode, dark, font, scale] = mockSegmented.mock.calls
      .slice(-4)
      .map(([p]) => p)
    mode.onChange('light')
    dark.onChange('dark')
    font.onChange('system')
    scale.onChange('1')
  })
  expect(mockSetMode).toHaveBeenLastCalledWith('light')
  expect(mockSetDark).toHaveBeenLastCalledWith('dark')
  expect(mockSetFamily).toHaveBeenLastCalledWith('system')
  expect(mockSetScale).toHaveBeenLastCalledWith('1')
  mockPrefs = {colorMode: 'light', darkTheme: 'dark'}
  mockFonts = {...mockFonts, family: 'system', scale: '-2'}
  await screen.rerenderAsync(<AppearanceSettingsScreen {...appearanceProps} />)
  expect(screen.queryByTestId('segmented-Dark theme')).toBeNull()
  expect(
    mockSegmented.mock.calls.findLast(([p]) => p.label === 'Font size')?.[0]
      .value,
  ).toBe('-2')
  act(() => {
    i18n.activate('de')
  })
  expect(screen.queryByText('Appearance')).toBeNull()
})

test('web appearance forwards explicit undefined native animation props', async () => {
  mockNative = false
  mockPrefs = {colorMode: 'dark', darkTheme: 'dark'}
  const screen = await renderAsync(
    <AppearanceSettingsScreen {...appearanceProps} />,
    {wrapper: Wrapper},
  )
  expect(screen.getByTestId('segmented-Dark theme')).toBeTruthy()
  const transition = mockAnimated.mock.calls.findLast(([p]) =>
    Object.hasOwn(p, 'entering'),
  )?.[0]
  const layout = mockAnimated.mock.calls.findLast(([p]) =>
    Object.hasOwn(p, 'layout'),
  )?.[0]
  expect(Object.hasOwn(transition ?? {}, 'entering')).toBe(true)
  expect(Object.hasOwn(transition ?? {}, 'exiting')).toBe(true)
  expect(Object.hasOwn(layout ?? {}, 'layout')).toBe(true)
  expect(transition?.entering).toBeUndefined()
  expect(transition?.exiting).toBeUndefined()
  expect(layout?.layout).toBeUndefined()
})

function lastToggle(name: string) {
  const found = mockToggle.mock.calls.findLast(([p]) => p.name === name)?.[0]
  if (!found) throw Error('missing toggle ' + name)
  return found
}

test('content/media preserves link order, feature/disabled states and raw preference mutation error behavior', async () => {
  const screen = await renderAsync(
    <ContentAndMediaSettingsScreen {...mediaProps} />,
    {wrapper: Wrapper},
  )
  expect(screen.getByText('Content and media')).toBeTruthy()
  expect(mockEnabled).toHaveBeenCalledWith('view-flag')
  expect(mockLink.mock.calls.slice(-5).map(([p]) => [p.to, p.label])).toEqual([
    ['/settings/saved-feeds', 'Manage saved feeds'],
    ['/settings/threads', 'Thread preferences'],
    ['/settings/following-feed', 'Following feed preferences'],
    ['/settings/external-embeds', 'External media'],
    ['/settings/interests', 'Your interests'],
  ])
  expect(lastToggle('show_post_view_counts')).toMatchObject({
    value: true,
    disabled: true,
    testID: 'showPostViewCountsToggle',
  })
  expect(lastToggle('use_in_app_browser').value).toBe(false)
  expect(lastToggle('disable_autoplay').value).toBe(true)
  expect(screen.queryByTestId('toggle-show_trending_topics')).toBeNull()
  mockProfilePrefs = {bskyAppState: {hidePostViewCounts: true}}
  mockSaving = true
  await screen.rerenderAsync(<ContentAndMediaSettingsScreen {...mediaProps} />)
  expect(lastToggle('show_post_view_counts')).toMatchObject({
    value: false,
    disabled: true,
  })
  mockSaving = false
  mockTrendingEnabled = true
  await screen.rerenderAsync(<ContentAndMediaSettingsScreen {...mediaProps} />)
  expect(lastToggle('show_post_view_counts')).toMatchObject({
    value: false,
    disabled: false,
  })
  act(() => {
    lastToggle('show_post_view_counts').onChange(true)
  })
  expect(mockMetric).toHaveBeenLastCalledWith('postViewCounts:show', {
    context: 'settings',
  })
  expect(mockMutate.mock.calls.at(-1)?.[0]).toBe(false)
  const onError = mockMutate.mock.calls.at(-1)?.[1].onError
  onError?.(new Error('Network request failed'))
  expect(mockToast).toHaveBeenLastCalledWith(
    'There was an issue saving your preference. Please try again.',
  )
  expect(mockError).not.toHaveBeenCalled()
  const raw = new Error('Server failed')
  onError?.(raw)
  expect(mockError).toHaveBeenLastCalledWith(
    'Failed to save post view count preference',
    {safeMessage: raw},
  )
  expect(mockError.mock.calls.at(-1)?.[1].safeMessage).toBe(raw)
  expect(lastToggle('show_trending_topics').value).toBe(true)
  expect(lastToggle('show_trending_videos').value).toBe(false)
  act(() => {
    lastToggle('use_in_app_browser').onChange(true)
    lastToggle('disable_autoplay').onChange(false)
    lastToggle('show_trending_topics').onChange(false)
    lastToggle('show_trending_videos').onChange(true)
  })
  expect(mockSetBrowser).toHaveBeenLastCalledWith(true)
  expect(mockSetAutoplay).toHaveBeenLastCalledWith(true)
  expect(mockMetric.mock.calls.slice(-2)).toEqual([
    ['trendingTopics:hide', {context: 'settings'}],
    ['trendingVideos:show', {context: 'settings'}],
  ])
  expect(mockSetTrending).toHaveBeenLastCalledWith(true)
  expect(mockSetTrendingVideos).toHaveBeenLastCalledWith(false)
  act(() => {
    i18n.activate('de')
  })
  expect(screen.queryByText('Content and media')).toBeNull()
})

test('web hides only native/feature-disabled controls while keeping autoplay and trending', async () => {
  mockNative = false
  mockFeature = false
  mockTrendingEnabled = true
  mockAutoplay = true
  const screen = await renderAsync(
    <ContentAndMediaSettingsScreen {...mediaProps} />,
    {wrapper: Wrapper},
  )
  expect(screen.queryByTestId('toggle-show_post_view_counts')).toBeNull()
  expect(screen.queryByTestId('toggle-use_in_app_browser')).toBeNull()
  expect(lastToggle('disable_autoplay').value).toBe(false)
  expect(lastToggle('show_trending_topics').value).toBe(true)
  expect(lastToggle('show_trending_videos').value).toBe(false)
})
