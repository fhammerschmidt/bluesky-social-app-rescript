import {Component, createRef, type ReactNode} from 'react'
import {Text} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render, screen} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {KeepAwake} from '#/components/KeepAwake'
import * as ReportContext from '#/components/moderation/ReportDialog/ReportDialogMetadataContext'
import {GifPresentationControls} from '../GifPresentationControls'
import * as Volume from '../VideoVolumeContext'
import {TimeIndicator} from './TimeIndicator'
import {type Props, VideoEmbedInnerNative} from './VideoEmbedInnerNative'
import * as Fallback from './VideoFallback'

type NativeVideoProps = import('@bsky.app/video').BlueskyVideoViewProps
const mockTogglePlayback = jest.fn()
const mockToggleMuted = jest.fn()
const mockFullscreen = jest.fn()
const mockKeepAwake = jest.fn<void, [string]>()
let mockAutoplayDisabled = false
let mockWithinMessage = false
let mockLargeBadge = false
let mockFocused = true
let mockThemeName = 'light'
const mockLabelProps: Array<{text: string; position?: string}> = []

jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useAutoplayDisabled: () => mockAutoplayDisabled,
}))
jest.mock('#/state/preferences/LargeAltBadge', () => ({
  useLargeAltBadgeEnabled: () => mockLargeBadge,
}))
jest.mock('#/components/dms/MessageContext', () => ({
  useIsWithinMessage: () => mockWithinMessage,
}))
jest.mock('@react-navigation/native', () => ({
  useIsFocused: () => mockFocused,
}))
jest.mock('expo-keep-awake', () => ({
  useKeepAwake: (id: string) => mockKeepAwake(id),
}))
jest.mock('#/alf', () => ({
  atoms: {
    absolute: {position: 'absolute'},
    relative: {position: 'relative'},
    inset_0: {top: 0, bottom: 0, left: 0, right: 0},
    p_xs: {padding: 4},
    align_center: {alignItems: 'center'},
    justify_center: {justifyContent: 'center'},
    flex_1: {flex: 1},
    rounded_full: {borderRadius: 999},
    rounded_sm: {borderRadius: 4},
    rounded_md: {borderRadius: 8},
  },
  useTheme: () => ({
    name: mockThemeName,
    palette: {white: '#fff'},
    atoms: {
      bg: {backgroundColor: '#222'},
      bg_contrast_25: {backgroundColor: '#eee'},
      bg_contrast_975: {backgroundColor: '#111'},
      text_contrast_high: {color: '#111'},
    },
  }),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/MediaInsetBorder', () => {
  const component = () => null
  return {MediaInsetBorder: component, make: component}
})
jest.mock('#/components/AltBadgeWithDialog', () => {
  const mock = {
    AltBadgeWithDialog: (props: {text: string; position?: string}) => {
      mockLabelProps.push(props)
      const {createElement} =
        jest.requireActual<typeof import('react')>('react')
      const {Text: T} =
        jest.requireActual<typeof import('react-native')>('react-native')
      return createElement(T, {testID: 'alt-badge'}, props.text)
    },
  }
  return {...mock, make: mock.AltBadgeWithDialog}
})
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    accessibilityHint,
    style,
    onPress,
    children,
  }: {
    label: string
    accessibilityHint?: string
    style?: object
    onPress: () => void
    children: ReactNode
  }) => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(
      Pressable,
      {accessibilityLabel: label, accessibilityHint, style, onPress},
      children,
    )
  },
  ButtonIcon: () => null,
  ButtonText: ({children}: {children: ReactNode}) => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {Text: T} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(T, null, children)
  },
}))
jest.mock('#/components/video/PlayButtonIcon', () => {
  const Play = () => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(View, {testID: 'play-icon'})
  }
  return {PlayButtonIcon: Play, make: Play}
})
jest.mock('#/components/icons/SvgIconMute', () => ({
  Mute_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPause', () => ({
  Pause_Filled_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPlay', () => ({
  Play_Filled_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconSpeaker', () => ({
  SpeakerVolumeFull_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconArrowRotate', () => ({
  ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('@bsky.app/video', () => ({
  BlueskyVideoView: ({
    ref,
    ...props
  }: NativeVideoProps & {ref: React.Ref<object>}) => {
    const {createElement, useImperativeHandle} =
      jest.requireActual<typeof import('react')>('react')
    const {View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    useImperativeHandle(
      ref,
      () => ({
        togglePlayback: mockTogglePlayback,
        toggleMuted: mockToggleMuted,
        enterFullscreen: mockFullscreen,
      }),
      [],
    )
    return createElement(View, {testID: 'native-video', ...props})
  },
}))

const local = setupI18n({locale: 'en', messages: {en, de}})
function Localized({children}: {children: ReactNode}) {
  return <I18nProvider i18n={local}>{children}</I18nProvider>
}
let currentVolume: ReturnType<typeof Volume.useVideoVolumeState>
let currentMute: ReturnType<typeof Volume.useVideoMuteState>
let currentMetadata: ReturnType<
  typeof ReportContext.useReportDialogMetadataContext
>
function Probe() {
  currentVolume = Volume.useVideoVolumeState()
  currentMute = Volume.useVideoMuteState()
  currentMetadata = ReportContext.useReportDialogMetadataContext()
  return null
}
function Wrapper({children}: {children: ReactNode}) {
  return (
    <Localized>
      <Volume.Provider>
        <ReportContext.Provider>
          <Probe />
          {children}
        </ReportContext.Provider>
      </Volume.Provider>
    </Localized>
  )
}
function fixture(overrides?: Partial<Props>): Props {
  return {
    embed: {
      $type: 'app.bsky.embed.video#view',
      cid: 'fixture',
      playlist: 'https://example.test/playlist.m3u8',
      alt: 'example',
    },
    ref: createRef<{togglePlayback: () => void}>(),
    setStatus: jest.fn(),
    setIsLoading: jest.fn(),
    setIsActive: jest.fn(),
    onPlaybackStart: jest.fn(),
    onPlaybackProgress: jest.fn(),
    onPlaybackModeChange: jest.fn(),
    onError: jest.fn(),
    ...overrides,
  }
}
function nativeProps(): NativeVideoProps {
  return screen.getByTestId('native-video').props as NativeVideoProps
}
function renderNative(overrides?: Partial<Props>) {
  const props = fixture(overrides)
  return {
    ...render(<VideoEmbedInnerNative {...props} />, {wrapper: Wrapper}),
    props,
  }
}
class Boundary extends Component<{children: ReactNode}, {error: Error | null}> {
  state = {error: null as Error | null}
  static getDerivedStateFromError(error: Error) {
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

beforeEach(() => {
  jest.clearAllMocks()
  mockAutoplayDisabled = false
  mockWithinMessage = false
  mockLargeBadge = false
  mockFocused = true
  mockThemeName = 'light'
  mockLabelProps.length = 0
  local.activate('en')
})

test('video and report contexts retain independent state, native update functions and metadata identity', () => {
  const {rerender} = render(<Probe />, {wrapper: Wrapper})
  const metadata = currentMetadata
  const setMute = currentMute[1]
  const setVolume = currentVolume[1]
  expect(currentMute[0]).toBe(true)
  expect(currentVolume[0]).toBe(1)
  expect(metadata?.current).toEqual({})
  act(() => {
    setMute(prev => !prev)
    setVolume(prev => prev / 2)
  })
  expect(currentMute[0]).toBe(false)
  expect(currentVolume[0]).toBe(0.5)
  expect(currentMetadata).toBe(metadata)
  rerender(<Probe />)
  expect(currentMute[1]).toBe(setMute)
  expect(currentVolume[1]).toBe(setVolume)
  expect(currentMetadata).toBe(metadata)
})

test('native player forwards refs and event order with manual versus autoplay playback mode', () => {
  const order: string[] = []
  const ref = createRef<{togglePlayback: () => void}>()
  const onPlaybackModeChange = jest.fn<
    void,
    [Partial<import('#/lib/media/video/videoFeedFeedback').VideoWatchMode>]
  >(() => order.push('mode'))
  const setStatus = jest.fn<void, ['playing' | 'paused']>(() =>
    order.push('status'),
  )
  const {props} = renderNative({ref, onPlaybackModeChange, setStatus})
  expect(nativeProps()).toMatchObject({
    url: 'https://example.test/playlist.m3u8',
    autoplay: true,
    beginMuted: true,
    accessibilityLabel: 'Video: example',
    accessibilityHint: '',
  })
  fireEvent(screen.getByTestId('native-video'), 'activeChange', {
    nativeEvent: {isActive: true},
  })
  fireEvent(screen.getByTestId('native-video'), 'loadingChange', {
    nativeEvent: {isLoading: false},
  })
  expect(props.setIsActive).toHaveBeenLastCalledWith(true)
  expect(props.setIsLoading).toHaveBeenLastCalledWith(false)
  act(() => ref.current?.togglePlayback())
  expect(mockTogglePlayback).toHaveBeenCalledTimes(1)
  fireEvent(screen.getByTestId('native-video'), 'statusChange', {
    nativeEvent: {status: 'playing'},
  })
  expect(order).toEqual(['mode', 'status'])
  expect(onPlaybackModeChange).toHaveBeenCalledWith({
    autoplay: false,
    muted: true,
    fullscreen: false,
  })
  expect(mockKeepAwake).toHaveBeenCalledTimes(1)
  fireEvent.press(screen.getByLabelText('Pause'))
  expect(mockTogglePlayback).toHaveBeenCalledTimes(2)
  fireEvent(screen.getByTestId('native-video'), 'mutedChange', {
    nativeEvent: {isMuted: false},
  })
  expect(currentMute[0]).toBe(false)
  expect(onPlaybackModeChange).toHaveBeenLastCalledWith({muted: false})
  fireEvent.press(screen.getByLabelText('Mute'))
  expect(mockToggleMuted).toHaveBeenCalledTimes(1)
  fireEvent(screen.getByTestId('native-video'), 'fullscreenChange', {
    nativeEvent: {isFullscreen: true},
  })
  expect(onPlaybackModeChange).toHaveBeenLastCalledWith({fullscreen: true})
  fireEvent.press(screen.getByLabelText('Video'))
  expect(mockFullscreen).toHaveBeenCalledWith(true)
  fireEvent(screen.getByTestId('native-video'), 'statusChange', {
    nativeEvent: {status: 'paused'},
  })
  fireEvent(screen.getByTestId('native-video'), 'statusChange', {
    nativeEvent: {status: 'playing'},
  })
  expect(onPlaybackModeChange).toHaveBeenLastCalledWith({
    autoplay: true,
    muted: false,
    fullscreen: true,
  })
  expect(screen.getByTestId('alt-badge').props.children).toBe('example')
  expect(mockLabelProps.at(-1)).toMatchObject({
    text: 'example',
    position: 'top-right',
  })
})

test('playback timestamps keep an actual report ref and reject nonfinite/negative progress', () => {
  const {props} = renderNative()
  const send = (timeRemaining: number, duration?: number) =>
    fireEvent(screen.getByTestId('native-video'), 'timeRemainingChange', {
      nativeEvent: {timeRemaining, duration},
    })
  send(100)
  expect(props.onPlaybackProgress).toHaveBeenLastCalledWith(0, undefined)
  expect(props.onPlaybackStart).not.toHaveBeenCalled()
  send(99.96, 101)
  expect(props.onPlaybackStart).not.toHaveBeenCalled()
  send(99.9, 101)
  expect(props.onPlaybackStart).toHaveBeenCalledWith(true)
  send(97, 101)
  expect(props.onPlaybackStart).toHaveBeenCalledTimes(1)
  expect(props.onPlaybackProgress).toHaveBeenLastCalledWith(3, 101)
  expect(currentMetadata?.current.videoTimestampSeconds).toBe(3)
  const progressCount = jest.mocked(props.onPlaybackProgress).mock.calls.length
  send(NaN)
  send(-1)
  send(Infinity)
  expect(props.onPlaybackProgress).toHaveBeenCalledTimes(progressCount)
  expect(currentMetadata?.current.videoTimestampSeconds).toBe(3)
  send(101, 101)
  expect(props.onPlaybackProgress).toHaveBeenLastCalledWith(0, 101)
  expect(currentMetadata?.current.videoTimestampSeconds).toBe(0)
})

test('GIFs stay muted on begin and do not write mute preference or report timestamps', () => {
  const embed = {...fixture().embed, presentation: 'gif' as const, alt: ''}
  const {props} = renderNative({embed})
  expect(nativeProps()).toMatchObject({
    beginMuted: true,
    accessibilityLabel: 'Video',
  })
  expect(screen.getByLabelText('Play GIF')).toBeTruthy()
  expect(screen.queryByTestId('alt-badge')).toBeNull()
  fireEvent(screen.getByTestId('native-video'), 'mutedChange', {
    nativeEvent: {isMuted: false},
  })
  expect(props.onPlaybackModeChange).toHaveBeenCalledWith({muted: false})
  expect(currentMute[0]).toBe(true)
  fireEvent(screen.getByTestId('native-video'), 'timeRemainingChange', {
    nativeEvent: {timeRemaining: 3},
  })
  fireEvent(screen.getByTestId('native-video'), 'timeRemainingChange', {
    nativeEvent: {timeRemaining: 1},
  })
  expect(props.onPlaybackProgress).toHaveBeenLastCalledWith(2, undefined)
  expect(currentMetadata?.current).toEqual({})
})

test.each([
  {disabled: true, within: false, muted: false},
  {disabled: false, within: true, muted: true},
])('autoplay policy $disabled/$within', ({disabled, within, muted}) => {
  mockAutoplayDisabled = disabled
  mockWithinMessage = within
  renderNative()
  expect(nativeProps()).toMatchObject({autoplay: false, beginMuted: muted})
})

test('native error is reported to caller before throwing to the surrounding boundary', () => {
  const log = jest.spyOn(console, 'error').mockImplementation(() => {})
  const props = fixture()
  render(
    <Boundary>
      <VideoEmbedInnerNative {...props} />
    </Boundary>,
    {wrapper: Wrapper},
  )
  fireEvent(screen.getByTestId('native-video'), 'error', {
    nativeEvent: {error: 'decoder error'},
  })
  expect(props.onError).toHaveBeenCalledWith('decoder error')
  expect(screen.getByTestId('error').props.children).toBe('decoder error')
  log.mockRestore()
})

test('countdown preserves fractional formatting and actual translated plural labels', () => {
  const {rerender} = render(<TimeIndicator time={1} />, {wrapper: Localized})
  expect(screen.getByText('0:01')).toBeTruthy()
  expect(screen.getByLabelText('Time remaining: 1 second')).toBeTruthy()
  rerender(<TimeIndicator time={61.5} />)
  expect(screen.getByText('1:1.5')).toBeTruthy()
  expect(screen.getByLabelText('Time remaining: 61.5 seconds')).toBeTruthy()
  act(() => local.activate('de'))
  expect(screen.getByText('1:1.5')).toBeTruthy()
  expect(screen.getByLabelText(/Sekunden/)).toBeTruthy()
  rerender(<TimeIndicator time={NaN} />)
  expect(screen.queryByText('1:1.5')).toBeNull()
})

test('GIF controls display play/loading/alt and fallback retry preserves its action', () => {
  const onPress = jest.fn()
  mockLargeBadge = true
  const {rerender} = render(
    <GifPresentationControls
      onPress={onPress}
      isPlaying={false}
      altText="alt"
    />,
    {wrapper: Localized},
  )
  expect(screen.getByTestId('play-icon')).toBeTruthy()
  expect(screen.getByTestId('alt-badge').props.children).toBe('alt')
  fireEvent.press(screen.getByLabelText('Play GIF'))
  expect(onPress).toHaveBeenCalledTimes(1)
  rerender(<GifPresentationControls onPress={onPress} isPlaying isLoading />)
  expect(screen.queryByTestId('play-icon')).toBeNull()
  expect(screen.queryByTestId('alt-badge')).toBeNull()
  expect(screen.getByLabelText('Pause GIF')).toBeTruthy()
  rerender(
    <Fallback.Container>
      <Fallback.Text>fallback</Fallback.Text>
      <Fallback.RetryButton onPress={onPress} />
    </Fallback.Container>,
  )
  expect(screen.getByText('fallback')).toBeTruthy()
  fireEvent.press(screen.getByLabelText('Retry'))
  expect(onPress).toHaveBeenCalledTimes(2)
})

test('keep-awake hook is gated by focused/enabled state and preserves a unique id', () => {
  const {rerender} = render(<KeepAwake enabled={false} />)
  expect(mockKeepAwake).not.toHaveBeenCalled()
  mockFocused = false
  rerender(<KeepAwake />)
  expect(mockKeepAwake).not.toHaveBeenCalled()
  mockFocused = true
  rerender(<KeepAwake />)
  expect(mockKeepAwake).toHaveBeenCalledTimes(1)
  expect(typeof mockKeepAwake.mock.lastCall?.[0]).toBe('string')
  const id = mockKeepAwake.mock.lastCall?.[0]
  rerender(<KeepAwake enabled />)
  expect(mockKeepAwake.mock.lastCall?.[0]).toBe(id)
})

test('web native-player fallback errors without installing the native video', () => {
  const Web = jest.requireActual<typeof import('./VideoEmbedInnerNative')>(
    './VideoEmbedInnerNative.web.res.js',
  ).VideoEmbedInnerNative
  const log = jest.spyOn(console, 'error').mockImplementation(() => {})
  render(
    <Boundary>
      <Web {...fixture()} />
    </Boundary>,
    {wrapper: Wrapper},
  )
  expect(screen.getByTestId('error').props.children).toBe(
    'VideoEmbedInnerNative may not be used on web.',
  )
  expect(screen.queryByTestId('native-video')).toBeNull()
  log.mockRestore()
})
