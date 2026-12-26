import {type ComponentType, type ReactNode} from 'react'
import {type LayoutChangeEvent, type ViewStyle} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render, screen} from '@testing-library/react-native'

import {
  type VideoWatchBinding,
  type VideoWatchMode,
} from '#/lib/media/video/videoFeedFeedback'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import {
  HLSFatalError,
  HLSUnsupportedError,
  type VideoEmbedInnerWebProps,
  VideoNotFoundError,
} from './VideoEmbedInner/VideoEmbedInnerWeb.shared'

const Native = jest.requireActual<typeof import('./VideoEmbed')>(
  './VideoEmbed.res.js',
).VideoEmbed
const Web = jest.requireActual<typeof import('./VideoEmbed')>(
  './VideoEmbed.web.res.js',
).VideoEmbed

type NativeProps = React.ComponentProps<
  typeof import('./VideoEmbedInner/VideoEmbedInnerNative').VideoEmbedInnerNative
>
type TrackerOptions = Parameters<
  typeof import('#/lib/media/video/videoFeedFeedback').createBoundPlaybackDurationTracker
>[0]
type Tracker = ReturnType<
  typeof import('#/lib/media/video/videoFeedFeedback').createBoundPlaybackDurationTracker
>
type Telemetry = ReturnType<
  typeof import('#/lib/media/video/playbackTelemetry').createPlaybackTelemetry
>
type ErrorProps = {
  children: ReactNode
  renderError: (error: unknown) => ReactNode
  getErrorMetadata?: (error: Error) => unknown
}
type ConstrainedProps = React.ComponentProps<
  typeof import('#/components/images/AutoSizedImage').ConstrainedImage
>
type GifProps = React.ComponentProps<
  typeof import('./GifPresentationControls').GifPresentationControls
>
type ViewportProps = React.ComponentProps<
  typeof import('./VideoViewport').ViewportObserver
>
const mockMetric = jest.fn<void, [string, Record<string, unknown>]>()
const mockSend = jest.fn<
  void,
  [
    Parameters<
      typeof import('#/lib/media/video/videoFeedFeedback').sendVideoWatchSegment
    >[0],
  ]
>()
const mockSendPosition = jest.fn<void, [number]>()
const mockSetActive = jest.fn<void, []>()
const mockToggle = jest.fn<void, []>()
const mockCreateTelemetry = jest.fn<
  Telemetry,
  [
    Parameters<
      typeof import('#/lib/media/video/playbackTelemetry').createPlaybackTelemetry
    >[0],
  ]
>()
const mockTelemetryInstances: Telemetry[] = []
const mockTrackerOptions: TrackerOptions[] = []
const mockTrackers: Array<jest.Mocked<Tracker>> = []
let mockNativeProps: NativeProps
let mockWebProps: VideoEmbedInnerWebProps
let mockGif: GifProps | undefined
let mockBoundary: ErrorProps
let mockConstrained: ConstrainedProps
let mockViewport: ViewportProps
let mockLayout: (event: LayoutChangeEvent) => void
let mockOverlay: {source: {uri?: string}; style: unknown; cachePolicy: string}
let mockError: unknown = undefined
let mockAndroid = false
let mockState: 'active' | 'background' | 'inactive' = 'active'
let mockAppStateChange: (state: typeof mockState) => void
let mockFullscreen = false
let mockActive = true
let mockCurrentActiveView: string | null = 'active'
let mockBinding: VideoWatchBinding
let mockAnalytics = {metric: mockMetric}
let mockButton: {label: string; onPress: () => void}
let mockErrorMetadata: unknown
let mockRetry: () => void
let mockMounts = 0
let mockUnmounts = 0
const mockTrackerLog: unknown[][] = []

jest.mock('#/env', () => ({
  get IS_ANDROID() {
    return mockAndroid
  },
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/features/feedFeedback/FeedFeedback', () => ({
  useVideoWatchBinding: () => mockBinding,
}))
jest.mock('#/lib/appState', () => ({
  getCurrentState: () => mockState,
  useOnAppStateChange: (cb: typeof mockAppStateChange) => {
    mockAppStateChange = cb
  },
}))
jest.mock('#/lib/media/video/videoFeedFeedback', () => {
  const actual = jest.requireActual<
    typeof import('#/lib/media/video/videoFeedFeedback')
  >('#/lib/media/video/videoFeedFeedback')
  return {
    ...actual,
    createBoundPlaybackDurationTracker: (options: TrackerOptions) => {
      mockTrackerOptions.push(options)
      const tracker: jest.Mocked<Tracker> = {
        observeProgress: jest.fn(p => {
          mockTrackerLog.push(['progress', p])
        }),
        setActive: jest.fn(p => {
          mockTrackerLog.push(['active', p])
        }),
        setPlaying: jest.fn(p => {
          mockTrackerLog.push(['playing', p])
        }),
        setForeground: jest.fn(p => {
          mockTrackerLog.push(['foreground', p])
        }),
        setBuffering: jest.fn(p => {
          mockTrackerLog.push(['buffering', p])
        }),
        setMode: jest.fn(p => {
          mockTrackerLog.push(['mode', p])
        }),
        flush: jest.fn(p => {
          mockTrackerLog.push(['flush', p])
        }),
        rebind: jest.fn(p => {
          mockTrackerLog.push(['rebind', p])
        }),
      }
      mockTrackers.push(tracker)
      return tracker
    },
    sendVideoWatchSegment: (...args: Parameters<typeof mockSend>) =>
      mockSend(...args),
  }
})
jest.mock('#/lib/media/video/playbackTelemetry', () => ({
  createPlaybackTelemetry: (...args: Parameters<typeof mockCreateTelemetry>) =>
    mockCreateTelemetry(...args),
  activate: (telemetry: Telemetry) => telemetry.activated(),
}))
jest.mock('#/components/hooks/useFullscreen', () => ({
  useFullscreen: () => [mockFullscreen],
}))
jest.mock('./ActiveVideoWebContext', () => ({
  useActiveVideoWeb: () => ({
    active: mockActive,
    setActive: mockSetActive,
    sendPosition: mockSendPosition,
    currentActiveView: mockCurrentActiveView,
  }),
}))
jest.mock('./VideoViewport', () => {
  const Observer = (props: ViewportProps) => {
    mockViewport = props
    return props.children
  }
  const Near = ({children}: {children: ReactNode}) => children
  return {
    ViewportObserver: Observer,
    OnlyNearScreen: Near,
    Observer$make: Observer,
    NearScreen$make: Near,
  }
})
jest.mock('#/alf', () => ({
  atoms: {
    pt_xs: {paddingTop: 4},
    absolute: {position: 'absolute'},
    inset_0: {left: 0, right: 0, top: 0, bottom: 0},
    flex_1: {flex: 1},
    align_center: {alignItems: 'center'},
    justify_center: {justifyContent: 'center'},
  },
  platform: (style: {android: ViewStyle; ios: ViewStyle}) =>
    mockAndroid ? style.android : style.ios,
  useTheme: () => ({palette: {black: 'black'}}),
}))
jest.mock('react-native', () => {
  const actual =
    jest.requireActual<typeof import('react-native')>('react-native')
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  return Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(actual),
      View: {
        enumerable: true,
        value: (props: React.ComponentProps<typeof actual.View>) => {
          if (props.onLayout) mockLayout = props.onLayout
          return createElement('div', props)
        },
      },
    },
  )
})
jest.mock('#/components/images/AutoSizedImage', () => {
  const Constrained = (props: ConstrainedProps) => {
    mockConstrained = props
    return props.children
  }
  return {ConstrainedImage: Constrained, Constrained$make: Constrained}
})
jest.mock('#/components/MediaInsetBorder', () => ({
  MediaInsetBorder: () => null,
  make: () => null,
}))
jest.mock('#/components/Button', () => ({
  Button: (props: {
    label: string
    onPress: () => void
    children: ReactNode
  }) => {
    mockButton = props
    return props.children
  },
}))
jest.mock('#/components/video/PlayButtonIcon', () => {
  const Icon = () => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {Text} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(Text, {testID: 'play-icon'}, 'play')
  }
  return {PlayButtonIcon: Icon, make: Icon}
})
jest.mock('expo-image', () => ({
  ImageBackground: (props: typeof mockOverlay & {children: ReactNode}) => {
    mockOverlay = props
    return props.children
  },
}))
jest.mock('./GifPresentationControls', () => {
  const Controls = (props: GifProps) => {
    mockGif = props
    return null
  }
  return {GifPresentationControls: Controls, make: Controls}
})
jest.mock('./VideoEmbedInner/VideoEmbedInnerNative', () => {
  const React = jest.requireActual<typeof import('react')>('react')
  const Inner = (props: NativeProps) => {
    mockNativeProps = props
    React.useImperativeHandle(
      props.ref,
      () => ({togglePlayback: mockToggle}),
      [],
    )
    React.useEffect(() => {
      mockMounts++
      return () => {
        mockUnmounts++
      }
    }, [])
    // oxlint-disable-next-line typescript/only-throw-error -- Preserve the original arbitrary foreign error value in the boundary control.
    if (mockError !== undefined) throw mockError
    return null
  }
  return {VideoEmbedInnerNative: Inner, make: Inner}
})
jest.mock('./VideoEmbedInner/VideoEmbedInnerWeb', () => {
  const actual = jest.requireActual<
    typeof import('./VideoEmbedInner/VideoEmbedInnerWeb.shared')
  >('./VideoEmbedInner/VideoEmbedInnerWeb.shared')
  const React = jest.requireActual<typeof import('react')>('react')
  const Inner = (props: VideoEmbedInnerWebProps) => {
    mockWebProps = props
    React.useEffect(() => {
      mockMounts++
      return () => {
        mockUnmounts++
      }
    }, [])
    // oxlint-disable-next-line typescript/only-throw-error -- Preserve the original arbitrary foreign error value in the boundary control.
    if (mockError !== undefined) throw mockError
    return null
  }
  return {...actual, VideoEmbedInnerWeb: Inner, make: Inner}
})
jest.mock('./VideoEmbedInner/VideoFallback', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Container: ({children}: {children: ReactNode}) => children,
    Text: ({children}: {children: ReactNode}) =>
      createElement(Text, {testID: 'fallback-text'}, children),
    RetryButton: ({onPress}: {onPress: () => void}) => {
      mockRetry = onPress
      return createElement(Text, {testID: 'retry'}, 'retry')
    },
  }
})
jest.mock('#/view/com/util/ErrorBoundary', () => {
  const {Component} = jest.requireActual<typeof import('react')>('react')
  class Boundary extends Component<
    ErrorProps,
    {failed: boolean; error?: unknown}
  > {
    state = {failed: false, error: undefined}
    static getDerivedStateFromError(error: unknown) {
      return {failed: true, error}
    }
    componentDidCatch(error: Error) {
      mockErrorMetadata = this.props.getErrorMetadata?.(error)
    }
    render() {
      mockBoundary = this.props
      return this.state.failed
        ? this.props.renderError(this.state.error)
        : this.props.children
    }
  }
  return {ErrorBoundary: Boundary}
})

const i18n = setupI18n({locale: 'en', messages: {en, de}})
function Wrapper({children}: {children: ReactNode}) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
const observerDescriptor = Object.getOwnPropertyDescriptor(
  globalThis,
  'IntersectionObserver',
)
type Entry = {
  isIntersecting: boolean
  intersectionRatio: number
  boundingClientRect: {y: number; height: number}
}
class Observer {
  static instances: Observer[] = []
  constructor(
    readonly cb: (entries: Entry[]) => void,
    readonly options: IntersectionObserverInit,
  ) {
    Observer.instances.push(this)
  }
  observe = jest.fn()
  disconnect = jest.fn()
  emit(entries: Entry[]) {
    act(() => this.cb(entries))
  }
}
function changeState(state: typeof mockState) {
  mockState = state
  act(() => mockAppStateChange(state))
}
const embed: app.bsky.embed.video.View = {
  $type: 'app.bsky.embed.video#view',
  cid: 'video',
  playlist: 'https://fixture.invalid/video.m3u8',
  thumbnail: 'https://fixture.invalid/thumb.jpg',
  aspectRatio: {width: 720, height: 1080},
  alt: 'fixture',
}
const post: app.bsky.feed.defs.PostView = {
  uri: 'at://did:plc:owner/app.bsky.feed.post/first',
  cid: 'post',
  author: {did: 'did:plc:owner', handle: 'owner.test'},
  record: {},
  indexedAt: '2026-01-01T00:00:00.000Z',
}
const segment = {
  playbackSessionId: 'session',
  segmentIndex: 2,
  durationMs: 1200,
  endReason: 'checkpoint' as const,
  loop: 1,
}
const mode: VideoWatchMode = {muted: false, fullscreen: false, autoplay: false}
function mount(
  Player: ComponentType<{embed: typeof embed; post?: typeof post}>,
  overrides?: Partial<typeof embed>,
  p = post,
) {
  return render(<Player embed={{...embed, ...overrides}} post={p} />, {
    wrapper: Wrapper,
    createNodeMock: () => ({
      getBoundingClientRect: () => ({y: 0, height: 100}),
    }),
  })
}
function emitSegment(index = 0) {
  mockTrackerOptions[index].onSegment(segment, mockBinding, mode)
}
function metric(name: string) {
  return mockMetric.mock.calls
    .filter(([event]) => event === name)
    .map(([, payload]) => payload)
}
function observer() {
  return Observer.instances.at(-1)!
}
beforeEach(() => {
  jest.clearAllMocks()
  jest.useFakeTimers()
  i18n.activate('en')
  mockTrackerOptions.length = 0
  mockTrackers.length = 0
  mockTrackerLog.length = 0
  Observer.instances = []
  mockError = undefined
  mockErrorMetadata = undefined
  mockMounts = 0
  mockUnmounts = 0
  mockAndroid = false
  mockState = 'active'
  mockFullscreen = false
  mockActive = true
  mockCurrentActiveView = 'active'
  mockBinding = {}
  mockAnalytics = {metric: mockMetric}
  mockGif = undefined
  mockTelemetryInstances.length = 0
  mockCreateTelemetry.mockImplementation(() => {
    const telemetry: Telemetry = {
      activated: jest.fn(),
      ready: jest.fn(),
      playing: jest.fn(),
      error: jest.fn(),
      deactivated: jest.fn(),
    }
    mockTelemetryInstances.push(telemetry)
    return telemetry
  })
  Object.defineProperty(globalThis, 'IntersectionObserver', {
    configurable: true,
    value: Observer,
  })
})
afterEach(() => {
  jest.useRealTimers()
  if (observerDescriptor)
    Object.defineProperty(
      globalThis,
      'IntersectionObserver',
      observerDescriptor,
    )
  else Reflect.deleteProperty(globalThis, 'IntersectionObserver')
})

test('native tracker lifecycle, lazy telemetry, single impressions/start, and zero-argument activation', () => {
  mockAndroid = true
  const v = mount(Native)
  expect(mockConstrained.aspectRatio).toBe(2 / 3)
  expect(mockTrackerOptions[0]).toMatchObject({
    enabled: true,
    binding: mockBinding,
    mode: {muted: true, fullscreen: false, autoplay: true},
  })
  expect(mockTrackerLog).toEqual([
    ['foreground', true],
    ['rebind', mockBinding],
  ])
  expect(mockCreateTelemetry).not.toHaveBeenCalled()
  expect(screen.getByTestId('play-icon')).toBeTruthy()
  expect(mockOverlay.cachePolicy).toBe('memory-disk')
  act(() => mockButton.onPress())
  expect(mockToggle).toHaveBeenCalledTimes(1)
  act(() => mockNativeProps.setIsActive(true))
  const telemetry = mockTelemetryInstances[0]
  expect(mockCreateTelemetry).toHaveBeenCalledWith({
    surface: 'feed',
    presentation: 'video',
  })
  expect(telemetry.activated).toHaveBeenCalledWith()
  expect(metric('video:impression')).toEqual([
    {
      postUri: post.uri,
      postAuthorDid: post.author.did,
      context: 'embed',
      presentation: 'video',
    },
  ])
  act(() => mockNativeProps.setIsLoading(true))
  act(() => jest.advanceTimersByTime(110))
  expect(mockTrackers[0].setBuffering).toHaveBeenCalledWith(true)
  act(() => mockNativeProps.setIsLoading(false))
  expect(telemetry.ready).toHaveBeenCalledTimes(1)
  act(() => mockNativeProps.setStatus('playing'))
  expect(mockTrackers[0].setPlaying).toHaveBeenLastCalledWith(true)
  expect(telemetry.playing).toHaveBeenCalledTimes(1)
  act(() => {
    mockNativeProps.onPlaybackStart(true)
    mockNativeProps.onPlaybackStart(false)
  })
  expect(metric('video:playback:start')).toEqual([
    {
      postUri: post.uri,
      postAuthorDid: post.author.did,
      context: 'embed',
      presentation: 'video',
      autoplay: true,
    },
  ])
  act(() => mockNativeProps.onPlaybackProgress(1, 9))
  act(() => mockNativeProps.onPlaybackProgress(2, undefined))
  emitSegment()
  expect(metric('video:playback:duration')).toEqual([
    {
      ...segment,
      postUri: post.uri,
      postAuthorDid: post.author.did,
      context: 'embed',
      presentation: 'video',
    },
  ])
  expect(mockSend).toHaveBeenLastCalledWith({
    binding: mockBinding,
    segment,
    mode,
    context: 'embed',
    videoDurationSeconds: 9,
  })
  act(() => mockNativeProps.onPlaybackModeChange?.({fullscreen: true}))
  changeState('background')
  expect(mockTrackers[0].setForeground).toHaveBeenLastCalledWith(true)
  act(() => mockNativeProps.onPlaybackModeChange?.({fullscreen: false}))
  expect(mockTrackers[0].setForeground).toHaveBeenLastCalledWith(false)
  act(() => mockNativeProps.onError?.('x'.repeat(300)))
  expect(mockTrackers[0].flush).toHaveBeenLastCalledWith('error')
  expect(telemetry.error).toHaveBeenCalledWith('x'.repeat(300))
  expect(metric('video:playback:failed')[0]).toEqual({
    surface: 'feed',
    presentation: 'video',
    errorClass: 'PlayerError',
    errorMessage: 'x'.repeat(256),
    playlist: embed.playlist,
  })
  act(() => mockNativeProps.setIsActive(false))
  act(() => mockNativeProps.setIsActive(true))
  expect(mockCreateTelemetry).toHaveBeenCalledTimes(1)
  expect(metric('video:impression')).toHaveLength(1)
  v.unmount()
  expect(mockTrackers[0].flush).toHaveBeenLastCalledWith('unmounted')
  expect(telemetry.deactivated).toHaveBeenCalledTimes(2)
})

test('native iOS foreground, GIF overlay and invalid ratio are preserved', () => {
  const v = mount(Native, {
    presentation: 'gif',
    aspectRatio: {width: 0, height: 0},
  })
  expect(mockTrackerOptions[0].enabled).toBe(false)
  expect(mockConstrained.aspectRatio).toBe(1)
  expect(mockGif).toMatchObject({
    isPlaying: false,
    isLoading: false,
    altText: 'fixture',
  })
  act(() => mockGif?.onPress())
  expect(mockToggle).toHaveBeenCalledTimes(1)
  act(() => mockNativeProps.onPlaybackModeChange?.({fullscreen: true}))
  changeState('background')
  expect(mockTrackers[0].setForeground).toHaveBeenLastCalledWith(false)
  expect(mockOverlay.style).toEqual(
    expect.arrayContaining([{backgroundColor: 'transparent'}, {zIndex: 1}]),
  )
  v.unmount()
})

test('native and web fresh media keys remount tracker; binding alone rebinds', () => {
  for (const Player of [Native, Web]) {
    const start = mockTrackers.length
    const startMounts = mockMounts
    const v = mount(Player)
    const previous = mockTrackers[start]
    const binding = {attribution: {item: post.uri}}
    mockBinding = binding
    v.rerender(<Player embed={embed} post={post} />)
    expect(previous.rebind).toHaveBeenLastCalledWith(binding)
    expect(mockTrackers).toHaveLength(start + 1)
    v.rerender(
      <Player
        embed={{...embed, playlist: 'https://fixture.invalid/second.m3u8'}}
        post={post}
      />,
    )
    expect(previous.flush).toHaveBeenLastCalledWith('unmounted')
    expect(mockTrackers).toHaveLength(start + 2)
    expect(mockMounts).toBe(startMounts + 2)
    v.unmount()
  }
})

test('web visibility threshold, activation, real progress/mode ordering and tracker duration', () => {
  mockActive = false
  mockCurrentActiveView = null
  const v = mount(Web)
  expect(observer().options).toStrictEqual({threshold: 0.5})
  expect(mockViewport.isAnyViewActive).toBe(false)
  expect(mockWebProps.active).toBe(false)
  observer().emit([])
  observer().emit([
    {
      isIntersecting: true,
      intersectionRatio: 0.49,
      boundingClientRect: {y: 50, height: 80},
    },
  ])
  expect(mockSendPosition).toHaveBeenLastCalledWith(90)
  expect(mockWebProps.onScreen).toBe(true)
  expect(metric('video:impression')).toHaveLength(0)
  observer().emit([
    {
      isIntersecting: true,
      intersectionRatio: 0.5,
      boundingClientRect: {y: 20, height: 80},
    },
  ])
  expect(metric('video:impression')).toHaveLength(1)
  expect(mockTrackers[0].setActive).toHaveBeenLastCalledWith(false)
  mockActive = true
  mockCurrentActiveView = 'active'
  v.rerender(<Web embed={embed} post={post} />)
  expect(mockWebProps.active).toBe(true)
  expect(mockTrackers[0].setActive).toHaveBeenLastCalledWith(true)
  act(() => {
    mockWebProps.onPlaybackModeChange(mode)
    mockWebProps.onPlaybackStateChange('buffering')
    mockWebProps.onPlaybackStateChange('playing')
  })
  expect(mockTrackerLog.slice(-5)).toEqual([
    ['mode', mode],
    ['buffering', true],
    ['playing', false],
    ['buffering', false],
    ['playing', true],
  ])
  act(() => {
    mockWebProps.onPlaybackStart(false)
    mockWebProps.onPlaybackStart(true)
    mockWebProps.onPlaybackProgress(1, 8)
  })
  emitSegment()
  expect(metric('video:playback:start')).toHaveLength(1)
  expect(mockSend).toHaveBeenLastCalledWith({
    binding: mockBinding,
    segment,
    mode,
    context: 'embed',
    videoDurationSeconds: 8,
  })
  act(() => mockWebProps.onPlaybackEnd())
  expect(mockTrackers[0].flush).toHaveBeenLastCalledWith('ended')
  const before = observer()
  mockFullscreen = true
  v.rerender(<Web embed={embed} post={post} />)
  expect(before.disconnect).toHaveBeenCalledTimes(1)
  expect(Observer.instances).toHaveLength(1)
  mockFullscreen = false
  v.rerender(<Web embed={embed} post={post} />)
  expect(Observer.instances).toHaveLength(2)
  v.unmount()
  expect(mockTrackers[0].flush).toHaveBeenLastCalledWith('unmounted')
})

test('web card width switches pillarbox at exact threshold; GIF does not compete', () => {
  mockActive = false
  const v = mount(Web, {
    presentation: 'gif',
    aspectRatio: {width: 1, height: 2},
  })
  expect(mockWebProps.active).toBe(true)
  expect(mockTrackerOptions[0].enabled).toBe(false)
  expect(mockViewport.sendPosition(500)).toBeUndefined()
  expect(mockSendPosition).not.toHaveBeenCalled()
  expect(mockConstrained.fullBleed).toBe(false)
  const layout = (width: number) =>
    act(() =>
      mockLayout({
        nativeEvent: {layout: {width, height: 200, x: 0, y: 0}},
      } as LayoutChangeEvent),
    )
  layout(559)
  expect(mockConstrained.fullBleed).toBe(true)
  expect(mockConstrained.aspectRatio).toBe(0.5)
  layout(560)
  expect(mockConstrained.fullBleed).toBe(false)
  observer().emit([
    {
      isIntersecting: true,
      intersectionRatio: 1,
      boundingClientRect: {y: 10, height: 20},
    },
  ])
  expect(mockSendPosition).not.toHaveBeenCalled()
  expect(metric('video:impression')[0]?.presentation).toBe('gif')
  v.rerender(
    <Web
      embed={{
        ...embed,
        presentation: 'gif',
        aspectRatio: {width: 1, height: 3},
      }}
      post={post}
    />,
  )
  expect(mockConstrained.fullBleed).toBe(true)
  expect(mockConstrained.aspectRatio).toBe(0.5)
  v.unmount()
})

test.each([
  [new VideoNotFoundError(), 'Video not found.', 'VideoNotFoundError', true],
  [
    new HLSUnsupportedError(),
    'This video can’t be played on your device. Your browser or system may be missing the required video codecs (H.264/AAC).',
    'HLSUnsupportedError',
    false,
  ],
  [
    new HLSFatalError({
      detail: 'bufferAppendError',
      type: 'mediaError',
      cause: new Error('fatal'),
      diagnostics: {one: 'two'},
    }),
    'An error occurred while loading the video. Please try again.',
    'bufferAppendError',
    true,
  ],
  [
    new Error('plain'),
    'An error occurred while loading the video. Please try again.',
    'Error',
    true,
  ],
  [
    'raw',
    'An error occurred while loading the video. Please try again.',
    'Unknown',
    true,
  ],
] as const)(
  'web actual class / raw fallback %p logs exactly once and retries appropriately',
  (error, text, errorClass, retry) => {
    const consoleError = jest
      .spyOn(console, 'error')
      .mockImplementation(() => {})
    mockError = error
    const v = mount(Web)
    expect(screen.getByTestId('fallback-text').props.children).toBe(text)
    expect(!!screen.queryByTestId('retry')).toBe(retry)
    expect(metric('video:playback:failed')).toEqual([
      {
        surface: 'feed',
        presentation: 'video',
        errorClass,
        errorMessage: error instanceof Error ? error.message : String(error),
        playlist: embed.playlist,
      },
    ])
    if (error instanceof HLSFatalError)
      expect(mockErrorMetadata).toEqual({
        tags: {hls_error_detail: error.detail, hls_error_type: error.type},
        hls: error.diagnostics,
      })
    else expect(mockErrorMetadata).toEqual({})
    mockAnalytics = {metric: mockMetric}
    v.rerender(<Web embed={embed} post={post} />)
    expect(metric('video:playback:failed')).toHaveLength(1)
    if (retry) {
      mockError = undefined
      act(() => mockRetry())
      expect(screen.queryByTestId('fallback-text')).toBeNull()
      expect(mockBoundary.renderError).toBeDefined()
    }
    v.unmount()
    consoleError.mockRestore()
  },
)
