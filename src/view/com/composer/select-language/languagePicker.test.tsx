import {
  createContext,
  createElement as mockCreateElement,
  type PropsWithChildren,
  useContext as mockUseContext,
  useRef as mockUseRef,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  TextInput as MockInput,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {type Language, LANGUAGES, LANGUAGES_MAP_CODE2} from '#/locale/languages'
import {codeToLanguageName, languageName} from '#/locale/localeHelpers'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type fromPostLanguages} from '#/state/preferences/LanguagePreferences'
import {type DialogControlProps} from '#/components/Dialog'
import {
  DialogInner,
  LanguageSelectDialog,
} from '#/components/dialogs/LanguageSelectDialog'
import {PostLanguageSelect} from './PostLanguageSelect'

type Prefs = {
  primaryLanguage: string
  appLanguage: string
  postLanguageHistory: string[]
}
const mockPrefs = createContext<Prefs>({
  primaryLanguage: 'en',
  appLanguage: 'en',
  postLanguageHistory: [],
})
let mockNative = true
const mockEvents: string[] = []
const mockOpen = jest.fn((_event?: unknown) => {
  mockEvents.push('open')
})
const mockClose = jest.fn((_cb?: () => void) => {
  mockEvents.push('close')
})
const mockControl: DialogControlProps = {
  id: 'language',
  ref: {current: null},
  open: mockOpen,
  close: mockClose,
}
const mockMetric = jest.fn((_name: string, _data: unknown) => {
  mockEvents.push('metric')
})
const mockSelect = jest.fn((_language: string) => {})
const mockSelectMany = jest.fn((_languages: string[]) => {})
const mockGroup = jest.fn(
  (_p: {
    values: string[]
    onChange: (v: string[]) => void
    type: string
    maxSelections?: number
    label: string
  }) => {},
)
type Row = {type: 'header'; label: string} | {type: 'item'; lang: Language}
const mockList = jest.fn(
  (_p: {
    data: Row[]
    ListHeaderComponent: React.ReactNode
    renderItem: ({item, index}: {item: Row; index: number}) => React.ReactNode
    footer: React.ReactNode
    scrollIndicatorInsets: {top: number; bottom: number}
    contentContainerStyle: unknown
    style: unknown
    stickyHeaderIndices: number[]
  }) => {},
)
const mockError = jest.fn(
  (_p: {renderError: (error: unknown) => React.ReactNode}) => {},
)
const mockErrorScreen = jest.fn(
  (_p: {title: string; message: string; details?: string}) => {},
)
const mockOuter = jest.fn(
  (_p: {
    control: DialogControlProps
    nativeOptions: {fullHeight: boolean}
  }) => {},
)
const mockButton = jest.fn(
  (_p: {
    label: string
    onPress: (e: unknown) => void
    testID?: string
    style?: unknown
    size?: string
    diagnosticToken?: unknown
    children?:
      | React.ReactNode
      | ((interaction: {
          pressed: boolean
          hovered: boolean
          focused: boolean
        }) => React.ReactNode)
  }) => {},
)
const mockMenuRoot = jest.fn()
const mockMenuItems = jest.fn((_p: {label: string; onPress: () => void}) => {})
const mockRadio = jest.fn((_p: {selected: boolean}) => {})
const mockInput = jest.fn(
  (_p: {
    label: string
    value: string
    onChangeText: (v: string) => void
    onClearText: () => void
    maxLength: number
  }) => {},
)
const mockTriggerToken = {marker: 'raw token'}
const mockTriggerStyle = {marginRight: 99}
const mockTrigger = jest.fn(function (this: unknown, _e: unknown) {
  mockEvents.push('trigger')
  return this
})
const mockTriggerProps = {
  label: 'Raw trigger label',
  testID: 'menu-language',
  size: 'tiny',
  style: mockTriggerStyle,
  diagnosticToken: mockTriggerToken,
  onPress: mockTrigger,
}
const mockQuad = () => 0
const mockEasing = () => 1
const mockInOut = jest.fn((_fn: () => number) => mockEasing)
const mockTiming = jest.fn(
  (value: number, config: {duration: number; easing: () => number}) => ({
    value,
    config,
  }),
)
const mockSequence = jest.fn((...parts: unknown[]) => ({parts}))
const mockPulseWrite = jest.fn((_v: unknown) => {})
const mockTheme = {
  atoms: {
    text: {color: 'black'},
    text_contrast_medium: {color: 'gray'},
    text_contrast_low: {color: 'silver'},
    bg: {backgroundColor: 'white'},
    bg_contrast_50: {backgroundColor: 'lightgray'},
    border_contrast_low: {borderColor: 'silver'},
  },
  palette: {primary_300: 'pink', primary_500: 'red'},
}
const mockInteraction = {pressed: false, hovered: false, focused: false}

jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_WEB() {
    return !mockNative
  },
}))
jest.mock('#/alf', () => ({
  atoms: {},
  tokens: {space: {xl: 24}},
  useTheme: () => mockTheme,
  web: (s: unknown) => (mockNative ? undefined : s),
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (name: string, data: unknown) => mockMetric(name, data),
  }),
}))
jest.mock('#/state/persisted/PersistedStore', () => ({
  defaults: {
    languagePrefs: {
      primaryLanguage: 'en',
      appLanguage: 'en',
      postLanguageHistory: [],
    },
  },
}))
jest.mock('#/state/preferences/LanguagePreferences', () => ({
  useLanguagePrefs: () => mockUseContext(mockPrefs),
  fromPostLanguages: jest.requireActual<{
    fromPostLanguages: typeof fromPostLanguages
  }>('#/state/preferences/LanguagePreferences').fromPostLanguages,
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  useDialogContext: () => mockControl,
  Outer: (p: PropsWithChildren<Parameters<typeof mockOuter>[0]>) => {
    mockOuter(p)
    return p.children
  },
  Handle: () => null,
  Close: () => null,
  ScrollableInner: ({children}: PropsWithChildren) => children,
  InnerFlatList: (p: Parameters<typeof mockList>[0]) => {
    mockList(p)
    return mockCreateElement(
      MockView,
      null,
      p.ListHeaderComponent,
      p.data.slice(0, 8).map((item, index) => p.renderItem({item, index})),
      p.footer,
    )
  },
  FlatListFooter: ({
    children,
    onLayout,
  }: PropsWithChildren<{onLayout: (event: unknown) => void}>) =>
    mockCreateElement(MockView, {testID: 'languageFooter', onLayout}, children),
}))
jest.mock('#/view/com/util/ErrorBoundary', () => ({
  ErrorBoundary: (p: PropsWithChildren<Parameters<typeof mockError>[0]>) => {
    mockError(p)
    return p.children
  },
}))
jest.mock('#/view/com/util/error/LegacyErrorScreen', () => {
  const mockComponentAlias = (p: Parameters<typeof mockErrorScreen>[0]) => {
    'use no memo'
    mockErrorScreen(p)
    return mockCreateElement(MockText, null, p.details)
  }
  return {ErrorScreen: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/components/forms/SearchInput', () => ({
  SearchInput: (p: Parameters<typeof mockInput>[0]) => {
    mockInput(p)
    return mockCreateElement(MockInput, {
      accessibilityLabel: p.label,
      value: p.value,
      onChangeText: p.onChangeText,
    })
  },
}))
jest.mock('#/components/forms/Toggle', () => ({
  Group: (p: PropsWithChildren<Parameters<typeof mockGroup>[0]>) => {
    mockGroup(p)
    return p.children
  },
  Item: ({children, name}: PropsWithChildren<{name: string}>) =>
    mockCreateElement(MockView, {testID: 'language-' + name}, children),
  LabelText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
  Checkbox: () => null,
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Button', () => ({
  Button: (p: Parameters<typeof mockButton>[0]) => {
    mockButton(p)
    return mockCreateElement(
      MockPressable,
      {accessibilityLabel: p.label, testID: p.testID, onPress: p.onPress},
      typeof p.children === 'function'
        ? p.children(mockInteraction)
        : p.children,
    )
  },
  ButtonIcon: () => null,
  ButtonText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/Menu', () => ({
  Root: ({children}: PropsWithChildren) => {
    mockMenuRoot()
    return children
  },
  Trigger: ({
    children,
  }: {
    children: (p: {props: typeof mockTriggerProps}) => React.ReactNode
  }) => children({props: mockTriggerProps}),
  Outer: ({children}: PropsWithChildren) => children,
  Group: ({children}: PropsWithChildren) => children,
  Divider: () => null,
  Item: (p: PropsWithChildren<Parameters<typeof mockMenuItems>[0]>) => {
    mockMenuItems(p)
    return mockCreateElement(
      MockPressable,
      {accessibilityLabel: p.label, onPress: p.onPress},
      p.children,
    )
  },
  ItemText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
  ItemRadio: (p: Parameters<typeof mockRadio>[0]) => {
    mockRadio(p)
    return null
  },
  ItemIcon: () => null,
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {View: MockView},
  Easing: {quad: mockQuad, inOut: (fn: () => number) => mockInOut(fn)},
  useSharedValue: (initial: unknown) => {
    const ref = mockUseRef<{value: unknown} | null>(null)
    if (!ref.current) {
      let value = initial
      ref.current = {
        get value() {
          return value
        },
        set value(next) {
          value = next
          mockPulseWrite(next)
        },
      }
    }
    return ref.current
  },
  useAnimatedStyle: (callback: () => unknown) => callback(),
  withTiming: (value: number, config: Parameters<typeof mockTiming>[1]) =>
    mockTiming(value, config),
  withSequence: (...parts: unknown[]) => mockSequence(...parts),
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const single: Prefs = {
  primaryLanguage: 'en',
  appLanguage: 'en',
  postLanguageHistory: ['en', 'en'],
}
const multiple: Prefs = {
  primaryLanguage: 'en',
  appLanguage: 'en',
  postLanguageHistory: ['fr', 'de,en', 'fr', 'en'],
}
function wrap(children: React.ReactNode, prefs: Prefs = single) {
  return (
    <I18nProvider i18n={i18n}>
      <mockPrefs.Provider value={prefs}>{children}</mockPrefs.Provider>
    </I18nProvider>
  )
}
function picker(
  extra: Partial<React.ComponentProps<typeof PostLanguageSelect>> = {},
) {
  return <PostLanguageSelect onSelectLanguage={mockSelect} {...extra} />
}
function inner(extra: Partial<React.ComponentProps<typeof DialogInner>> = {}) {
  return <DialogInner onSelectLanguages={mockSelectMany} {...extra} />
}
function group() {
  const p = mockGroup.mock.lastCall?.[0]
  if (!p) throw new Error('test group')
  return p
}
function list() {
  const p = mockList.mock.lastCall?.[0]
  if (!p) throw new Error('test list')
  return p
}
function ids() {
  return list().data.map(row =>
    row.type === 'header' ? row.label : row.lang.code2,
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockNative = true
  mockEvents.length = 0
  i18n.activate('en')
})
afterEach(() => jest.restoreAllMocks())

it('keeps single-history open and close, direct current choice and fallback to primary language', async () => {
  const r = await renderAsync(wrap(picker()))
  expect(mockMenuRoot).not.toHaveBeenCalled()
  expect(group()).toMatchObject({
    values: ['en'],
    type: 'checkbox',
    maxSelections: 3,
  })
  expect(r.getByText('Choose post languages')).toBeTruthy()
  expect(r.getByText('Select up to 3 languages used in this post')).toBeTruthy()
  fireEvent.press(r.getByTestId('selectLangBtn'))
  expect(mockEvents).toEqual(['open', 'metric'])
  expect(mockMetric).toHaveBeenLastCalledWith(
    'composer:language:langSelectorPressed',
    {wasNudged: false},
  )
  act(() => group().onChange(['de', 'en']))
  fireEvent.press(r.getByLabelText('Close dialog'))
  expect(mockSelect).not.toHaveBeenCalled()
  let close = mockClose.mock.lastCall?.[0]
  if (!close) throw new Error('test deferred close')
  act(() => close?.())
  expect(mockSelect).toHaveBeenLastCalledWith('de,en')
  act(() => group().onChange([]))
  fireEvent.press(r.getByLabelText('Close dialog'))
  close = mockClose.mock.lastCall?.[0]
  if (!close) throw new Error('test fallback')
  act(() => close?.())
  expect(mockSelect).toHaveBeenLastCalledWith('en')
})

it('preserves actual history ordering, radio selection and open trigger props/receiver and callback order', async () => {
  const current = ['de', 'en']
  const r = await renderAsync(
    wrap(picker({currentLanguages: current}), multiple),
  )
  expect(mockMenuRoot).toHaveBeenCalled()
  expect(mockMenuItems.mock.calls.slice(0, 4).map(([v]) => v.label)).toEqual([
    'Select French',
    'Select German + English',
    'Select English',
    'More languages...',
  ])
  expect(mockRadio.mock.calls.slice(0, 3).map(([v]) => v.selected)).toEqual([
    false,
    true,
    false,
  ])
  const raw = mockButton.mock.calls.find(
    ([v]) => v.testID === 'menu-language',
  )?.[0]
  if (!raw) throw new Error('test trigger props')
  expect(raw).toMatchObject({label: 'Raw trigger label', size: 'tiny'})
  expect(raw.style).toBe(mockTriggerStyle)
  expect(raw.diagnosticToken).toBe(mockTriggerToken)
  const event = {nativeEvent: {tag: 22}}
  act(() => raw.onPress(event))
  expect(mockTrigger.mock.lastCall?.[0]).toBe(event)
  expect(mockEvents.slice(-2)).toEqual(['trigger', 'metric'])
  expect(mockTrigger.mock.contexts.at(-1)).toMatchObject({
    diagnosticToken: mockTriggerToken,
  })
  expect(mockTrigger.mock.contexts.at(-1)).not.toBe(mockTriggerProps)
  fireEvent.press(r.getByLabelText('Select French'))
  expect(mockSelect).toHaveBeenLastCalledWith('fr')
  fireEvent.press(r.getByLabelText('More languages...'))
  expect(mockOpen).toHaveBeenCalled()
})

it('keeps initial zero ignored, exact double pulse and repeated nudge restart', async () => {
  const r = await renderAsync(wrap(picker({nudgeAt: 0})))
  expect(mockSequence).not.toHaveBeenCalled()
  expect(mockPulseWrite).not.toHaveBeenCalled()
  await r.rerenderAsync(wrap(picker({nudgeAt: 101})))
  expect(mockInOut).toHaveBeenCalledWith(mockQuad)
  expect(mockTiming.mock.calls).toEqual([
    [1, {duration: 300, easing: mockEasing}],
    [0, {duration: 500, easing: mockEasing}],
    [1, {duration: 300, easing: mockEasing}],
    [0, {duration: 500, easing: mockEasing}],
  ])
  expect(mockSequence.mock.lastCall).toEqual(
    mockTiming.mock.results.map(v => v.value),
  )
  expect(mockPulseWrite.mock.lastCall?.[0]).toBe(
    mockSequence.mock.results[0].value,
  )
  await r.rerenderAsync(wrap(picker({nudgeAt: 101})))
  expect(mockSequence).toHaveBeenCalledTimes(1)
  await r.rerenderAsync(wrap(picker({nudgeAt: 202})))
  expect(mockSequence).toHaveBeenCalledTimes(2)
  fireEvent.press(r.getByTestId('selectLangBtn'))
  expect(mockMetric).toHaveBeenLastCalledWith(
    'composer:language:langSelectorPressed',
    {wasNudged: true},
  )
})

it('retains checked/recents ordering using actual language data, search and deferred close with raw array identity', async () => {
  const prefs: Prefs = {
    primaryLanguage: 'en',
    appLanguage: 'en',
    postLanguageHistory: ['fr', 'en', 'invalid', 'de', 'es', 'it'],
  }
  const selected = ['de']
  const r = await renderAsync(
    wrap(inner({currentLanguages: selected, maxLanguages: 2}), prefs),
  )
  expect(ids().slice(0, 6)).toEqual([
    'Recently used',
    'de',
    'fr',
    'en',
    'es',
    'All languages',
  ])
  expect(group().values).toBe(selected)
  expect(group().maxSelections).toBe(2)
  const first = list().data[1]
  expect(first.type === 'item' && first.lang).toBe(LANGUAGES_MAP_CODE2.de)
  const all = list()
    .data.slice(6)
    .filter((row): row is Extract<Row, {type: 'item'}> => row.type === 'item')
    .map(row => row.lang)
  const expected = Object.values(
    Object.fromEntries(
      LANGUAGES.filter(lang => !!lang.code2).map(lang => [lang.code2, lang]),
    ),
  ).filter(lang => !['de', 'fr', 'en', 'invalid', 'es'].includes(lang.code2))
  expect(all).toEqual(expected)
  expect(mockInput.mock.lastCall?.[0].maxLength).toBe(50)
  fireEvent.changeText(r.getByLabelText('Search languages'), 'Japanese')
  expect(ids()).toEqual(['Recently used', 'de', 'All languages', 'ja'])
  const next = ['de', 'ja']
  act(() => group().onChange(next))
  expect(ids()).toEqual(['Recently used', 'de', 'ja'])
  act(() => mockInput.mock.lastCall?.[0].onClearText())
  expect(ids()).toContain('All languages')
  const header = r
    .UNSAFE_getAllByType(MockView)
    .find(
      v =>
        typeof v.props.onLayout === 'function' &&
        v.props.testID !== 'languageFooter',
    )
  if (!header) throw new Error('test header layout')
  fireEvent(header, 'layout', {nativeEvent: {layout: {height: 37}}})
  fireEvent(r.getByTestId('languageFooter'), 'layout', {
    nativeEvent: {layout: {height: 21}},
  })
  expect(list().scrollIndicatorInsets).toEqual({top: 37, bottom: 21})
  expect(JSON.stringify(list().contentContainerStyle)).toContain(
    '"paddingBottom":45',
  )
  fireEvent.press(r.getByLabelText('Close dialog'))
  expect(mockSelectMany).not.toHaveBeenCalled()
  const done = mockClose.mock.lastCall?.[0]
  if (!done) throw new Error('test close')
  act(() => done())
  expect(mockSelectMany.mock.lastCall?.[0]).toBe(next)
})

it('keeps web close, nullish title fallback and actual localized language names and error string conversion', async () => {
  mockNative = false
  i18n.activate('de')
  const prefs: Prefs = {
    primaryLanguage: 'de',
    appLanguage: 'de',
    postLanguageHistory: [],
  }
  const r = await renderAsync(
    wrap(
      <LanguageSelectDialog
        control={mockControl}
        titleText={null}
        onSelectLanguages={mockSelectMany}
      />,
      prefs,
    ),
  )
  expect(mockOuter.mock.lastCall?.[0]).toMatchObject({
    control: mockControl,
    nativeOptions: {fullHeight: true},
  })
  expect(r.getByText('Sprachen auswählen')).toBeTruthy()
  expect(r.getByText(languageName(LANGUAGES_MAP_CODE2.de, 'de'))).toBeTruthy()
  expect(codeToLanguageName('de', 'de')).toBeTruthy()
  expect(list().style).toEqual([false, {paddingBottom: 120}])
  const renderError = mockError.mock.lastCall?.[0].renderError
  if (!renderError) throw new Error('test error boundary')
  const error = {toString: () => 'raw error label'}
  await renderAsync(wrap(renderError(error), prefs))
  expect(mockErrorScreen.mock.lastCall?.[0].details).toBe('raw error label')
})
