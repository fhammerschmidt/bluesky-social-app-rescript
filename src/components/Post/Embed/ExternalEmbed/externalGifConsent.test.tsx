import {type ComponentType, type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render, screen} from '@testing-library/react-native'

import {
  type EmbedPlayerParams,
  type EmbedPlayerSource,
  embedPlayerSources,
  externalEmbedLabels,
} from '#/lib/strings/embedPlayer'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {EmbedConsentDialog} from '#/components/dialogs/EmbedConsent'
import {type app} from '#/lexicons'
import {ExternalGif} from './ExternalGif'
import {GifEmbed} from './Gif'

type Prefs =
  Partial<Record<EmbedPlayerSource, 'show' | 'hide'>> | null | undefined
let mockPrefs: Prefs
let mockNative = true
let mockIos = true
let mockWeb = false
let mockAutoplayDisabled = false
let mockDialogOpen = false
const mockOrder: unknown[][] = []
const mockSetPref = jest.fn(
  (source: EmbedPlayerSource, value: 'show' | 'hide') => {
    mockOrder.push(['pref', source, value])
  },
)
const mockPrefetch = jest.fn<Promise<boolean>, [string]>()
const mockStart = jest.fn(async () => {})
const mockStop = jest.fn(async () => {})
const mockToggle = jest.fn(async () => {})
const mockOpen = jest.fn(() => {
  mockDialogOpen = true
  mockOrder.push(['open'])
})
const mockClose = jest.fn(() => {
  mockDialogOpen = false
  mockOrder.push(['close'])
})
const mockAccept = jest.fn(() => {
  mockOrder.push(['accept'])
})
const mockControl: DialogControlProps = {
  id: 'consent',
  ref: {current: null},
  open: mockOpen,
  close: mockClose,
}
type Captured = Record<string, unknown> & {children?: ReactNode}
const mockCapture = jest.fn<void, [string, Captured]>()

type GifViewProps = React.ComponentProps<
  typeof import('@bsky.app/expo-bluesky-gif-view').GifView
>
let mockGifView: GifViewProps
let mockImage: Captured
let mockGifControls: React.ComponentProps<
  typeof import('../VideoEmbed/GifPresentationControls').GifPresentationControls
>
let mockConstrained: React.ComponentProps<
  typeof import('#/components/images/AutoSizedImage').ConstrainedImage
>

jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_IOS() {
    return mockIos
  },
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/state/preferences/PreferenceProviders', () => {
  const {createContext, useContext} =
    jest.requireActual<typeof import('react')>('react')
  const Context = createContext<Prefs>(undefined)
  return {
    useExternalEmbedsPrefs: () => useContext(Context),
    useSetExternalEmbedPref: () => mockSetPref,
    useAutoplayDisabled: () => mockAutoplayDisabled,
    PrefsProvider: Context.Provider,
  }
})
const {PrefsProvider} = jest.requireMock<{
  PrefsProvider: ComponentType<{value: Prefs; children: ReactNode}>
}>('#/state/preferences/PreferenceProviders')
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => ({
    name: 'light',
    atoms: {
      bg_contrast_975: {backgroundColor: 'dark-overlay'},
      bg: {backgroundColor: 'light-overlay'},
    },
    palette: {black: 'black'},
  }),
  web: (style: unknown) => (mockWeb ? style : undefined),
}))
function mockComponent(kind: string): ComponentType<Captured> {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return (props: Captured) => {
    mockCapture(kind, props)
    return createElement(View, {testID: kind}, props.children)
  }
}
jest.mock('#/components/Dialog/DialogContent', () => {
  const dialog = jest.requireMock<typeof import('#/components/Dialog')>(
    '#/components/Dialog',
  )
  return {HandleView$make: dialog.Handle, CloseView$make: dialog.Close}
})
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  Outer: mockComponent('dialog'),
  ScrollableInner: mockComponent('dialog-scroll'),
  Handle: mockComponent('handle'),
  Close: mockComponent('close'),
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: mockComponent('admonition'),
}))
jest.mock('#/components/Typography', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {Text: T} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {Text: ({children}: Captured) => createElement(T, {}, children)}
})
jest.mock('#/components/Button', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {Pressable, Text: T} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: (props: Captured & {onPress: () => void}) => {
      mockCapture('consent-button', props)
      return createElement(
        Pressable,
        {
          accessibilityLabel: String(props.label),
          testID: 'consent-button',
          onPress: props.onPress,
        },
        props.children,
      )
    },
    ButtonText: ({children}: Captured) => createElement(T, {}, children),
  }
})
jest.mock('#/components/Fill', () => {
  const Fill = mockComponent('fill')
  return {Fill, make: Fill}
})
jest.mock('#/components/video/PlayButtonIcon', () => {
  const Icon = mockComponent('play-icon')
  return {PlayButtonIcon: Icon, make: Icon}
})
jest.mock('#/components/MediaInsetBorder', () => {
  const Border = mockComponent('media-border')
  return {MediaInsetBorder: Border, make: Border}
})
jest.mock('#/components/images/AutoSizedImage', () => {
  const Constrained = (props: typeof mockConstrained) => {
    mockConstrained = props
    return props.children
  }
  return {ConstrainedImage: Constrained, Constrained$make: Constrained}
})
jest.mock('../VideoEmbed/GifPresentationControls', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {Pressable} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Controls = (props: typeof mockGifControls) => {
    mockGifControls = props
    return createElement(Pressable, {
      testID: 'gif-controls',
      onPress: props.onPress,
    })
  }
  return {GifPresentationControls: Controls, make: Controls}
})
jest.mock('expo-image', () => {
  const {createElement, useImperativeHandle} =
    jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Image = Object.assign(
    (props: Captured & {ref: React.Ref<unknown>}) => {
      mockImage = props
      useImperativeHandle(
        props.ref,
        () => ({startAnimating: mockStart, stopAnimating: mockStop}),
        [],
      )
      return createElement(View, {testID: 'external-image'})
    },
    {prefetch: (uri: string) => mockPrefetch(uri)},
  )
  return {Image}
})
jest.mock('@bsky.app/expo-bluesky-gif-view', () => {
  const {createElement, useImperativeHandle} =
    jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    GifView: (props: GifViewProps & {ref: React.Ref<unknown>}) => {
      mockGifView = props
      useImperativeHandle(props.ref, () => ({toggleAsync: mockToggle}), [])
      return createElement(View, {testID: 'gif-view'})
    },
  }
})
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function element(children: ReactNode) {
  return (
    <I18nProvider i18n={i18n}>
      <PrefsProvider value={mockPrefs}>{children}</PrefsProvider>
    </I18nProvider>
  )
}
const link: app.bsky.embed.external.ViewExternal = {
  uri: 'https://example.test/gif',
  title: 'Cat GIF',
  description: 'demo',
  thumb: 'https://example.test/thumb.png',
}
const params: EmbedPlayerParams = {
  type: 'giphy_gif',
  playerUri: 'https://example.test/giphy.gif',
  source: 'giphy',
  dimensions: {height: 200, width: 100},
}
const sources = [
  {src: 'https://example.test/movie.webm', type: 'video/webm'},
  {src: 'https://example.test/movie.mp4', type: 'video/mp4'},
]

beforeEach(() => {
  jest.clearAllMocks()
  mockOrder.length = 0
  mockPrefs = undefined
  mockNative = true
  mockIos = true
  mockWeb = false
  mockAutoplayDisabled = false
  mockDialogOpen = false
  i18n.activate('en')
})
function pressGif() {
  const preventDefault = jest.fn()
  fireEvent.press(screen.getByLabelText('Play Cat GIF'), {preventDefault})
  expect(preventDefault).toHaveBeenCalledTimes(1)
}
function deferred() {
  let settle: (value: boolean) => void = () => {}
  const promise = new Promise<boolean>(resolve => {
    settle = resolve
  })
  mockPrefetch.mockImplementation(uri => {
    mockOrder.push(['prefetch', uri])
    return promise
  })
  return settle
}

test('external GIF requests no media before consent, then preserves native prefetch and animation toggles', async () => {
  const resolve = deferred()
  const v = render(element(<ExternalGif link={link} params={params} />))
  expect(mockImage.source).toEqual({uri: link.thumb})
  expect(mockImage.cachePolicy).toBe('disk')
  expect(mockPrefetch).not.toHaveBeenCalled()
  pressGif()
  expect(mockOpen).toHaveBeenCalledTimes(1)
  expect(mockDialogOpen).toBe(true)
  expect(mockPrefetch).not.toHaveBeenCalled()
  expect(screen.getByTestId('play-icon')).toBeTruthy()
  fireEvent.press(screen.getByLabelText('Enable this source only'))
  expect(mockSetPref).toHaveBeenCalledWith(params.source, 'show')
  expect(mockPrefetch.mock.calls).toEqual([[params.playerUri]])
  expect(mockOrder).toEqual([
    ['open'],
    ['pref', params.source, 'show'],
    ['prefetch', params.playerUri],
    ['close'],
  ])
  expect(mockImage.source).toEqual({uri: link.thumb})
  expect(screen.queryByTestId('play-icon')).toBeNull()
  await act(async () => {
    resolve(false)
    await Promise.resolve()
  })
  expect(mockImage.source).toEqual({uri: params.playerUri})
  mockPrefs = {giphy: 'show'}
  v.rerender(element(<ExternalGif link={link} params={params} />))
  pressGif()
  expect(mockStop).toHaveBeenCalledTimes(1)
  expect(mockImage.autoplay).toBe(false)
  expect(mockImage.source).toEqual({uri: params.playerUri})
  expect(screen.getByTestId('play-icon')).toBeTruthy()
  pressGif()
  expect(mockStart).toHaveBeenCalledTimes(1)
  expect(mockImage.autoplay).toBe(true)
  expect(mockPrefetch).toHaveBeenCalledTimes(1)
})

test('declining consent never prefetches, keeps preview and closes the same control', () => {
  const resolve = deferred()
  render(element(<ExternalGif link={link} params={params} />))
  pressGif()
  fireEvent.press(screen.getByLabelText('No thanks'))
  expect(mockOrder).toEqual([['open'], ['pref', 'giphy', 'hide'], ['close']])
  expect(mockPrefetch).not.toHaveBeenCalled()
  expect(mockImage.source).toEqual({uri: link.thumb})
  expect(mockDialogOpen).toBe(false)
  resolve(true)
})
test('external GIF web preferences skip consent, use thumbnail for pause and never call native animation controls', async () => {
  mockNative = false
  mockIos = false
  mockWeb = true
  mockPrefs = {giphy: 'show'}
  const resolve = deferred()
  render(element(<ExternalGif link={link} params={params} />))
  expect(mockImage.cachePolicy).toBe('memory-disk')
  pressGif()
  expect(mockPrefetch.mock.calls).toEqual([[params.playerUri]])
  expect(mockOpen).not.toHaveBeenCalled()
  await act(async () => {
    resolve(true)
    await Promise.resolve()
  })
  expect(mockImage.source).toEqual({uri: params.playerUri})
  pressGif()
  expect(mockImage.source).toEqual({uri: link.thumb})
  expect(mockImage.autoplay).toBe(false)
  pressGif()
  expect(mockImage.source).toEqual({uri: params.playerUri})
  expect(mockImage.autoplay).toBe(true)
  expect(mockStart).not.toHaveBeenCalled()
  expect(mockStop).not.toHaveBeenCalled()
})

test('consent choices set exact ordered preferences, only accept when allowed, and retain close callback identity', () => {
  const v = render(
    element(
      <EmbedConsentDialog
        control={mockControl}
        source="giphy"
        onAccept={mockAccept}
      />,
    ),
  )
  expect(
    screen.getByText(
      `This content is hosted by ${externalEmbedLabels.giphy}. Do you want to enable external media?`,
    ),
  ).toBeTruthy()
  const buttons = mockCapture.mock.calls.filter(
    ([kind]) => kind === 'consent-button',
  )
  expect(buttons).toHaveLength(3)
  for (const [, props] of buttons)
    expect(props.onAccessibilityEscape).toBe(mockControl.close)
  fireEvent.press(screen.getByLabelText('Enable external media'))
  expect(mockOrder).toEqual([
    ...embedPlayerSources.map(source => ['pref', source, 'show']),
    ['accept'],
    ['close'],
  ])
  mockOrder.length = 0
  fireEvent.press(screen.getByLabelText('Enable this source only'))
  expect(mockOrder).toEqual([['pref', 'giphy', 'show'], ['accept'], ['close']])
  mockOrder.length = 0
  fireEvent.press(screen.getByLabelText('No thanks'))
  expect(mockOrder).toEqual([['pref', 'giphy', 'hide'], ['close']])
  act(() => i18n.activate('de'))
  v.rerender(
    element(
      <EmbedConsentDialog
        control={mockControl}
        source="giphy"
        onAccept={mockAccept}
      />,
    ),
  )
  expect(
    screen.queryByText(
      `This content is hosted by ${externalEmbedLabels.giphy}. Do you want to enable external media?`,
    ),
  ).toBeNull()
  // Runtime assertion only: do not register an extra catalog source origin.
  const translate = i18n._.bind(i18n)
  expect(
    screen.getByText(translate('iCR89t', {0: externalEmbedLabels.giphy})),
  ).toBeTruthy()
  expect(
    screen.getByText(translate('xIKcx6', {0: externalEmbedLabels.giphy})),
  ).toBeTruthy()
})

test('GIF player retains exact source array/event and ref, default ratio/alt, and updates controls from native events', () => {
  const props = {
    params: {
      ...params,
      source: 'tenor' as const,
      type: 'tenor_gif' as const,
      playerSources: sources,
    },
    thumb: link.thumb,
    altText: 'A quiet cat',
    isPreferredAltText: true,
  }
  const v = render(element(<GifEmbed {...props} />))
  expect(mockConstrained.aspectRatio).toBe(0.5)
  expect(mockConstrained.minMobileAspectRatio).toBe(14 / 9)
  expect(mockGifView.sources).toBe(sources)
  expect(mockGifView.source).toBe(params.playerUri)
  expect(mockGifView.placeholderSource).toBe(link.thumb)
  expect(mockGifView.autoplay).toBe(true)
  expect(mockGifControls.altText).toBe(props.altText)
  expect(mockGifControls.isPlaying).toBe(true)
  expect(mockGifControls.isLoading).toBe(true)
  fireEvent.press(screen.getByTestId('gif-controls'))
  expect(mockToggle).toHaveBeenCalledTimes(1)
  act(() =>
    mockGifView.onPlayerStateChange?.({
      nativeEvent: {isPlaying: false, isLoaded: true},
    }),
  )
  expect(mockGifControls.isPlaying).toBe(false)
  expect(mockGifControls.isLoading).toBe(false)
  expect(screen.getByTestId('fill')).toBeTruthy()
  v.rerender(
    element(
      <GifEmbed
        {...props}
        hideAlt
        minMobileAspectRatio={2.2}
        params={{...props.params, dimensions: {height: 0, width: 0}}}
      />,
    ),
  )
  expect(mockGifControls.altText).toBeUndefined()
  expect(mockGifView.accessibilityLabel).toBe(props.altText)
  expect(mockConstrained.aspectRatio).toBe(1)
  expect(mockConstrained.minMobileAspectRatio).toBe(2.2)
})

test('GIF starts paused when autoplay disabled and only preferred alt is presented', () => {
  mockAutoplayDisabled = true
  render(
    element(
      <GifEmbed
        params={{...params, dimensions: {height: 0, width: 20}}}
        thumb={undefined}
        altText="Title"
        isPreferredAltText={false}
      />,
    ),
  )
  expect(mockGifView.autoplay).toBe(false)
  expect(mockGifControls.isPlaying).toBe(false)
  expect(mockGifControls.isLoading).toBe(true)
  expect(mockGifControls.altText).toBeUndefined()
  expect(mockGifView.accessibilityLabel).toBe('Title')
  expect(mockConstrained.aspectRatio).toBe(Infinity)
})
