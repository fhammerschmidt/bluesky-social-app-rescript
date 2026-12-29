import {Component, type ReactNode} from 'react'
import {Text} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render, screen} from '@testing-library/react-native'
import Hls from 'hls.js'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import * as ReportContext from '#/components/moderation/ReportDialog/ReportDialogMetadataContext'
import {loadHls} from './loadHls'
import {type VideoEmbedInnerWebProps} from './VideoEmbedInnerWeb.shared'
import {type ControlsProps} from './web-controls/VideoControls.shared'

const Web = jest.requireActual<typeof import('./VideoEmbedInnerWeb')>(
  './VideoEmbedInnerWeb.res.js',
)
const Native = jest.requireActual<typeof import('./VideoEmbedInnerWeb')>(
  './VideoEmbedInnerWeb.native.res.js',
)
const Shared = jest.requireActual<typeof import('./VideoEmbedInnerWeb.shared')>(
  './VideoEmbedInnerWeb.shared',
)
let mockEstimate: number | undefined
let mockControls: ControlsProps
let mockFullscreen = false
let mockCaught: Error | undefined
let mockMetadata: ReturnType<
  typeof ReportContext.useReportDialogMetadataContext
>
const mockManagedSupport = jest.fn<boolean, [string]>()
const mockStandardSupport = jest.fn<boolean, [string]>()
jest.mock('./loadHls', () => ({loadHls: jest.fn()}))
jest.mock('./bandwidthEstimate', () => ({
  get: () => mockEstimate,
  set: (n: number) => {
    mockEstimate = n
  },
}))
jest.mock('#/alf', () => ({
  atoms: {
    flex_1: {flex: 1},
    rounded_md: {borderRadius: 8},
    overflow_hidden: {overflow: 'hidden'},
    sr_only: {position: 'absolute', width: 1, height: 1},
  },
}))
jest.mock('#/components/AltBadgeWithDialog', () => {
  const mock = {
    AltBadgeWithDialog: ({
      text,
      position,
    }: {
      text: string
      position: string
    }) => {
      const {createElement} =
        jest.requireActual<typeof import('react')>('react')
      const {Text: T} =
        jest.requireActual<typeof import('react-native')>('react-native')
      return createElement(
        T,
        {testID: 'alt-badge', accessibilityHint: position},
        text,
      )
    },
  }
  return {...mock, make: mock.AltBadgeWithDialog}
})
jest.mock('#/components/hooks/useFullscreen', () => ({
  useFullscreen: () => [mockFullscreen],
}))
jest.mock('./web-controls/VideoControls', () => {
  const Controls = (props: ControlsProps) => {
    mockControls = props
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {Text: T} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(T, {testID: 'loading'}, String(props.hlsLoading))
  }
  return {Controls, make: Controls}
})

class FakeTrack {
  currentMode: 'showing' | 'hidden' | 'disabled' = 'showing'
  modes: string[] = []
  cues: Array<{snapToLines: boolean; line: number}> | null = [
    {snapToLines: true, line: 0},
    {snapToLines: true, line: 1},
  ]
  get mode() {
    return this.currentMode
  }
  set mode(value: typeof this.currentMode) {
    this.modes.push(value)
    this.currentMode = value
  }
}
class FakeVideo {
  textTracks = [new FakeTrack(), new FakeTrack()]
  currentTime = 0
  duration = 60
  muted = false
  volume = 1
  paused = false
  ended = false
  seeking = false
  readyState = 4
  networkState = 2
  error: {code: number; message: string} | null = null
  readonly listeners = new Map<string, () => void>()
  play = jest.fn(() => Promise.resolve())
  signal?: AbortSignal
  addEventListener(
    name: string,
    listener: () => void,
    options: {signal: AbortSignal},
  ) {
    this.listeners.set(name, listener)
    this.signal = options.signal
    options.signal.addEventListener('abort', () => this.listeners.delete(name))
  }
  emit(name: string) {
    this.listeners.get(name)?.()
  }
}
type Fragment = {
  start: number
  end: number
  level: number
  sn: number | 'initSegment'
  type: string
  duration: number
  cc: number
}
function fragment(start: number, level = 0): Fragment {
  return {
    start,
    end: start + 4,
    level,
    sn: start / 4,
    type: 'main',
    duration: 4,
    cc: 0,
  }
}
type Listener = (event: string, data: unknown) => void
class FakeHls {
  static Events = Hls.Events
  static DefaultConfig = {startLevel: 7}
  static isSupported = jest.fn(() => true)
  static instances: FakeHls[] = []
  config: {maxMaxBufferLength: number; startLevel: number}
  bandwidthEstimate = 1234
  nextAutoLevel = 0
  readonly listeners = new Map<string, Listener>()
  readonly log: string[] = []
  attachMedia = jest.fn((video: FakeVideo) => {
    this.log.push('attach')
    expect(video).toBeTruthy()
  })
  loadSource = jest.fn((url: string) => {
    this.log.push('load')
    expect(url).toBeTruthy()
  })
  detachMedia = jest.fn(() => this.log.push('detach'))
  destroy = jest.fn(() => this.log.push('destroy'))
  trigger = jest.fn<
    void,
    [string, {startOffset: number; endOffset: number; type: string}]
  >()
  constructor(config: FakeHls['config']) {
    expect(new.target).toBe(FakeHls)
    this.config = config
    FakeHls.instances.push(this)
  }
  on(event: string, listener: Listener) {
    this.listeners.set(event, listener)
  }
  emit(event: string, data?: unknown) {
    this.listeners.get(event)?.(event, data)
  }
}
const local = setupI18n({locale: 'en', messages: {en, de}})
function Probe() {
  mockMetadata = ReportContext.useReportDialogMetadataContext()
  return null
}
function Wrapper({children}: {children: ReactNode}) {
  return (
    <I18nProvider i18n={local}>
      <ReportContext.Provider>
        <Probe />
        {children}
      </ReportContext.Provider>
    </I18nProvider>
  )
}
class Boundary extends Component<{children: ReactNode}, {error: Error | null}> {
  state = {error: null as Error | null}
  static getDerivedStateFromError(error: Error) {
    mockCaught = error
    return {error}
  }
  render() {
    return this.state.error ? (
      <Text testID="error">{this.state.error.message}</Text>
    ) : (
      this.props.children
    )
  }
}
function fixture(overrides?: Partial<VideoEmbedInnerWebProps>) {
  const video = new FakeVideo()
  const props: VideoEmbedInnerWebProps = {
    embed: {
      $type: 'app.bsky.embed.video#view',
      cid: 'fixture',
      playlist: 'https://fixture.invalid/high.m3u8',
      thumbnail: 'https://fixture.invalid/cover.jpg',
      alt: 'example',
    },
    active: false,
    setActive: jest.fn(),
    onScreen: true,
    lastKnownTime: {current: undefined},
    onPlaybackStart: jest.fn(),
    onPlaybackProgress: jest.fn(),
    onPlaybackModeChange: jest.fn(),
    onPlaybackStateChange: jest.fn(),
    onPlaybackEnd: jest.fn(),
    ...overrides,
  }
  return {props, video}
}
function mount(props: VideoEmbedInnerWebProps, video: FakeVideo) {
  return render(
    <Boundary>
      <Web.VideoEmbedInnerWeb {...props} />
    </Boundary>,
    {
      wrapper: Wrapper,
      createNodeMock: el =>
        el.type === 'video' ? video : el.type === 'div' ? {} : null,
    },
  )
}
function media() {
  return screen.UNSAFE_root.findAllByType('video')[0]
}
async function loaded() {
  await act(async () => {
    await Promise.resolve()
  })
  expect(screen.getByTestId('loading').props.children).toBe('false')
  return FakeHls.instances.at(-1)!
}
function selectFake() {
  jest.mocked(loadHls).mockResolvedValue(FakeHls as unknown as typeof Hls)
}
const selfDescriptor = Object.getOwnPropertyDescriptor(globalThis, 'self')
const documentDescriptor = Object.getOwnPropertyDescriptor(
  globalThis,
  'document',
)
beforeEach(() => {
  jest.clearAllMocks()
  jest.mocked(loadHls).mockReset()
  mockEstimate = undefined
  mockFullscreen = false
  mockCaught = undefined
  FakeHls.instances = []
  FakeHls.isSupported.mockReturnValue(true)
  mockManagedSupport.mockReturnValue(true)
  mockStandardSupport.mockReturnValue(true)
  Object.defineProperty(globalThis, 'self', {
    configurable: true,
    value: {
      ManagedMediaSource: {isTypeSupported: mockManagedSupport},
      MediaSource: {isTypeSupported: mockStandardSupport},
    },
  })
  Object.defineProperty(globalThis, 'document', {
    configurable: true,
    value: {visibilityState: 'visible'},
  })
  local.activate('en')
})
afterEach(() => {
  if (selfDescriptor) Object.defineProperty(globalThis, 'self', selfDescriptor)
  else Reflect.deleteProperty(globalThis, 'self')
  if (documentDescriptor)
    Object.defineProperty(globalThis, 'document', documentDescriptor)
  else Reflect.deleteProperty(globalThis, 'document')
  jest.restoreAllMocks()
})

test('both platform exports retain the actual Error subclass constructors', () => {
  for (const name of [
    'HLSUnsupportedError',
    'VideoNotFoundError',
    'HLSFatalError',
  ] as const) {
    expect(Web[name]).toBe(Shared[name])
    expect(Native[name]).toBe(Shared[name])
  }
  const log = jest.spyOn(console, 'error').mockImplementation(() => {})
  render(
    <Boundary>
      <Native.VideoEmbedInnerWeb {...fixture().props} />
    </Boundary>,
    {wrapper: Wrapper},
  )
  expect(screen.getByTestId('error').props.children).toBe(
    'VideoEmbedInnerWeb may not be used on native.',
  )
  expect(loadHls).not.toHaveBeenCalled()
  log.mockRestore()
})

test('loads the actual constructor lazily, uses same codec probe, retains bandwidth, and destroys prior media on source change', async () => {
  selectFake()
  const {props, video} = fixture()
  const view = mount(props, video)
  expect(screen.getByTestId('loading').props.children).toBe('true')
  const hls = await loaded()
  expect(hls.config).toEqual({maxMaxBufferLength: 10, startLevel: -1})
  expect(hls.attachMedia).toHaveBeenCalledWith(video)
  expect(hls.loadSource).toHaveBeenCalledWith(props.embed.playlist)
  expect(hls.log).toEqual(['attach', 'load'])
  expect(mockManagedSupport.mock.calls).toEqual([
    ['video/mp4; codecs="avc1.42E01E"'],
    ['audio/mp4; codecs="mp4a.40.2"'],
  ])
  expect(mockStandardSupport).not.toHaveBeenCalled()
  hls.bandwidthEstimate = 8888
  act(() => hls.emit(Hls.Events.FRAG_LOADED))
  expect(mockEstimate).toBe(8888)
  const next: VideoEmbedInnerWebProps = {
    ...props,
    embed: {...props.embed, playlist: 'https://fixture.invalid/second.m3u8'},
  }
  view.rerender(
    <Boundary>
      <Web.VideoEmbedInnerWeb {...next} />
    </Boundary>,
  )
  expect(hls.log).toEqual(['attach', 'load', 'detach', 'destroy'])
  const second = FakeHls.instances.at(-1)!
  expect(second).not.toBe(hls)
  expect(second.config).toEqual({maxMaxBufferLength: 10, startLevel: 7})
  expect(second.bandwidthEstimate).toBe(8888)
  expect(second.loadSource).toHaveBeenCalledWith(next.embed.playlist)
  view.unmount()
  expect(second.log).toEqual(['attach', 'load', 'detach', 'destroy'])
})

test('managed codec failure throws the exact unsupported Error, and raw loader failure retains its cause', async () => {
  const log = jest.spyOn(console, 'error').mockImplementation(() => {})
  selectFake()
  mockManagedSupport.mockReturnValue(false)
  const first = fixture()
  const view = mount(first.props, first.video)
  await act(async () => {
    await Promise.resolve()
  })
  expect(mockCaught).toBeInstanceOf(Web.HLSUnsupportedError)
  expect(mockStandardSupport).not.toHaveBeenCalled()
  expect(FakeHls.instances).toHaveLength(0)
  view.unmount()
  const raw = {message: 'chunk failure', marker: Symbol('raw')}
  jest.mocked(loadHls).mockRejectedValue(raw)
  const second = fixture()
  mount(second.props, second.video)
  await act(async () => {
    await Promise.resolve()
  })
  expect(mockCaught?.message).toBe('Failed to load video player')
  expect(mockCaught?.cause).toBe(raw)
  log.mockRestore()
})

test('subtitle events retain latest cue positioning and force only showing tracks to redraw', async () => {
  selectFake()
  const {props, video} = fixture()
  video.textTracks[1].currentMode = 'hidden'
  video.textTracks[1].cues = null
  mount(props, video)
  const hls = await loaded()
  expect(mockControls.hasSubtitleTrack).toBe(false)
  act(() => hls.emit(Hls.Events.SUBTITLE_TRACKS_UPDATED, {subtitleTracks: []}))
  expect(mockControls.hasSubtitleTrack).toBe(false)
  act(() =>
    hls.emit(Hls.Events.SUBTITLE_TRACKS_UPDATED, {subtitleTracks: [{}]}),
  )
  expect(mockControls.hasSubtitleTrack).toBe(true)
  act(() => hls.emit(Hls.Events.SUBTITLE_FRAG_PROCESSED))
  expect(video.textTracks[0].cues).toEqual([
    {snapToLines: false, line: 85},
    {snapToLines: false, line: 85},
  ])
  expect(video.textTracks[0].modes).toEqual(['hidden', 'showing'])
  expect(video.textTracks[1].modes).toEqual([])
  act(() => mockControls.updateCuePositions(true))
  expect(video.textTracks[0].cues?.[0].line).toBe(70)
  video.textTracks[0].cues?.push({snapToLines: true, line: 3})
  act(() => hls.emit(Hls.Events.SUBTITLE_FRAG_PROCESSED))
  expect(video.textTracks[0].cues?.at(-1)).toEqual({
    snapToLines: false,
    line: 70,
  })
  act(() => mockControls.updateCuePositions(false))
  expect(video.textTracks[0].cues?.[0].line).toBe(85)
})

test('higher bitrate flushes distinct old audio/video fragments, then native loop and signal cleanup', async () => {
  selectFake()
  const {props, video} = fixture()
  mount(props, video)
  const hls = await loaded()
  const first = fragment(0),
    second = fragment(4),
    high = fragment(8, 1)
  expect(media().props.loop).toBe(true)
  act(() => {
    hls.emit(Hls.Events.FRAG_BUFFERED, {frag: first})
    hls.emit(Hls.Events.FRAG_BUFFERED, {frag: second})
    hls.emit(Hls.Events.FRAG_BUFFERED, {frag: high})
  })
  expect(media().props.loop).toBe(false)
  expect(video.listeners.has('ended')).toBe(true)
  hls.nextAutoLevel = NaN
  act(() => hls.emit(Hls.Events.FRAG_CHANGED, {frag: fragment(0.03, 1)}))
  expect(hls.trigger).not.toHaveBeenCalled()
  hls.nextAutoLevel = 2
  act(() => hls.emit(Hls.Events.FRAG_CHANGED, {frag: fragment(0.03, 1)}))
  expect(hls.trigger.mock.calls).toEqual([
    [Hls.Events.BUFFER_FLUSHING, {startOffset: 4, endOffset: 8, type: 'video'}],
    [Hls.Events.BUFFER_FLUSHING, {startOffset: 4, endOffset: 8, type: 'audio'}],
  ])
  expect(FakeHls.instances).toHaveLength(1)
  expect(hls.destroy).not.toHaveBeenCalled()
  video.currentTime = 20
  video.play.mockRejectedValueOnce(new Error('interrupted'))
  await act(async () => {
    video.emit('ended')
    await Promise.resolve()
  })
  expect(hls.trigger.mock.calls.slice(2)).toEqual([
    [Hls.Events.BUFFER_FLUSHING, {startOffset: 0, endOffset: 4, type: 'video'}],
    [Hls.Events.BUFFER_FLUSHING, {startOffset: 0, endOffset: 4, type: 'audio'}],
  ])
  expect(video.currentTime).toBe(0)
  expect(video.play).toHaveBeenCalledTimes(1)
  expect(media().props.loop).toBe(true)
  expect(video.signal?.aborted).toBe(true)
  expect(video.listeners.has('ended')).toBe(false)
})

test('fatal errors preserve actual subclass, cause, and exact diagnostic object including undefined fields', async () => {
  const log = jest.spyOn(console, 'error').mockImplementation(() => {})
  selectFake()
  const {props, video} = fixture()
  video.error = {code: 3, message: 'media decode'}
  video.currentTime = 5.5
  video.seeking = true
  mount(props, video)
  const hls = await loaded()
  const cause = Object.assign(new Error('decoder failed'), {code: 7})
  const frag = {...fragment(4, 2), sn: 'initSegment' as const}
  act(() =>
    hls.emit(Hls.Events.ERROR, {
      fatal: true,
      details: 'bufferAppendError',
      type: 'mediaError',
      error: cause,
      frag,
      sourceBufferName: 'audio',
    }),
  )
  expect(mockCaught).toBeInstanceOf(Web.HLSFatalError)
  const fatal =
    mockCaught as import('./VideoEmbedInnerWeb.shared').HLSFatalError
  expect(fatal.cause).toBe(cause)
  expect(fatal.detail).toBe('bufferAppendError')
  expect(fatal.type).toBe('mediaError')
  expect(fatal.diagnostics).toStrictEqual({
    hlsError: {
      detail: 'bufferAppendError',
      type: 'mediaError',
      sourceBufferName: 'audio',
      parent: undefined,
      reason: undefined,
      errorName: 'Error',
      errorCode: 7,
    },
    fragment: {
      sn: 'initSegment',
      level: 2,
      type: 'main',
      start: 4,
      duration: 4,
      cc: 0,
    },
    media: {
      errorCode: 3,
      errorMessage: 'media decode',
      readyState: 4,
      networkState: 2,
      currentTime: 5.5,
      paused: false,
      ended: false,
      seeking: true,
    },
    lifecycle: {documentVisibility: 'visible', hlsIsCurrent: true},
    playlist: props.embed.playlist,
  })
  expect(screen.getByTestId('error').props.children).toBe('decoder failed')
  log.mockRestore()
})

test('404 manifest maps to exact not-found class; nonfatal errors only log', async () => {
  const log = jest.spyOn(console, 'error').mockImplementation(() => {})
  selectFake()
  const {props, video} = fixture()
  mount(props, video)
  const hls = await loaded()
  const raw = new Error('not fatal')
  act(() =>
    hls.emit(Hls.Events.ERROR, {
      fatal: false,
      details: 'bufferAppendError',
      type: 'mediaError',
      error: raw,
    }),
  )
  expect(log).toHaveBeenCalledWith(raw)
  expect(mockCaught).toBeUndefined()
  act(() =>
    hls.emit(Hls.Events.ERROR, {
      fatal: true,
      details: 'manifestLoadError',
      type: 'networkError',
      error: new Error('404'),
      response: {code: 404},
    }),
  )
  expect(mockCaught).toBeInstanceOf(Web.VideoNotFoundError)
  expect(screen.getByTestId('error').props.children).toBe('Video not found')
  log.mockRestore()
})

test('media element callbacks preserve time, report ref, zero-volume mute, end event identity and translated alt accessibility', () => {
  jest.mocked(loadHls).mockReturnValue(new Promise(() => {}))
  const order: string[] = []
  const {props, video} = fixture({
    lastKnownTime: {current: 2.5},
    onPlaybackModeChange: jest.fn(() => order.push('mode')),
    onPlaybackStateChange: jest.fn(() => order.push('state')),
  })
  mount(props, video)
  expect(video.currentTime).toBe(2.5)
  expect(media().props).toMatchObject({
    poster: props.embed.thumbnail,
    muted: true,
    preload: 'none',
    playsInline: true,
  })
  const caption = screen.UNSAFE_root.findAllByType('figcaption')[0]
  expect(media().props['aria-labelledby']).toBe(caption.props.id)
  expect(caption.props.children).toBe('example')
  expect(screen.getByTestId('alt-badge').props.children).toBe('example')
  const sendTime = (currentTime: number, duration: number) =>
    fireEvent(media(), 'timeUpdate', {currentTarget: {currentTime, duration}})
  sendTime(1.25, Infinity)
  expect(props.onPlaybackProgress).toHaveBeenCalledWith(1.25, Infinity)
  expect(props.onPlaybackStart).toHaveBeenCalledWith(true)
  expect(props.lastKnownTime.current).toBe(1.25)
  expect(mockMetadata?.current.videoTimestampSeconds).toBe(1.25)
  sendTime(-1, NaN)
  expect(mockMetadata?.current.videoTimestampSeconds).toBe(1.25)
  expect(props.onPlaybackStart).toHaveBeenCalledTimes(1)
  order.length = 0
  fireEvent(media(), 'playing', {currentTarget: {muted: false, volume: 0}})
  expect(order).toEqual(['mode', 'state'])
  expect(props.onPlaybackModeChange).toHaveBeenLastCalledWith({
    autoplay: true,
    muted: true,
    fullscreen: false,
  })
  fireEvent(media(), 'volumeChange', {
    currentTarget: {muted: false, volume: 0.5},
  })
  expect(props.onPlaybackModeChange).toHaveBeenLastCalledWith({muted: false})
  fireEvent(media(), 'pause', {})
  expect(props.onPlaybackStateChange).toHaveBeenLastCalledWith('paused')
  fireEvent(media(), 'waiting', {})
  expect(props.onPlaybackStateChange).toHaveBeenLastCalledWith('buffering')
  const marker = {type: 'ended'}
  fireEvent(media(), 'ended', marker)
  expect(props.onPlaybackEnd).toHaveBeenCalledWith(marker)
  act(() => local.activate('de'))
  expect(screen.getByLabelText(/Eingebetteter Video-Player/)).toBeTruthy()
})
