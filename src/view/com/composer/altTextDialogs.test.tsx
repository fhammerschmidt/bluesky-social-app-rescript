import {
  createContext,
  createElement as mockCreateElement,
  type PropsWithChildren,
  type ReactNode,
  useContext as mockUseContext,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  TextInput as MockTextInput,
  View as MockView,
} from 'react-native'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {MAX_ALT_TEXT, MAX_GRAPHEME_LENGTH} from '#/lib/constants'
import {
  createGIFDescription,
  parseAltFromGIFDescription,
} from '#/lib/gifDescription'
import {isIMEComposing} from '#/lib/ime'
import {parseEmbedPlayerFromUrl} from '#/lib/strings/embedPlayer'
import {enforceLen} from '#/lib/strings/helpers'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type ComposerImage} from '#/state/ComposerImageState'
import {type DialogControlProps} from '#/components/Dialog'
import {type Gif} from '#/features/gifPicker/types'
import {AltTextCounterWrapper} from './AltTextCounterWrapper'
import {CharProgress} from './char-progress/CharProgress'
import {GifAltTextDialog, GifAltTextDialogLoaded} from './GifAltText'
import {ImageAltTextDialog} from './photos/ImageAltTextDialog'
const uri = 'https://media.tenor.com/abcAAAAC/f.gif?hh=200&ww=300'
const params = parseEmbedPlayerFromUrl(uri)
if (!params) throw new Error('test gif params')
const media = {
  url: uri,
  dims: [300, 200] as [number, number],
  duration: 1,
  size: 100,
}
const gif: Gif = {
  id: 'gif',
  created: 1,
  hasaudio: false,
  media_formats: {preview: media, gif: media, tinygif: media},
  tags: [],
  title: 'GIF',
  content_description: '',
  itemurl: uri,
  hascaption: false,
  flags: '',
  url: uri,
}
const image: ComposerImage = {
  alt: 'old',
  source: {
    id: 'image',
    path: 'file:///source.jpg',
    width: 100,
    height: 200,
    mime: 'image/jpeg',
  },
  transformed: {
    path: 'file:///transformed.jpg',
    width: 300,
    height: 200,
    mime: 'image/jpeg',
  },
  localRefPath: 'file:///draft',
}
type Resolved = {
  uri: string
  description: string
  thumb?: {source: {path: string}}
}
const mockData = createContext<Resolved | undefined>(undefined)
const mockClose = jest.fn()
const mockOpen = jest.fn()
const mockControl: DialogControlProps = {
  id: 'alt',
  ref: {current: null},
  open: mockOpen,
  close: mockClose,
}
const mockSubmit = jest.fn((_alt: string) => {})
const mockChange = jest.fn((_image: ComposerImage) => {})
const mockResolve = jest.fn((_gif: Gif) => {})
const mockOuter = jest.fn(
  (_props: {
    control: DialogControlProps
    onClose: () => void
    nativeOptions: unknown
    children: ReactNode
  }) => {},
)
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
    value: string
    label: string
    placeholder?: string
    onChangeText: (text: string) => void
    onKeyPress: (event: KeyEvent) => void
  }) => {},
)
const mockImage = jest.fn(
  (_props: {
    style: unknown
    source: {uri: string}
    contentFit: string
    accessible: boolean
    accessibilityIgnoresInvertColors: boolean
    enableLiveTextInteraction: boolean
    autoplay: boolean
  }) => {},
)
const mockEmbed = jest.fn(
  (_props: {
    params: typeof params
    thumb?: string
    altText: string
    isPreferredAltText: boolean
    hideAlt: boolean
    minMobileAspectRatio: number
  }) => {},
)
const mockCircle = jest.fn(
  (_props: {
    size: number
    borderWidth: number
    borderColor: string
    color: string
    progress: number
  }) => {},
)
const mockPie = jest.fn(
  (_props: {
    size: number
    borderWidth: number
    borderColor: string
    color: string
    progress: number
  }) => {},
)
const mockTheme = {
  atoms: {
    text: {color: '#111'},
    text_contrast_medium: {color: '#999'},
    bg_contrast_50: {backgroundColor: '#eee'},
    border_contrast_low: {borderColor: '#bbb'},
  },
  palette: {white: '#fff', negative_500: '#d00', primary_500: '#0af'},
}
let mockWeb = false
jest.mock('#/alf', () => ({atoms: {}, useTheme: () => mockTheme}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/state/queries/resolveLink', () => ({
  useResolveGifQuery: (gif: Gif) => {
    mockResolve(gif)
    return {data: mockUseContext(mockData)}
  },
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  Outer: (props: Parameters<typeof mockOuter>[0]) => {
    mockOuter(props)
    return props.children
  },
  Handle: () => null,
  Close: () => null,
  ScrollableInner: ({children}: PropsWithChildren) => children,
  Input: (props: Parameters<typeof mockInput>[0]) => {
    mockInput(props)
    return mockCreateElement(MockTextInput, {
      value: props.value,
      onChangeText: props.onChangeText,
      placeholder: props.placeholder,
      accessibilityLabel: props.label,
    })
  },
}))
jest.mock('#/components/forms/TextField', () => ({
  Root: ({children}: PropsWithChildren) => children,
  LabelText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    disabled,
    children,
  }: PropsWithChildren<{
    label: string
    onPress: () => void
    disabled?: boolean
  }>) =>
    mockCreateElement(
      MockPressable,
      {accessibilityLabel: label, onPress, disabled},
      children,
    ),
  ButtonText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: PropsWithChildren) =>
    mockCreateElement(MockView, null, children),
}))
jest.mock('#/components/Post/Embed/ExternalEmbed/Gif', () => ({
  GifEmbed: (props: Parameters<typeof mockEmbed>[0]) => {
    mockEmbed(props)
    return mockCreateElement(MockText, null, props.altText)
  },
}))
jest.mock('expo-image', () => ({
  Image: (props: Parameters<typeof mockImage>[0]) => {
    mockImage(props)
    return null
  },
}))
jest.mock('react-native-progress', () => ({
  Circle: (props: Parameters<typeof mockCircle>[0]) => {
    mockCircle(props)
    return mockCreateElement(MockText, null, 'circle')
  },
  Pie: (props: Parameters<typeof mockPie>[0]) => {
    mockPie(props)
    return mockCreateElement(MockText, null, 'pie')
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(child: ReactNode, resolved?: Resolved) {
  return (
    <I18nProvider i18n={i18n}>
      <mockData.Provider value={resolved}>{child}</mockData.Provider>
    </I18nProvider>
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockWeb = false
  i18n.activate('en')
  globalI18n.load({en, de})
  globalI18n.activate('en')
})
const submit = () => act(() => mockOuter.mock.lastCall?.[0].onClose())
function key(nativeEvent: KeyEvent['nativeEvent']) {
  const event = {
    nativeEvent,
    preventDefault: jest.fn(),
    stopPropagation: jest.fn(),
  }
  act(() => mockInput.mock.lastCall?.[0].onKeyPress(event))
  return event
}

test('GIF resolution, vendor fallback, local editing and close reset, web IME and Escape', async () => {
  const result = await renderAsync(
    wrap(<GifAltTextDialog gif={gif} altText="" onSubmit={mockSubmit} />),
  )
  expect(result.toJSON()).toBeNull()
  expect(mockResolve.mock.lastCall?.[0]).toBe(gif)
  await result.rerenderAsync(
    wrap(<GifAltTextDialog gif={gif} altText="" onSubmit={mockSubmit} />, {
      uri: 'invalid',
      description: 'ALT: vendor',
    }),
  )
  expect(result.toJSON()).toBeNull()
  await result.rerenderAsync(
    wrap(<GifAltTextDialog gif={gif} altText="" onSubmit={mockSubmit} />, {
      uri,
      description: 'ALT: vendor',
      thumb: {source: {path: 'file:///thumb'}},
    }),
  )
  expect(mockInput.mock.lastCall?.[0]).toMatchObject({
    value: 'vendor',
    placeholder: 'vendor',
  })
  expect(mockEmbed.mock.lastCall?.[0]).toMatchObject({
    thumb: 'file:///thumb',
    altText: 'vendor',
    isPreferredAltText: true,
    hideAlt: true,
    minMobileAspectRatio: 1,
  })
  expect(mockEmbed.mock.lastCall?.[0].params).toEqual(params)
  submit()
  expect(mockSubmit).toHaveBeenLastCalledWith('vendor')
  const edited = 'x'.repeat(MAX_ALT_TEXT + 10)
  fireEvent.changeText(result.getByLabelText('Alt text'), edited)
  expect(mockInput.mock.lastCall?.[0].value).toBe(edited)
  expect(mockEmbed.mock.lastCall?.[0].altText).toBe(edited)
  expect(
    result.getByText('Alt text will be truncated. Limit: 2,000 characters.'),
  ).toBeTruthy()
  expect(mockPie.mock.lastCall?.[0].progress).toBeCloseTo(10 / MAX_ALT_TEXT)
  fireEvent.press(result.getByLabelText('Save'))
  expect(mockClose).toHaveBeenCalledTimes(1)
  submit()
  expect(mockSubmit).toHaveBeenLastCalledWith(
    enforceLen(edited, MAX_ALT_TEXT, true),
  )
  submit()
  expect(mockSubmit).toHaveBeenLastCalledWith('vendor')
  mockWeb = true
  key({key: 'Escape', isComposing: true})
  key({key: 'Enter', keyCode: 229, ctrlKey: true})
  expect(mockClose).toHaveBeenCalledTimes(1)
  const combo = key({key: 'Enter', ctrlKey: true})
  expect(combo.preventDefault).toHaveBeenCalledTimes(1)
  expect(combo.stopPropagation).toHaveBeenCalledTimes(1)
  key({key: 'Escape'})
  expect(mockClose).toHaveBeenCalledTimes(3)
  mockWeb = false
  key({key: 'Escape', isComposing: true})
  expect(mockClose).toHaveBeenCalledTimes(4)
})

test('image alt editor uses transformed source, raw spread and save-on-close only when edited; web IME and shortcuts', async () => {
  const symbol = Symbol('extra')
  const events: string[] = []
  const withExtras = {
    ...image,
    [symbol]: {id: 1},
    get extension() {
      events.push('extension')
      return {value: 2}
    },
  }
  mockWeb = true
  const result = await renderAsync(
    wrap(
      <ImageAltTextDialog
        control={mockControl}
        image={withExtras}
        onChange={mockChange}
        sourceViewTag={9}
      />,
    ),
  )
  expect(mockImage.mock.lastCall?.[0]).toMatchObject({
    style: {width: '100%', aspectRatio: 1.5, borderRadius: 8},
    source: {uri: 'file:///transformed.jpg'},
    contentFit: 'contain',
    accessible: true,
    accessibilityIgnoresInvertColors: true,
    enableLiveTextInteraction: true,
    autoplay: false,
  })
  expect(mockOuter.mock.lastCall?.[0].nativeOptions).toEqual({
    fullHeight: true,
    sourceViewTag: 9,
  })
  submit()
  expect(mockChange).not.toHaveBeenCalled()
  const edited = 'new 😊'
  fireEvent.changeText(result.getByLabelText('Alt text'), edited)
  expect(mockInput.mock.lastCall?.[0].value).toBe(edited)
  expect(mockCircle.mock.lastCall?.[0].progress).toBe(
    edited.length / MAX_ALT_TEXT,
  )
  key({key: 'Escape'})
  key({key: 'Enter', ctrlKey: true, isComposing: true})
  key({key: 'Enter', metaKey: true, keyCode: 229})
  expect(mockClose).not.toHaveBeenCalled()
  const combo = key({key: 'Enter', metaKey: true})
  expect(combo.preventDefault).toHaveBeenCalledTimes(1)
  expect(combo.stopPropagation).toHaveBeenCalledTimes(1)
  expect(mockClose).toHaveBeenCalledTimes(1)
  submit()
  const next = mockChange.mock.lastCall?.[0]
  expect(next?.alt).toBe(edited)
  expect(next?.source).toBe(image.source)
  expect(Reflect.get(next!, symbol)).toBe(withExtras[symbol])
  expect(Reflect.get(next!, 'extension')).toEqual({value: 2})
  expect(events).toEqual(['extension'])
  submit()
  expect(mockChange).toHaveBeenCalledTimes(1)
  mockWeb = false
  key({key: 'Enter', ctrlKey: true})
  expect(mockClose).toHaveBeenCalledTimes(1)
})

test('counter preserves UTF-16 counts, progress thresholds, nullish sizes and exact text helpers', async () => {
  const result = await renderAsync(
    wrap(<CharProgress count={10} max={0} size={0} />),
  )
  expect(mockCircle.mock.lastCall?.[0]).toMatchObject({
    size: 0,
    borderWidth: 1,
    borderColor: '#bbb',
    color: '#0af',
    progress: 10 / MAX_GRAPHEME_LENGTH,
  })
  expect(result.getByText(String(MAX_GRAPHEME_LENGTH - 10))).toBeTruthy()
  await result.rerenderAsync(wrap(<CharProgress count={100} max={20} />))
  expect(mockPie.mock.lastCall?.[0]).toEqual({
    size: 30,
    borderWidth: 4,
    borderColor: '#e60000',
    color: '#e60000',
    progress: 1,
  })
  expect(result.getByText('-80')).toBeTruthy()
  await result.rerenderAsync(wrap(<CharProgress count={-1} max={10} />))
  expect(mockCircle.mock.lastCall?.[0].progress).toBe(-0.1)
  await result.rerenderAsync(
    wrap(
      <AltTextCounterWrapper altText="😊">
        <MockText>child</MockText>
      </AltTextCounterWrapper>,
    ),
  )
  expect(mockCircle.mock.lastCall?.[0]).toMatchObject({
    size: 26,
    progress: 2 / MAX_ALT_TEXT,
  })
  expect(createGIFDescription('vendor', '  user  ')).toBe('Alt: user')
  expect(createGIFDescription('vendor', '\u00A0')).toBe('ALT: vendor')
  expect(parseAltFromGIFDescription('Alt: Alt: content')).toEqual({
    isPreferred: true,
    alt: 'Alt: content',
  })
  expect(parseAltFromGIFDescription('ALT: ALT: vendor')).toEqual({
    isPreferred: false,
    alt: 'ALT: vendor',
  })
  expect(parseAltFromGIFDescription('untagged')).toEqual({
    isPreferred: false,
    alt: 'untagged',
  })
  const order: string[] = []
  const event = new Proxy(
    {isComposing: false, keyCode: 229},
    {
      has(target, key) {
        order.push(`has:${String(key)}`)
        return Reflect.has(target, key)
      },
      get(target, key) {
        order.push(`get:${String(key)}`)
        return Reflect.get(target, key)
      },
    },
  )
  expect(isIMEComposing(event)).toBe(true)
  expect(order).toEqual([
    'has:isComposing',
    'get:isComposing',
    'has:keyCode',
    'get:keyCode',
  ])
})

test('loaded GIF accepts explicit alt on close and renders original German warning', async () => {
  const result = await renderAsync(
    wrap(
      <GifAltTextDialogLoaded
        vendorAltText="vendor"
        altText="preferred"
        onSubmit={mockSubmit}
        params={params}
        thumb={undefined}
      />,
    ),
  )
  expect(mockInput.mock.lastCall?.[0].value).toBe('preferred')
  submit()
  expect(mockSubmit).toHaveBeenLastCalledWith('preferred')
  fireEvent.changeText(
    result.getByLabelText('Alt text'),
    'x'.repeat(MAX_ALT_TEXT + 1),
  )
  act(() => {
    i18n.activate('de')
    globalI18n.activate('de')
  })
  expect(
    result.queryByText('Alt text will be truncated. Limit: 2,000 characters.'),
  ).toBeNull()
  submit()
  expect(mockSubmit.mock.lastCall?.[0]).toBe(
    enforceLen('x'.repeat(MAX_ALT_TEXT + 1), MAX_ALT_TEXT, true),
  )
})
