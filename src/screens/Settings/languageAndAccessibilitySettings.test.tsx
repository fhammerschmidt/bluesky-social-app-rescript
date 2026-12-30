import {
  type ComponentProps,
  createContext,
  type PropsWithChildren,
  useContext as mockUseContext,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {APP_LANGUAGES, LANGUAGES} from '#/locale/languages'
import {languageName, sanitizeAppLanguageSetting} from '#/locale/localeHelpers'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {AccessibilitySettingsScreen} from './AccessibilitySettings'
import {LanguageSettingsScreen} from './LanguageSettings'

type Prefs = {
  primaryLanguage: string
  appLanguage: string
  contentLanguages: string[]
  postLanguageHistory: string[]
}
let mockPrefs: Prefs = {
  primaryLanguage: 'de',
  appLanguage: 'en',
  contentLanguages: ['fr'],
  postLanguageHistory: [],
}
const mockPrefsContext = createContext<Prefs>(mockPrefs)
const mockSetApp = jest.fn((_language: string) => {})
const mockSetPrimary = jest.fn((_language: string) => {})
const mockSetContent = jest.fn((_languages: string[]) => {})
const mockApi = {
  setAppLanguage: mockSetApp,
  setPrimaryLanguage: mockSetPrimary,
  setContentLanguages: mockSetContent,
}
let mockNative = true
let mockRequireAlt: boolean | null | undefined
let mockLargeBadge: boolean | null | undefined
let mockHaptics: boolean | null | undefined
const mockSetRequire = jest.fn((_enabled: boolean) => {})
const mockSetBadge = jest.fn((_enabled: boolean) => {})
const mockSetHaptics = jest.fn((_disabled: boolean) => {})
const mockOpen = jest.fn()
const mockControl = {open: mockOpen, close: jest.fn()}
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
    text_link: {color: 'navy'},
    text_contrast_low: {color: 'gray'},
    bg_contrast_25: {backgroundColor: 'hover'},
    border_contrast_low: {borderColor: 'edge'},
  },
}
type SelectItem = {label: string; value: string}
type SelectRootProps = PropsWithChildren<{
  value: string
  onValueChange: (value: string) => void
}>
type SelectContentProps = {
  label: string
  items: SelectItem[]
  renderItem: (item: SelectItem) => React.ReactNode
}
const mockRoot = jest.fn((_props: SelectRootProps) => {})
const mockSelect = jest.fn((_props: SelectContentProps) => {})
type GroupProps = PropsWithChildren<{
  label: string
  values: string[]
  onChange: (values: string[]) => void
}>
type ItemProps = {
  name: string
  label: string
  value?: boolean
  onChange?: (value: boolean) => void
  children: React.ReactNode | ((state: {selected: boolean}) => React.ReactNode)
}
const mockGroup = jest.fn((_props: GroupProps) => {})
const mockItem = jest.fn((_props: ItemProps) => {})
const mockGroupContext = createContext<string[]>([])
const mockButton = jest.fn((_props: {label: string; onPress: () => void}) => {})
type DialogProps = {
  control: typeof mockControl
  titleText: React.ReactNode
  subtitleText: React.ReactNode
  currentLanguages: string[]
  onSelectLanguages: (languages: string[]) => void
}
const mockDialog = jest.fn((_props: DialogProps) => {})
const mockFrames: Array<FrameRequestCallback> = []

jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  web: (style: object) => style,
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_WEB() {
    return !mockNative
  },
}))
jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useLanguagePrefs: () => mockUseContext(mockPrefsContext),
  useLanguagePrefsApi: () => mockApi,
  useRequireAltTextEnabled: () => mockRequireAlt,
  useSetRequireAltTextEnabled: () => mockSetRequire,
  useHapticsDisabled: () => mockHaptics,
  useSetHapticsDisabled: () => mockSetHaptics,
}))
jest.mock('#/state/preferences/LargeAltBadge', () => ({
  useLargeAltBadgeEnabled: () => mockLargeBadge,
  useSetLargeAltBadgeEnabled: () => mockSetBadge,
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
jest.mock('#/components/Link', () => ({
  Link: ({children}: PropsWithChildren) => <>{children}</>,
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Button', () => ({
  Button: (props: PropsWithChildren<{label: string; onPress: () => void}>) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {props.children}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/components/dialogs/LanguageSelectDialog', () => {
  const Dialog = (props: DialogProps) => {
    mockDialog(props)
    return null
  }
  return {LanguageSelectDialog: Dialog, make: Dialog}
})
jest.mock('#/components/Select', () => ({
  Root: (props: SelectRootProps) => {
    mockRoot(props)
    return <MockView>{props.children}</MockView>
  },
  Trigger: ({children, label}: PropsWithChildren<{label: string}>) => (
    <MockView>
      <MockText>{label}</MockText>
      {children}
    </MockView>
  ),
  ValueText: () => null,
  Icon: () => null,
  Content: (props: SelectContentProps) => {
    mockSelect(props)
    return (
      <MockView>
        {props.items[0] ? props.renderItem(props.items[0]) : null}
      </MockView>
    )
  },
  Item: ({children}: PropsWithChildren) => <>{children}</>,
  ItemIndicator: () => null,
  ItemText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/forms/Toggle/Panel', () => {
  const toggle = jest.requireMock<typeof import('#/components/forms/Toggle')>(
    '#/components/forms/Toggle',
  )
  return {
    make: toggle.Panel,
    Group$make: toggle.PanelGroup,
    Text$make: toggle.PanelText,
    Icon$make: toggle.PanelIcon,
  }
})
jest.mock('#/components/forms/Toggle', () => ({
  Group: (props: GroupProps) => {
    mockGroup(props)
    return (
      <mockGroupContext.Provider value={props.values}>
        {props.children}
      </mockGroupContext.Provider>
    )
  },
  Item: (props: ItemProps) => {
    const values = mockUseContext(mockGroupContext)
    mockItem(props)
    return (
      <MockView testID={'toggle-' + props.name}>
        {typeof props.children === 'function'
          ? props.children({selected: values.includes(props.name)})
          : props.children}
      </MockView>
    )
  },
  PanelGroup: ({children}: PropsWithChildren) => <>{children}</>,
  Panel: ({children}: PropsWithChildren) => <>{children}</>,
  Checkbox: () => null,
  PanelText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  PanelIcon: () => null,
  LabelText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  Platform: () => null,
}))
jest.mock('#/components/icons/SvgIconPlus', () => ({
  PlusLarge_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconAccessibility', () => ({
  Accessibility_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconHaptic', () => ({
  Haptic_Stroke2_Corner2_Rounded: () => null,
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const Wrapper = ({children}: PropsWithChildren) => (
  <mockPrefsContext.Provider value={mockPrefs}>
    <I18nProvider i18n={i18n}>{children}</I18nProvider>
  </mockPrefsContext.Provider>
)
const languageProps = {} as ComponentProps<typeof LanguageSettingsScreen>
const accessibilityProps = {} as ComponentProps<
  typeof AccessibilitySettingsScreen
>
beforeEach(() => {
  jest.clearAllMocks()
  mockPrefs = {
    primaryLanguage: 'de',
    appLanguage: 'en',
    contentLanguages: ['fr'],
    postLanguageHistory: [],
  }
  mockNative = true
  mockRequireAlt = undefined
  mockLargeBadge = null
  mockHaptics = undefined
  mockFrames.length = 0
  i18n.activate('en')
  jest
    .spyOn(globalThis, 'requestAnimationFrame')
    .mockImplementation(callback => {
      mockFrames.push(callback)
      return mockFrames.length
    })
})
afterEach(() => jest.restoreAllMocks())

test('language choices retain actual deduplication/collation and silent empty/repeated selections', async () => {
  const screen = await renderAsync(
    <LanguageSettingsScreen {...languageProps} />,
    {wrapper: Wrapper},
  )
  expect(screen.getByTestId('PreferencesLanguagesScreen')).toBeTruthy()
  expect(screen.getByText('Languages')).toBeTruthy()
  expect(mockRoot.mock.calls.slice(-2).map(([p]) => p.value)).toEqual([
    'en',
    'de',
  ])
  const appItems = mockSelect.mock.calls.findLast(
    ([p]) => p.label === 'App language',
  )?.[0].items
  const primaryItems = mockSelect.mock.calls.findLast(
    ([p]) => p.label === 'Primary language',
  )?.[0].items
  expect(appItems).toEqual(
    APP_LANGUAGES.map(lang => ({label: lang.name, value: lang.code2})),
  )
  expect(primaryItems).toEqual(
    LANGUAGES.filter(
      (lang, i, all) =>
        lang.code2 && all.findIndex(l => l.code2 === lang.code2) === i,
    )
      .map(lang => ({label: languageName(lang, 'en'), value: lang.code2}))
      .sort((a, b) => a.label.localeCompare(b.label, 'en')),
  )
  const [app, primary] = mockRoot.mock.calls.slice(-2).map(([p]) => p)
  act(() => {
    app.onValueChange('')
    app.onValueChange('en')
    primary.onValueChange('')
    primary.onValueChange('de')
  })
  expect(mockSetApp).not.toHaveBeenCalled()
  expect(mockSetPrimary).not.toHaveBeenCalled()
  act(() => {
    app.onValueChange('de')
    app.onValueChange('invalid')
    primary.onValueChange('es')
  })
  expect(mockSetApp.mock.calls).toEqual([
    ['de'],
    [sanitizeAppLanguageSetting('invalid')],
  ])
  expect(mockSetPrimary.mock.calls).toEqual([['es']])
  mockPrefs = {...mockPrefs, appLanguage: 'de', primaryLanguage: 'es'}
  await screen.rerenderAsync(<LanguageSettingsScreen {...languageProps} />)
  expect(mockRoot.mock.calls.slice(-2).map(([p]) => p.value)).toEqual([
    'de',
    'es',
  ])
  act(() => {
    i18n.activate('de')
  })
  expect(screen.queryByText('Languages')).toBeNull()
})

test('content language UI updates immediately, retains recent selection order, and writes exact array only on animation frame', async () => {
  const screen = await renderAsync(
    <LanguageSettingsScreen {...languageProps} />,
    {wrapper: Wrapper},
  )
  // Existing behavior: original spreads primaryLanguage string into Set input.
  expect(screen.getByTestId('toggle-fr')).toBeTruthy()
  expect(screen.queryByTestId('toggle-de')).toBeNull()
  expect(mockGroup.mock.calls.at(-1)?.[0].values).toBe(
    mockPrefs.contentLanguages,
  )
  mockFrames.length = 0
  const selection = ['fr', 'es']
  act(() => {
    mockDialog.mock.calls.at(-1)?.[0].onSelectLanguages(selection)
  })
  expect(mockSetContent).not.toHaveBeenCalled()
  expect(mockGroup.mock.calls.at(-1)?.[0].values).toBe(selection)
  expect(screen.getByTestId('toggle-es')).toBeTruthy()
  expect(mockFrames).toHaveLength(1)
  act(() => {
    mockFrames[0](10)
  })
  expect(mockSetContent.mock.calls.at(-1)?.[0]).toBe(selection)
  mockFrames.length = 0
  const empty: string[] = []
  act(() => {
    mockGroup.mock.calls.at(-1)?.[0].onChange(empty)
  })
  expect(mockGroup.mock.calls.at(-1)?.[0].values).toBe(empty)
  expect(
    screen.getByText('All languages will be shown in your feeds.'),
  ).toBeTruthy()
  expect(screen.getByTestId('toggle-fr')).toBeTruthy()
  expect(screen.getByTestId('toggle-es')).toBeTruthy()
  act(() => {
    mockFrames[0](20)
  })
  expect(mockSetContent.mock.calls.at(-1)?.[0]).toBe(empty)
  expect(mockDialog.mock.calls.at(-1)?.[0].currentLanguages).toBe(empty)
  expect(mockDialog.mock.calls.at(-1)?.[0].control).toBe(mockControl)
  expect(
    mockButton.mock.calls.findLast(
      ([p]) => p.label === 'Add more languages…',
    )?.[0].onPress,
  ).toBe(mockOpen)
})

test('accessibility settings keep exact nullish defaults, bool setters and native-only haptics', async () => {
  const native = await renderAsync(
    <AccessibilitySettingsScreen {...accessibilityProps} />,
    {wrapper: Wrapper},
  )
  expect(native.getByText('Accessibility')).toBeTruthy()
  expect(native.getByTestId('toggle-haptics')).toBeTruthy()
  expect(mockItem.mock.calls.slice(-3).map(([p]) => [p.name, p.value])).toEqual(
    [
      ['require_alt_text', false],
      ['large_alt_badge', false],
      ['haptics', false],
    ],
  )
  act(() => {
    for (const [p] of mockItem.mock.calls.slice(-3)) p.onChange?.(true)
  })
  expect(mockSetRequire).toHaveBeenLastCalledWith(true)
  expect(mockSetBadge).toHaveBeenLastCalledWith(true)
  expect(mockSetHaptics).toHaveBeenLastCalledWith(true)
  await native.unmountAsync()
  mockNative = false
  mockRequireAlt = true
  mockLargeBadge = true
  mockHaptics = true
  mockItem.mockClear()
  const web = await renderAsync(
    <AccessibilitySettingsScreen {...accessibilityProps} />,
    {wrapper: Wrapper},
  )
  expect(web.queryByTestId('toggle-haptics')).toBeNull()
  expect(mockItem.mock.calls.map(([p]) => [p.name, p.value])).toEqual([
    ['require_alt_text', true],
    ['large_alt_badge', true],
  ])
  act(() => {
    for (const [p] of mockItem.mock.calls) p.onChange?.(false)
  })
  expect(mockSetRequire).toHaveBeenLastCalledWith(false)
  expect(mockSetBadge).toHaveBeenLastCalledWith(false)
  expect(mockSetHaptics).toHaveBeenCalledTimes(1)
})
