import {
  createElement as mockCreateElement,
  type PropsWithChildren,
  useEffect,
  useState,
} from 'react'
import {
  Keyboard,
  Pressable as MockPressable,
  Text as MockText,
  TextInput as MockTextInput,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {MAX_ALT_TEXT} from '#/lib/constants'
import {LANGUAGES} from '#/locale/languages'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {SubtitleDialogBtn} from './SubtitleDialog'
import {SubtitleFilePicker} from './SubtitleFilePicker'

// The native test renderer can inspect web host nodes; its public TS type omits them.
const inputTag = 'input' as unknown as React.ComponentType<unknown>
const selectTag = 'select' as unknown as React.ComponentType<unknown>
const optionTag = 'option' as unknown as React.ComponentType<unknown>
const one = new File(['WEBVTT'], 'one.vtt', {type: 'text/vtt'})
const two = new File(['WEBVTT'], 'two.vtt', {type: ''})
const bad = new File(['bad'], 'bad.txt', {type: 'text/plain'})
const mockEvents: string[] = []
const mockSave = jest.fn((alt: string) => {
  mockEvents.push(`save:${alt}`)
})
const mockClose = jest.fn(() => {
  mockEvents.push('close')
})
const mockOpen = jest.fn(() => {
  mockEvents.push('open')
})
const mockTrack = jest.fn((_tracks: Track[]) => {})
const mockSelect = jest.fn((_file: File) => {})
const mockLog = jest.fn()
const mockToast = jest.fn()
let mockWeb = false
let mockPrimary = 'en'
const mockControl = {open: mockOpen, close: mockClose}
const mockOuter = jest.fn((_props: {nativeOptions: object}) => {})
type KeyEvent = {
  nativeEvent: {
    key: string
    isComposing?: boolean
    keyCode?: number
    ctrlKey?: boolean
    metaKey?: boolean
  }
  preventDefault: () => void
  stopPropagation: () => void
}
const mockInput = jest.fn(
  (_props: {
    label: string
    value: string
    onChangeText: (text: string) => void
    onKeyPress: (event: KeyEvent) => void
    maxLength: number
    numberOfLines: number
  }) => {},
)
const mockInvalid = jest.fn((_v: boolean) => {})
const mockTheme = {
  atoms: {
    text: {color: 'black'},
    text_contrast_medium: {color: 'gray'},
    border_contrast_medium: {borderColor: 'gray'},
    bg_contrast_25: {backgroundColor: 'white'},
  },
  palette: {negative_500: 'red'},
}
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/alf', () => ({
  atoms: {
    gap_md: {gap: 12},
    flex_row: {flexDirection: 'row'},
    justify_end: {justifyContent: 'flex-end'},
  },
  useTheme: () => mockTheme,
  web: (styles: unknown) => (mockWeb ? styles : undefined),
}))
jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useLanguagePrefs: () => ({primaryLanguage: mockPrimary}),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  useDialogContext: () => mockControl,
  Outer: (props: PropsWithChildren<{nativeOptions: object}>) => {
    mockOuter(props)
    return props.children
  },
  Handle: () => null,
  Close: () => null,
  ScrollableInner: ({children}: PropsWithChildren) => children,
  Input: (props: Parameters<typeof mockInput>[0]) => {
    mockInput(props)
    return mockCreateElement(MockTextInput, {
      accessibilityLabel: props.label,
      value: props.value,
      onChangeText: props.onChangeText,
    })
  },
}))
jest.mock('#/components/forms/TextField', () => ({
  Root: ({children, isInvalid}: PropsWithChildren<{isInvalid: boolean}>) => {
    mockInvalid(isInvalid)
    return children
  },
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    disabled,
    children,
  }: PropsWithChildren<{
    label: string
    disabled?: boolean
    onPress: () => void
  }>) =>
    mockCreateElement(
      MockPressable,
      {
        accessibilityLabel: label,
        accessibilityRole: 'button',
        onPress,
        disabled,
      },
      children,
    ),
  ButtonIcon: () => null,
  ButtonText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/icons/SvgIconWarning', () => ({
  Warning_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPageText', () => ({
  PageText_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockLog(...args)},
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
// Exercise the real web file picker even under the iOS test renderer; its native
// variant is tested separately and the actual bundler resolution is checked separately.
jest.mock('./SubtitleFilePicker', () =>
  jest.requireActual('./SubtitleFilePicker.web.res.js'),
)

const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(children: React.ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
type Track = {lang: string; file: File}
function Dialog({initial = []}: {initial?: Track[]}) {
  const [captions, setCaptions] = useState(initial)
  useEffect(() => {
    mockTrack(captions)
  }, [captions])
  return (
    <SubtitleDialogBtn
      defaultAltText="original"
      captions={captions}
      setCaptions={setCaptions}
      saveAltText={mockSave}
    />
  )
}
beforeEach(() => {
  const report = console.error.bind(console)
  jest.spyOn(console, 'error').mockImplementation((...args: unknown[]) => {
    if (
      typeof args[0] === 'string' &&
      args[0].startsWith('Encountered two children with the same key')
    )
      return
    report(...args)
  })
  jest.clearAllMocks()
  mockEvents.length = 0
  mockWeb = false
  mockPrimary = 'en'
  i18n.activate('en')
})
afterEach(() => {
  jest.restoreAllMocks()
})
function key(nativeEvent: KeyEvent['nativeEvent']) {
  const event = {
    nativeEvent,
    preventDefault: jest.fn(),
    stopPropagation: jest.fn(),
  }
  act(() => mockInput.mock.lastCall?.[0].onKeyPress(event))
  return event
}

it('keeps native keyboard dismissal, alt text and close ordering, and excludes captions', async () => {
  const visible = jest.spyOn(Keyboard, 'isVisible').mockReturnValue(true)
  const dismiss = jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {
    mockEvents.push('dismiss')
  })
  const r = await renderAsync(wrap(<Dialog />))
  expect(
    r.UNSAFE_getAllByType(MockView).map(view => view.props.style),
  ).not.toContainEqual({BS_PRIVATE_NESTED_SOME_NONE: 0})
  fireEvent.press(r.getByRole('button', {name: 'Alt text'}))
  expect(visible).toHaveBeenCalled()
  expect(dismiss).toHaveBeenCalled()
  expect(mockEvents).toEqual(['dismiss', 'open'])
  expect(mockOuter.mock.lastCall?.[0].nativeOptions).toEqual({
    preventExpansion: true,
  })
  expect(mockInput.mock.lastCall?.[0]).toMatchObject({
    value: 'original',
    maxLength: MAX_ALT_TEXT * 10,
    numberOfLines: 3,
  })
  expect(r.UNSAFE_queryByType(inputTag)).toBeNull()
  const field = r.UNSAFE_getByType(MockTextInput)
  fireEvent.changeText(field, 'new')
  key({key: 'Enter', ctrlKey: true})
  expect(mockEvents).toEqual(['dismiss', 'open'])
  fireEvent.press(r.getByLabelText('Done'))
  expect(mockEvents).toEqual(['dismiss', 'open', 'save:new', 'close'])
  key({key: 'Escape'})
  expect(mockEvents).toEqual(['dismiss', 'open', 'save:new', 'close', 'close'])
})

it('preserves web IME/shortcut semantics, grapheme validation, and raw caption selection/update/removal', async () => {
  mockWeb = true
  const r = await renderAsync(wrap(<Dialog />))
  expect(
    r.UNSAFE_getAllByType(MockView).map(view => view.props.style),
  ).toContainEqual([{flexDirection: 'row'}, {justifyContent: 'flex-end'}])
  const input = r.getByLabelText('Alt text')
  fireEvent.changeText(input, 'new')
  const composing = key({key: 'Enter', ctrlKey: true, isComposing: true})
  expect(composing.preventDefault).not.toHaveBeenCalled()
  expect(mockSave).not.toHaveBeenCalled()
  const valid = key({key: 'Enter', metaKey: true})
  expect(valid.preventDefault).toHaveBeenCalled()
  expect(valid.stopPropagation).toHaveBeenCalled()
  expect(mockEvents).toEqual(['save:new', 'close'])
  mockEvents.length = 0
  fireEvent.changeText(input, '😀'.repeat(MAX_ALT_TEXT + 1))
  expect(mockInvalid).toHaveBeenLastCalledWith(true)
  const invalid = key({key: 'Enter', ctrlKey: true})
  expect(invalid.preventDefault).toHaveBeenCalled()
  expect(mockEvents).toEqual([])
  expect(
    r.getByText('Alt text must be less than 2,000 characters.'),
  ).toBeTruthy()
  key({key: 'Escape', isComposing: true})
  expect(mockEvents).toEqual([])
  key({key: 'Escape'})
  expect(mockEvents).toEqual(['close'])
  const fileInput = r.UNSAFE_getByType(inputTag)
  expect(fileInput.props).toMatchObject({
    type: 'file',
    accept: '.vtt',
    disabled: false,
    'aria-disabled': false,
  })
  fireEvent(fileInput, 'change', {target: {files: [one]}})
  expect(r.getByText(one.name)).toBeTruthy()
  expect(mockTrack.mock.lastCall?.[0][0].file).toBe(one)
  expect(r.UNSAFE_getByType(inputTag).props.disabled).toBe(true)
  const select = r.UNSAFE_getByType(selectTag)
  expect(select.props.value).toBe('en')
  fireEvent(select, 'change', {target: {value: 'fr'}})
  expect(r.UNSAFE_getByType(selectTag).props.value).toBe('fr')
  expect(r.UNSAFE_getByType(selectTag).props.style).toEqual({
    maxWidth: 200,
    flex: 1,
  })
  fireEvent.press(r.getByLabelText('Remove caption file'))
  expect(r.UNSAFE_queryByType(selectTag)).toBeNull()
  expect(r.UNSAFE_getByType(inputTag).props.disabled).toBe(false)
  fireEvent(r.UNSAFE_getByType(inputTag), 'change', {target: {files: [two]}})
  expect(r.getByText(two.name)).toBeTruthy()
  expect(mockTrack.mock.lastCall?.[0][0].file).toBe(two)
})

it('keeps file object identity, first-file selection, MIME fallback, and native-only error', async () => {
  mockWeb = true
  const click = jest.fn()
  const r = await renderAsync(
    wrap(<SubtitleFilePicker onSelectFile={mockSelect} />),
    {createNodeMock: el => (el.type === 'input' ? {click} : null)},
  )
  fireEvent.press(r.getByLabelText('Select caption file (.vtt)'))
  expect(click).toHaveBeenCalledTimes(1)
  const input = r.UNSAFE_getByType(inputTag)
  fireEvent(input, 'change', {target: {files: null}})
  fireEvent(input, 'change', {target: {files: []}})
  expect(mockSelect).not.toHaveBeenCalled()
  fireEvent(input, 'change', {target: {files: [one, two]}})
  expect(mockSelect.mock.lastCall?.[0]).toBe(one)
  fireEvent(input, 'change', {target: {files: [two]}})
  expect(mockSelect.mock.lastCall?.[0]).toBe(two)
  fireEvent(input, 'change', {target: {files: [bad]}})
  expect(mockSelect).toHaveBeenCalledTimes(2)
  expect(mockLog).toHaveBeenLastCalledWith('Invalid subtitle file type', {
    safeMessage: 'File: bad.txt (text/plain)',
  })
  expect(mockToast).toHaveBeenLastCalledWith(
    'Only WebVTT (.vtt) files are supported',
  )
  const {SubtitleFilePicker: NativePicker} = jest.requireActual<{
    SubtitleFilePicker: (props: {onSelectFile: (file: File) => void}) => never
  }>('./SubtitleFilePicker.native.res.js')
  expect(() => NativePicker({onSelectFile: mockSelect})).toThrow(
    'SubtitleFilePicker is a web-only component',
  )
})

it('keeps missing language warnings, filtering and the fallback code3', async () => {
  mockWeb = true
  const r = await renderAsync(
    wrap(
      <Dialog
        initial={[
          {lang: 'en', file: one},
          {lang: '', file: two},
        ]}
      />,
    ),
  )
  expect(
    r.getByText('Ensure you have selected a language for each caption file.'),
  ).toBeTruthy()
  expect(r.UNSAFE_getByType(inputTag).props.disabled).toBe(true)
  const selects = r.UNSAFE_getAllByType(selectTag)
  expect(selects[0].props.value).toBe('en')
  expect(selects[1].props.value).toBe('')
  const fallback = LANGUAGES.find(l => !l.code2)
  if (!fallback) throw new Error('test language')
  const options = r.UNSAFE_getAllByType(optionTag)
  expect(options.some(x => x.props.value === fallback.code3)).toBe(true)
  fireEvent(selects[1], 'change', {target: {value: fallback.code3}})
  expect(r.UNSAFE_getAllByType(selectTag)[1].props.value).toBe(fallback.code3)
  expect(
    r.queryByText('Ensure you have selected a language for each caption file.'),
  ).toBeNull()
  await r.unmountAsync()
  act(() => i18n.activate('de'))
  const localized = await renderAsync(wrap(<Dialog />))
  fireEvent.changeText(
    localized.UNSAFE_getByType(MockTextInput),
    'x'.repeat(MAX_ALT_TEXT + 1),
  )
  expect(
    localized.getByText(
      'Der Alt-Text muss weniger als 2.000 Zeichen enthalten.',
    ),
  ).toBeTruthy()
})
