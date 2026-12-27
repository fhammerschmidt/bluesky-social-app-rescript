import {Component, type ReactNode, type RefObject} from 'react'
import {Text} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render, screen} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type Props as ScrubberProps} from './Scrubber'
import {type ControlsProps} from './VideoControls.shared'
import {type Props as VolumeProps} from './VolumeControl'

const {Controls} = jest.requireActual<typeof import('./VideoControls')>(
  './VideoControls.res.js',
)

type Player = ReturnType<typeof import('./videoElement').useVideoElement>
let mockPlayer: Player
let mockAutoplayDisabled = false
let mockWithinMessage = false
let mockSubtitles = false
let mockFirefox = false
let mockMobileIos = false
let mockTouch = false
let mockFullscreen = false
let mockScrubber: ScrubberProps
let mockVolume: VolumeProps
let mockGif: {
  isPlaying: boolean
  isLoading?: boolean
  altText?: string
  onPress: () => void
}
const mockSetSubtitles = jest.fn<void, [boolean]>()
const mockToggleFullscreen = jest.fn()

jest.mock('./videoElement', () => ({useVideoElement: () => mockPlayer}))
jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useAutoplayDisabled: () => mockAutoplayDisabled,
  useSubtitlesEnabled: () => mockSubtitles,
  useSetSubtitlesEnabled: () => mockSetSubtitles,
}))
jest.mock('#/components/dms/MessageContext', () => ({
  useIsWithinMessage: () => mockWithinMessage,
}))
jest.mock('#/components/hooks/useFullscreen', () => ({
  useFullscreen: () => [mockFullscreen, mockToggleFullscreen],
}))
jest.mock('#/env', () => ({
  get IS_WEB_FIREFOX() {
    return mockFirefox
  },
  get IS_WEB_MOBILE_IOS() {
    return mockMobileIos
  },
  get IS_WEB_TOUCH_DEVICE() {
    return mockTouch
  },
}))
jest.mock('#/alf', () => ({
  atoms: {
    absolute: {position: 'absolute'},
    inset_0: {top: 0, bottom: 0, left: 0, right: 0},
    flex_1: {flex: 1},
    flex_shrink_0: {flexShrink: 0},
    w_full: {width: '100%'},
    px_xs: {paddingHorizontal: 4},
    pb_sm: {paddingBottom: 8},
    gap_sm: {gap: 8},
    flex_row: {flexDirection: 'row'},
    align_center: {alignItems: 'center'},
    justify_center: {justifyContent: 'center'},
  },
  web: (style: object) => style,
  useTheme: () => ({palette: {white: '#fff'}}),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Loader', () => ({
  Loader: () => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(View, {testID: 'loader'})
  },
}))
jest.mock('#/components/icons/SvgIconArrowsDiagonal', () => ({
  ArrowsDiagonalIn_Stroke2_Corner0_Rounded: () => null,
  ArrowsDiagonalOut_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconCC', () => ({
  CC_Filled_Corner0_Rounded: () => null,
  CC_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPause', () => ({
  Pause_Filled_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPlay', () => ({
  Play_Filled_Corner0_Rounded: () => null,
}))
jest.mock('./ControlButton', () => {
  const button = ({
    active,
    activeLabel,
    inactiveLabel,
    onPress,
  }: {
    active: boolean
    activeLabel: string
    inactiveLabel: string
    onPress: () => void
  }) => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(Pressable, {
      accessibilityRole: 'button',
      accessibilityLabel: active ? activeLabel : inactiveLabel,
      onPress,
    })
  }
  return {ControlButton: button, make: button}
})
jest.mock('./Scrubber', () => {
  const scrubber = (props: ScrubberProps) => {
    mockScrubber = props
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(View, {testID: 'scrubber'})
  }
  return {Scrubber: scrubber, make: scrubber}
})
jest.mock('./VolumeControl', () => {
  const volume = (props: VolumeProps) => {
    mockVolume = props
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(View, {testID: 'volume'})
  }
  return {VolumeControl: volume, make: volume}
})
jest.mock('../../GifPresentationControls', () => {
  const gif = (props: typeof mockGif) => {
    mockGif = props
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(View, {testID: 'gif'})
  }
  return {GifPresentationControls: gif, make: gif}
})
jest.mock('../TimeIndicator', () => {
  const time = ({time}: {time: number}) => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {Text: T} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(T, {testID: 'remaining'}, String(time))
  }
  return {TimeIndicator: time, make: time}
})

const local = setupI18n({locale: 'en', messages: {en, de}})
function Localized({children}: {children: ReactNode}) {
  return <I18nProvider i18n={local}>{children}</I18nProvider>
}
type FakeVideo = {
  currentTime: number
  duration: number
  fastSeek?: jest.Mock<void, [number]>
}
type FakeHls = {config: {maxMaxBufferLength: number}; subtitleTrack: number}
function fixture(overrides?: Partial<ControlsProps>) {
  const video: FakeVideo = {currentTime: 20, duration: 60}
  const hls: FakeHls = {config: {maxMaxBufferLength: 0}, subtitleTrack: -1}
  const props: ControlsProps = {
    videoRef: {current: video} as unknown as RefObject<HTMLVideoElement | null>,
    hlsRef: {current: hls} as unknown as ControlsProps['hlsRef'],
    active: true,
    setActive: jest.fn(),
    focused: false,
    setFocused: jest.fn(),
    onScreen: true,
    fullscreenRef: {current: null},
    hlsLoading: false,
    hasSubtitleTrack: true,
    isGif: false,
    updateCuePositions: jest.fn(),
    ...overrides,
  }
  return {props, video, hls}
}
function overlay() {
  return screen.UNSAFE_root.findAllByType('div')[0]
}
function button(name: string) {
  return screen.getByRole('button', {name})
}
const documentDescriptor = Object.getOwnPropertyDescriptor(
  globalThis,
  'document',
)
let mockDocument: EventTarget & {
  documentElement: {style: {scrollbarGutter: string; removeProperty: jest.Mock}}
}
beforeEach(() => {
  jest.clearAllMocks()
  mockPlayer = {
    play: jest.fn(),
    pause: jest.fn(),
    togglePlayPause: jest.fn(),
    changeMuted: jest.fn(),
    playing: false,
    muted: true,
    currentTime: 20,
    duration: 60,
    buffering: false,
    error: false,
    canPlay: false,
  }
  mockAutoplayDisabled = false
  mockWithinMessage = false
  mockSubtitles = false
  mockFirefox = false
  mockMobileIos = false
  mockTouch = false
  mockFullscreen = false
  mockDocument = Object.assign(new EventTarget(), {
    documentElement: {style: {scrollbarGutter: '', removeProperty: jest.fn()}},
  })
  Object.defineProperty(globalThis, 'document', {
    configurable: true,
    value: mockDocument,
  })
  local.activate('en')
})
afterEach(() => {
  if (documentDescriptor)
    Object.defineProperty(globalThis, 'document', documentDescriptor)
  else Reflect.deleteProperty(globalThis, 'document')
  jest.useRealTimers()
})

test('visibility and focus control playback, buffering quality and subtitle track', () => {
  const {props, hls} = fixture({active: false})
  const {rerender} = render(<Controls {...props} />, {wrapper: Localized})
  expect(mockPlayer.pause).toHaveBeenCalledTimes(1)
  expect(props.setFocused).toHaveBeenCalledWith(false)
  expect(hls.config.maxMaxBufferLength).toBe(10)
  expect(hls.subtitleTrack).toBe(-1)
  rerender(<Controls {...props} active focused />)
  expect(mockPlayer.play).toHaveBeenCalledTimes(1)
  expect(hls.config.maxMaxBufferLength).toBe(30)
  mockSubtitles = true
  mockPlayer.canPlay = true
  rerender(<Controls {...props} active focused />)
  expect(hls.subtitleTrack).toBe(0)
  rerender(<Controls {...props} active focused hasSubtitleTrack={false} />)
  expect(hls.subtitleTrack).toBe(-1)
  rerender(<Controls {...props} active onScreen={false} />)
  expect(mockPlayer.pause).toHaveBeenCalledTimes(2)
  expect(hls.config.maxMaxBufferLength).toBe(10)
})

test.each([
  {disabled: true, within: false},
  {disabled: false, within: true},
])(
  'autoplay blocked by preference or message context $disabled/$within',
  ({disabled, within}) => {
    mockAutoplayDisabled = disabled
    mockWithinMessage = within
    const {props} = fixture()
    const {rerender} = render(<Controls {...props} />, {wrapper: Localized})
    expect(mockPlayer.play).not.toHaveBeenCalled()
    fireEvent.press(button('Unmute video'))
    expect(props.setFocused).toHaveBeenCalledWith(true)
    expect(mockPlayer.play).toHaveBeenCalledTimes(1)
    rerender(<Controls {...props} focused />)
    fireEvent.press(button('Play video'))
    expect(mockPlayer.togglePlayPause).toHaveBeenCalledTimes(1)
  },
)

test('seek lifecycle uses native fastSeek receiver, clamping, and resumes only previously playing media', () => {
  mockPlayer.playing = true
  const {props, video} = fixture({active: false})
  video.fastSeek = jest.fn(function (this: FakeVideo, time: number) {
    expect(this).toBe(video)
    video.currentTime = time
  })
  render(<Controls {...props} />, {wrapper: Localized})
  jest.mocked(mockPlayer.pause).mockClear()
  act(() => {
    mockScrubber.onSeekStart()
    mockScrubber.onSeek(25)
    mockScrubber.onSeekEnd()
  })
  expect(props.setActive).toHaveBeenCalledTimes(1)
  expect(props.setFocused).toHaveBeenCalledWith(true)
  expect(mockPlayer.pause).toHaveBeenCalledTimes(1)
  expect(video.fastSeek).toHaveBeenCalledWith(25)
  expect(mockPlayer.play).toHaveBeenCalledTimes(1)
  video.currentTime = 2
  act(() => mockScrubber.seekLeft())
  expect(video.fastSeek).toHaveBeenLastCalledWith(0)
  video.currentTime = 58
  act(() => mockScrubber.seekRight())
  expect(video.fastSeek).toHaveBeenLastCalledWith(60)
  video.duration = NaN
  act(() => mockScrubber.seekRight())
  expect(video.fastSeek).toHaveBeenLastCalledWith(0)
})

test('Firefox uses direct currentTime and paused media stays paused after seek', () => {
  mockFirefox = true
  const {props, video} = fixture()
  video.fastSeek = jest.fn()
  render(<Controls {...props} />, {wrapper: Localized})
  jest.mocked(mockPlayer.play).mockClear()
  act(() => {
    mockScrubber.onSeekStart()
    mockScrubber.onSeek(32)
    mockScrubber.onSeekEnd()
  })
  expect(video.currentTime).toBe(32)
  expect(video.fastSeek).not.toHaveBeenCalled()
  expect(mockPlayer.play).not.toHaveBeenCalled()
})

test('keyboard and pointer interaction controls subtitle cue position and visibility', () => {
  jest.useFakeTimers()
  mockPlayer.playing = true
  const {props} = fixture()
  render(<Controls {...props} />, {wrapper: Localized})
  expect(props.updateCuePositions).toHaveBeenLastCalledWith(false)
  expect(screen.getByTestId('remaining').props.children).toBe('40')
  fireEvent(overlay(), 'pointerEnter', {pointerType: 'mouse'})
  expect(props.updateCuePositions).toHaveBeenLastCalledWith(true)
  fireEvent(overlay(), 'focus', {})
  fireEvent(overlay(), 'keyDown', {})
  fireEvent(overlay(), 'pointerLeave', {pointerType: 'mouse'})
  expect(props.updateCuePositions).toHaveBeenLastCalledWith(true)
  fireEvent(overlay(), 'blur', {})
  expect(props.updateCuePositions).toHaveBeenLastCalledWith(false)
  const stopPropagation = jest.fn()
  fireEvent(overlay(), 'click', {stopPropagation})
  expect(stopPropagation).toHaveBeenCalledTimes(1)
  fireEvent(overlay(), 'pointerEnter', {pointerType: 'touch'})
  fireEvent(overlay(), 'pointerLeave', {pointerType: 'touch'})
  act(() => jest.advanceTimersByTime(2999))
  expect(props.updateCuePositions).toHaveBeenLastCalledWith(true)
  act(() => jest.advanceTimersByTime(1))
  expect(props.updateCuePositions).toHaveBeenLastCalledWith(false)
  act(() => mockVolume.onHover())
  expect(screen.queryByTestId('scrubber')).toBeNull()
  act(() => mockVolume.onEndHover())
  expect(screen.getByTestId('scrubber')).toBeTruthy()
})

test('fullscreen and captions focus before action, translate labels, and remove scrollbar override', () => {
  const {props} = fixture()
  const {rerender} = render(<Controls {...props} />, {wrapper: Localized})
  fireEvent.press(button('Enable captions'))
  expect(props.setFocused).toHaveBeenLastCalledWith(true)
  expect(mockSetSubtitles).toHaveBeenCalledWith(true)
  fireEvent.press(button('Enter fullscreen'))
  expect(mockToggleFullscreen).toHaveBeenCalledTimes(1)
  mockFullscreen = true
  mockSubtitles = true
  rerender(<Controls {...props} />)
  expect(mockDocument.documentElement.style.scrollbarGutter).toBe('unset')
  expect(button('Exit fullscreen')).toBeTruthy()
  expect(button('Disable captions')).toBeTruthy()
  act(() => local.activate('de'))
  expect(screen.getByRole('button', {name: /Vollbild/})).toBeTruthy()
  mockFullscreen = false
  rerender(<Controls {...props} />)
  expect(
    mockDocument.documentElement.style.removeProperty,
  ).toHaveBeenCalledWith('scrollbar-gutter')
})

test('GIFs use their own presentation and autoplay offscreen; regular error/loading overlay remains separate', () => {
  const {props} = fixture({
    isGif: true,
    onScreen: false,
    altText: 'example',
    hlsLoading: true,
  })
  const {rerender} = render(<Controls {...props} />, {wrapper: Localized})
  expect(mockPlayer.play).toHaveBeenCalledTimes(1)
  expect(screen.getByTestId('gif')).toBeTruthy()
  expect(mockGif).toMatchObject({
    isPlaying: false,
    isLoading: true,
    altText: 'example',
  })
  act(() => mockGif.onPress())
  expect(props.setFocused).toHaveBeenCalledWith(true)
  expect(mockPlayer.togglePlayPause).toHaveBeenCalledTimes(1)
  mockPlayer.error = true
  mockPlayer.buffering = true
  rerender(<Controls {...props} isGif={false} />)
  expect(screen.getByTestId('loader')).toBeTruthy()
  expect(screen.getByText('An error occurred')).toBeTruthy()
})

class Boundary extends Component<{children: ReactNode}, {error: Error | null}> {
  state = {error: null as Error | null}
  static getDerivedStateFromError(error: Error) {
    return {error}
  }
  render() {
    return this.state.error ? (
      <Text testID="native-error">{this.state.error.message}</Text>
    ) : (
      this.props.children
    )
  }
}
test('native fallback throws the original error without web player hooks', () => {
  const Native = jest.requireActual<typeof import('./VideoControls')>(
    './VideoControls.native.res.js',
  ).Controls
  const log = jest.spyOn(console, 'error').mockImplementation(() => {})
  render(
    <Boundary>
      <Native {...fixture().props} />
    </Boundary>,
    {wrapper: Localized},
  )
  expect(screen.getByTestId('native-error').props.children).toBe(
    'VideoWebControls may not be used on native.',
  )
  expect(mockPlayer.play).not.toHaveBeenCalled()
  log.mockRestore()
})
