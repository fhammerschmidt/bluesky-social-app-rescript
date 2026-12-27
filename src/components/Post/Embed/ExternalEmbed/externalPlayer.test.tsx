import {type ComponentType, type ReactNode} from 'react'
import {type ScaledSize} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render, screen} from '@testing-library/react-native'

import {
  type EmbedPlayerParams,
  type EmbedPlayerSource,
  getPlayerAspect,
} from '#/lib/strings/embedPlayer'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'
import {ExternalPlayer} from './ExternalPlayer'

type Prefs =
  Partial<Record<EmbedPlayerSource, 'show' | 'hide'>> | null | undefined
let mockPrefs: Prefs
let mockNative = true
let mockDims: ScaledSize
let mockInsets: {top: number; bottom: number; left: number; right: number}
let mockMeasurement: {pageY: number; height: number} | null | undefined
let mockFrame: () => void
let mockBlur: () => void
const mockAnimatedRef = {opaque: Symbol('ref')}
const mockEvents: unknown[][] = []
const mockMetric = jest.fn<void, [string, Record<string, unknown>]>()
const mockAnalytics = {metric: mockMetric}
const mockMeasure = jest.fn((_ref: unknown) => mockMeasurement)
const mockSchedule = jest.fn((fn: (v: boolean) => void, value: boolean) => {
  mockEvents.push(['schedule', value])
  fn(value)
})
const mockSetFrameActive = jest.fn((active: boolean) => {
  mockEvents.push(['frame', active])
})
const mockFrameControl = {setActive: mockSetFrameActive}
const mockUnsubscribe = jest.fn(() => {
  mockEvents.push(['unsubscribe'])
})
const mockAddListener = jest.fn((event: string, callback: () => void) => {
  mockEvents.push(['listen', event])
  mockBlur = callback
  return mockUnsubscribe
})
const mockNavigator = {addListener: mockAddListener}
const mockOpen = jest.fn(() => {
  mockEvents.push(['open'])
})
const mockControl: DialogControlProps = {
  id: 'consent',
  ref: {current: null},
  open: mockOpen,
  close: jest.fn(),
}
type Captured = Record<string, unknown> & {children?: ReactNode}
const mockCapture = jest.fn<void, [string, Captured]>()
type WebProps = React.ComponentProps<
  typeof import('react-native-webview').WebView
>
let mockWebView: WebProps
let mockConsent: React.ComponentProps<
  typeof import('#/components/dialogs/EmbedConsent').EmbedConsentDialog
>

jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/state/preferences/PreferenceProviders', () => {
  const {createContext, useContext} =
    jest.requireActual<typeof import('react')>('react')
  const Context = createContext<Prefs>(undefined)
  return {
    useExternalEmbedsPrefs: () => useContext(Context),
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
    palette: {contrast_975: 'dark'},
  }),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigator,
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => mockInsets,
}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/components/dialogs/EmbedConsent', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {Pressable} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Consent = (props: typeof mockConsent) => {
    mockConsent = props
    return createElement(Pressable, {testID: 'accept', onPress: props.onAccept})
  }
  return {EmbedConsentDialog: Consent, make: Consent}
})
function mockComponent(kind: string): ComponentType<Captured> {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return (props: Captured) => {
    mockCapture(kind, props)
    return createElement(View, {testID: kind}, props.children)
  }
}
jest.mock('#/components/Fill', () => {
  const Fill = mockComponent('fill')
  return {Fill, make: Fill}
})
jest.mock('#/view/com/util/EventStopper', () => ({
  EventStopper: mockComponent('stopper'),
}))
jest.mock('#/components/KeepAwake', () => {
  const Keep = mockComponent('keep-awake')
  return {KeepAwake: Keep, make: Keep}
})
jest.mock('#/components/video/PlayButtonIcon', () => {
  const Icon = mockComponent('play-icon')
  return {PlayButtonIcon: Icon, make: Icon}
})
jest.mock('expo-image', () => ({Image: mockComponent('thumbnail')}))
jest.mock('react-native-webview', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    WebView: (props: WebProps) => {
      mockWebView = props
      return createElement(View, {testID: 'webview'})
    },
  }
})
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {View: mockComponent('animated-view')},
  useAnimatedRef: () => mockAnimatedRef,
  useFrameCallback: (fn: () => void, autostart: boolean) => {
    mockFrame = fn
    expect(autostart).toBe(false)
    return mockFrameControl
  },
  measure: (ref: unknown) => mockMeasure(ref),
}))
jest.mock('react-native-worklets', () => ({
  scheduleOnRN: (fn: (v: boolean) => void, value: boolean) =>
    mockSchedule(fn, value),
}))
jest.mock('react-native', () => {
  const actual =
    jest.requireActual<typeof import('react-native')>('react-native')
  return Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(actual),
      useWindowDimensions: {enumerable: true, value: () => mockDims},
    },
  )
})
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const link: app.bsky.embed.external.ViewExternal = {
  uri: 'https://example.test/video',
  title: 'Demo',
  description: 'demo',
  thumb: 'https://example.test/thumb.png',
}
const params: EmbedPlayerParams = {
  type: 'youtube_video',
  source: 'youtube',
  playerUri: 'https://bsky.app/embed/demo',
}
const post = {
  uri: 'at://did:plc:owner/app.bsky.feed.post/demo',
  author: {did: 'did:plc:owner'},
} as unknown as app.bsky.feed.defs.PostView
function element(children: ReactNode) {
  return (
    <I18nProvider i18n={i18n}>
      <PrefsProvider value={mockPrefs}>{children}</PrefsProvider>
    </I18nProvider>
  )
}
function captured(kind: string) {
  const call = mockCapture.mock.calls.filter(([name]) => name === kind).at(-1)
  expect(call).toBeDefined()
  return call![1]
}
function press() {
  const preventDefault = jest.fn()
  fireEvent.press(screen.getByLabelText('Play Video'), {preventDefault})
  expect(preventDefault).toHaveBeenCalledTimes(1)
}
function mount() {
  return render(
    element(<ExternalPlayer link={link} params={params} post={post} />),
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockPrefs = undefined
  mockNative = true
  mockDims = {width: 400, height: 800, scale: 1, fontScale: 1}
  mockInsets = {top: 20, bottom: 30, left: 0, right: 0}
  mockMeasurement = null
  i18n.activate('en')
})

test('no WebView or keep-awake until consent, then exact activation metrics and cleanup order', () => {
  const v = mount()
  expect(screen.queryByTestId('webview')).toBeNull()
  expect(screen.queryByTestId('keep-awake')).toBeNull()
  expect(screen.getByTestId('play-icon')).toBeTruthy()
  expect(screen.getByTestId('thumbnail')).toBeTruthy()
  expect(mockFrameControl.setActive).not.toHaveBeenCalled()
  expect(mockConsent.control).toBe(mockControl)
  expect(mockConsent.source).toBe(params.source)
  const aspect = captured('animated-view').style as unknown[]
  expect(aspect[0]).toStrictEqual(
    getPlayerAspect({type: params.type, width: mockDims.width, hasThumb: true}),
  )
  expect(captured('animated-view').ref).toBe(mockAnimatedRef)
  expect(captured('animated-view').collapsable).toBe(false)
  press()
  expect(mockEvents).toEqual([['open']])
  expect(mockMetric).not.toHaveBeenCalled()
  expect(screen.queryByTestId('webview')).toBeNull()
  fireEvent.press(screen.getByTestId('accept'))
  expect(mockMetric).toHaveBeenCalledWith('externalEmbed:playerActivated', {
    postUri: post.uri,
    postAuthorDid: post.author.did,
    source: params.source,
    playerType: params.type,
    mediaType: 'video',
  })
  expect(mockMetric).toHaveBeenCalledTimes(1)
  expect(mockEvents).toEqual([['open'], ['listen', 'blur'], ['frame', true]])
  expect(screen.getByTestId('webview')).toBeTruthy()
  expect(screen.getByTestId('keep-awake')).toBeTruthy()
  expect(screen.queryByTestId('play-icon')).toBeNull()
  expect(mockWebView).toMatchObject({
    javaScriptEnabled: true,
    mediaPlaybackRequiresUserAction: false,
    allowsInlineMediaPlayback: true,
    bounces: false,
    allowsFullscreenVideo: true,
    nestedScrollEnabled: true,
    source: {uri: params.playerUri},
    style: {bg_transparent: true},
    setSupportMultipleWindows: false,
  })
  expect(captured('stopper').style).toStrictEqual([
    {absolute: true},
    {inset_0: true},
    {zIndex: 3},
  ])
  fireEvent.press(screen.getByTestId('accept'))
  expect(mockMetric).toHaveBeenCalledTimes(1)
  // The stub captures actual WebView props rather than forwarding native events.
  act(() =>
    mockWebView.onLoad?.({} as Parameters<NonNullable<WebProps['onLoad']>>[0]),
  )
  expect(screen.queryByLabelText('Play Video')).toBeNull()
  expect(screen.queryByTestId('thumbnail')).toBeNull()
  expect((captured('animated-view').style as unknown[])[0]).toBe(aspect[0])
  act(() => mockBlur())
  expect(screen.queryByTestId('webview')).toBeNull()
  expect(screen.queryByTestId('keep-awake')).toBeNull()
  expect(mockEvents.slice(-2)).toEqual([['unsubscribe'], ['frame', false]])
  mockPrefs = {youtube: 'show'}
  v.rerender(
    element(<ExternalPlayer link={link} params={params} post={post} />),
  )
  press()
  expect(mockMetric).toHaveBeenCalledTimes(2)
  expect(mockOpen).toHaveBeenCalledTimes(1)
  expect(screen.getByTestId('webview')).toBeTruthy()
  expect(screen.queryByLabelText('Play Video')).toBeNull()
  v.unmount()
  expect(mockEvents.slice(-2)).toEqual([['unsubscribe'], ['frame', false]])
})

test('WebView keeps original allowed exact URL and YouTube host handling, blocks unrelated request and multiple windows', () => {
  mockPrefs = {youtube: 'show'}
  mount()
  press()
  const check = mockWebView.onShouldStartLoadWithRequest!
  expect(check({url: params.playerUri} as Parameters<typeof check>[0])).toBe(
    true,
  )
  expect(
    check({url: 'https://www.youtube.com/embed/demo'} as Parameters<
      typeof check
    >[0]),
  ).toBe(true)
  expect(
    check({url: 'https://example.test/unrelated'} as Parameters<
      typeof check
    >[0]),
  ).toBe(false)
  expect(mockWebView.setSupportMultipleWindows).toBe(false)
})

test('frame measure preserves native landscape height and strict inset boundaries, disables when offscreen', () => {
  mockPrefs = {youtube: 'show'}
  mockDims = {...mockDims, width: 800, height: 400}
  mount()
  press()
  for (const measurement of [
    null,
    undefined,
    {pageY: 770, height: 1},
    {pageY: -20, height: 40},
  ]) {
    mockMeasurement = measurement
    act(() => mockFrame())
    expect(screen.getByTestId('webview')).toBeTruthy()
  }
  expect(mockMeasure).toHaveBeenLastCalledWith(mockAnimatedRef)
  expect(mockSchedule).not.toHaveBeenCalled()
  mockMeasurement = {pageY: 771, height: 1}
  act(() => mockFrame())
  expect(mockSchedule).toHaveBeenCalledTimes(1)
  expect(mockSchedule.mock.calls[0][1]).toBe(false)
  expect(screen.queryByTestId('webview')).toBeNull()
  expect(mockEvents.slice(-3)).toEqual([
    ['schedule', false],
    ['unsubscribe'],
    ['frame', false],
  ])
})

test('web orientation uses actual height rather than native maximum; no post forwards undefined metric keys', () => {
  mockPrefs = {youtube: 'show'}
  mockDims = {...mockDims, width: 800, height: 400}
  mockNative = false
  render(
    element(
      <ExternalPlayer link={{...link, thumb: undefined}} params={params} />,
    ),
  )
  press()
  expect(mockMetric).toHaveBeenCalledWith('externalEmbed:playerActivated', {
    postUri: undefined,
    postAuthorDid: undefined,
    source: params.source,
    playerType: params.type,
    mediaType: 'video',
  })
  expect(screen.queryByTestId('thumbnail')).toBeNull()
  mockMeasurement = {pageY: 371, height: 1}
  act(() => mockFrame())
  expect(mockSchedule).toHaveBeenCalledTimes(1)
  expect(screen.queryByTestId('webview')).toBeNull()
})
