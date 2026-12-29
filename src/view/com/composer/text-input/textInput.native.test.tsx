import {createRef, type ReactNode} from 'react'
import {TextInput as HostInput, View} from 'react-native'
import {RichText} from '@bsky/sdk/richtext'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {TextInput} from './TextInput'
import {type TextInputProps, type TextInputRef} from './TextInput.types'

type Data = Record<PropertyKey, unknown>
const mockPaste = jest.fn(
  (_props: {onPaste: (payload: unknown) => void; children: ReactNode}) => {},
)
const mockAutocomplete = jest.fn(
  (_props: {prefix: string; onSelect: (item: string) => void}) => {},
)
const mockDownload = jest.fn(
  (_opts: unknown): Promise<{path: string} | undefined> =>
    Promise.resolve({path: 'resized.jpg'}),
)
const mockNormalizedStyle = jest.fn(
  (): {fontVariant?: string | string[] | null; fontSize: number} => ({
    fontVariant: ['tabular-nums', 'lining-nums'],
    fontSize: 17,
  }),
)
const mockTheme = {
  atoms: {
    text: {color: 'black'},
    text_link: {color: 'blue'},
    text_contrast_low: {color: 'gray'},
  },
}
const mockFonts = {scaleMultiplier: 1.25, family: 'system'}
jest.mock('#/alf', () => ({
  atoms: Object.fromEntries(
    [
      'flex_1',
      'flex_shrink',
      'pl_md',
      'pr_4xl',
      'text_lg',
      'leading_snug',
      'w_full',
      'h_full',
    ].map(key => [key, {[key]: true}]),
  ),
  useAlf: () => ({theme: mockTheme, fonts: mockFonts}),
}))
jest.mock('#/alf/typographyStyles', () => ({
  normalizeTextStyles: () => mockNormalizedStyle(),
}))
jest.mock('#/lib/ThemeContext', () => ({
  useTheme: () => ({colorScheme: 'dark'}),
}))
jest.mock('#/env', () => ({IS_ANDROID: true}))
jest.mock('#/lib/media/manip', () => ({
  downloadAndResize: (opts: unknown) => mockDownload(opts),
}))
jest.mock('expo-paste-input', () => ({
  TextInputWrapper: (props: {
    onPaste: (payload: unknown) => void
    children: ReactNode
  }) => {
    mockPaste(props)
    return props.children
  },
}))
jest.mock('./mobile/ComposerMobileAutocomplete', () => {
  const component = (props: {
    prefix: string
    onSelect: (item: string) => void
  }) => {
    mockAutocomplete(props)
    return null
  }
  return {Autocomplete: component, make: component}
})

async function renderInput(overrides: Partial<TextInputProps> = {}) {
  const i18n = setupI18n({locale: 'de', messages: {en, de}})
  const ref = createRef<TextInputRef>()
  const props: TextInputProps = {
    ref,
    richtext: new RichText({text: ''}),
    webForceMinHeight: false,
    hasRightPadding: true,
    isActive: true,
    setRichText: jest.fn(),
    onPhotoPasted: jest.fn(),
    onPressPublish: jest.fn(),
    onNewLink: jest.fn(),
    onError: jest.fn(),
    onFocus: jest.fn(),
    ...overrides,
  }
  const r = await renderAsync(
    <I18nProvider i18n={i18n}>
      <TextInput {...props} />
    </I18nProvider>,
  )
  const host = () =>
    r.UNSAFE_getByType(HostInput).props as {
      style: unknown[]
      autoFocus?: boolean
      onChangeText: (text: string) => void
      onSelectionChange: (event: {
        nativeEvent: {selection: {start: number; end: number}}
      }) => void
    }
  return {...r, host, ref, props, translated: i18n._.bind(i18n)}
}

beforeEach(() => {
  jest.clearAllMocks()
  mockDownload.mockResolvedValue({path: 'resized.jpg'})
})

test('preserves actual native input props, header, normalized style and imperative ref', async () => {
  const ref = createRef<TextInputRef>()
  const style = {marginLeft: 28}
  const header = <View testID="header" />
  const r = await renderInput({
    ref,
    header,
    style,
    placeholder: 'compose',
    autoFocus: false,
    accessibilityLabel: 'composer',
  })
  const input = r.host()
  expect(input).toMatchObject({
    testID: 'composerTextInput',
    placeholder: 'compose',
    placeholderTextColor: 'gray',
    keyboardAppearance: 'dark',
    autoFocus: false,
    allowFontScaling: true,
    multiline: true,
    scrollEnabled: false,
    autoCapitalize: 'sentences',
    accessibilityLabel: 'composer',
    webForceMinHeight: false,
    isActive: true,
  })
  expect(input.style[0]).toEqual({
    fontVariant: 'tabular-nums lining-nums',
    fontSize: 17,
  })
  expect(input.style[input.style.length - 1]).toBe(style)
  expect(r.getByTestId('header')).toBeTruthy()
  expect(ref.current?.getCursorPosition()).toBeUndefined()
  expect(ref.current?.maybeClosePopup()).toBe(false)
  const focus = ref.current?.focus
  const blur = ref.current?.blur
  expect(focus).toBeInstanceOf(Function)
  expect(blur).toBeInstanceOf(Function)
  await act(async () => {
    focus?.()
    blur?.()
    await Promise.resolve()
  })
})

test('real SDK detection and cursor/autocomplete selection updates preserve input callbacks', async () => {
  const r = await renderInput({richtext: new RichText({text: '@ali'})})
  await act(async () => {
    r.host().onSelectionChange({
      nativeEvent: {selection: {start: 4, end: 4}},
    })
    r.host().onChangeText('@ali')
    await Promise.resolve()
  })
  expect(r.props.setRichText).toHaveBeenLastCalledWith(
    expect.objectContaining({text: '@ali'}),
  )
  expect(mockAutocomplete.mock.lastCall?.[0].prefix).toBe('ali')
  await act(async () => {
    mockAutocomplete.mock.lastCall?.[0].onSelect('alice.test')
    await Promise.resolve()
  })
  expect(r.props.setRichText).toHaveBeenLastCalledWith(
    expect.objectContaining({text: '@alice.test '}),
  )
  expect(mockAutocomplete.mock.lastCall?.[0].prefix).toBe('')
})

test('processes real link facets in order with sequential image downloads and link suggestion', async () => {
  const r = await renderInput()
  let complete!: (result: {path: string}) => void
  mockDownload.mockImplementationOnce(
    () =>
      new Promise(resolve => {
        complete = resolve
      }),
  )
  const text =
    'https://example.test/a.jpg https://example.test/b.png https://example.com/article '
  await act(async () => {
    r.host().onChangeText(text)
    await Promise.resolve()
  })
  expect(r.props.setRichText).toHaveBeenCalledWith(
    expect.objectContaining({text}),
  )
  expect(mockDownload.mock.calls).toEqual([
    [
      {
        uri: 'https://example.test/a.jpg',
        maxDimension: 4000,
        maxSize: 2000000,
        timeout: 15000,
      },
    ],
  ])
  await act(async () => {
    complete({path: 'first.jpg'})
    await Promise.resolve()
  })
  expect(mockDownload).toHaveBeenCalledTimes(2)
  expect(r.props.onPhotoPasted).toHaveBeenNthCalledWith(1, 'first.jpg')
  expect(r.props.onPhotoPasted).toHaveBeenNthCalledWith(2, 'resized.jpg')
  expect(r.props.onNewLink).toHaveBeenCalledWith('https://example.com/article')
})

test('paste wrapper preserves image filtering and localized unsupported-content error', async () => {
  const r = await renderInput()
  const onPaste = mockPaste.mock.lastCall![0].onPaste
  await act(async () => {
    onPaste({
      type: 'images',
      uris: ['file://a.jpg', 'file://other.txt', 'file://b.png'],
    })
    onPaste({type: 'unsupported', uris: []})
    await Promise.resolve()
  })
  expect(r.props.onPhotoPasted).toHaveBeenNthCalledWith(1, 'file://a.jpg')
  expect(r.props.onPhotoPasted).toHaveBeenNthCalledWith(2, 'file://b.png')
  expect(r.props.onPhotoPasted).toHaveBeenCalledTimes(2)
  expect(r.props.onError).toHaveBeenCalledTimes(1)
  expect(r.props.onError).not.toHaveBeenCalledWith(
    'Unsupported clipboard content',
  )
})

test('open native input props still override defaults and preserve absent autofocus', async () => {
  const extra: Data = {
    autoFocus: undefined,
    scrollEnabled: true,
    multiline: false,
    customProp: {value: 1},
  }
  const r = await renderInput(extra)
  expect(r.host()).toMatchObject({
    scrollEnabled: true,
    multiline: false,
    customProp: extra.customProp,
  })
  expect(r.host().autoFocus).toBeUndefined()
})

test.each([null, undefined, 'tabular-nums'])(
  'normalizes absent and present Android fontVariant values: %s',
  async fontVariant => {
    mockNormalizedStyle.mockReturnValueOnce({fontVariant, fontSize: 17})
    const r = await renderInput()
    expect(r.host().style[0]).toEqual({
      fontVariant: fontVariant ?? undefined,
      fontSize: 17,
    })
  },
)

test('native open object rest copies enumerable string and symbol keys without rereading excluded getters', () => {
  const {omitOwnEnumerable} = jest.requireActual<{
    omitOwnEnumerable: (
      source: object,
      excluded: string[],
    ) => Record<PropertyKey, unknown>
  }>('bindings/src/JsObject.res.js')
  const symbol = Symbol('native')
  const identity = {raw: true}
  const order: string[] = []
  const source = Object.defineProperties(
    {},
    {
      excluded: {
        enumerable: true,
        get: () => {
          order.push('excluded')
          return 'ignore'
        },
      },
      kept: {
        enumerable: true,
        get: () => {
          order.push('kept')
          return identity
        },
      },
      hidden: {enumerable: false, value: true},
      [symbol]: {
        enumerable: true,
        get: () => {
          order.push('symbol')
          return identity
        },
      },
    },
  )
  const {excluded: _excluded, ...expected} = source as {excluded: string}
  expect(order).toEqual(['excluded', 'kept', 'symbol'])
  order.length = 0
  const actual = omitOwnEnumerable(source, ['excluded'])
  expect(order).toEqual(['kept', 'symbol'])
  expect(Reflect.ownKeys(actual)).toEqual(Reflect.ownKeys(expected))
  expect(Object.getOwnPropertyDescriptors(actual)).toEqual(
    Object.getOwnPropertyDescriptors(expected),
  )
  expect(actual[symbol]).toBe(identity)
  expect(Object.getPrototypeOf(actual)).toBe(Object.prototype)
  const special = Object.defineProperty({}, '__proto__', {
    enumerable: true,
    value: identity,
  })
  const copied = omitOwnEnumerable(special, [])
  expect(Object.getOwnPropertyDescriptor(copied, '__proto__')?.value).toBe(
    identity,
  )
  expect(Object.getPrototypeOf(copied)).toBe(Object.prototype)
})
