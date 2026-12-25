import {type RefObject} from 'react'
import {act, renderHook} from '@testing-library/react-native'

import {useFullscreen} from '#/components/hooks/useFullscreen'
import {
  Provider as VolumeProvider,
  useVideoVolumeState,
} from '../VideoVolumeContext'
import * as Bandwidth from './bandwidthEstimate'
import {useVideoElement} from './web-controls/videoElement'

type Listener = () => void | Promise<void>
let mockWeb = true
let mockFirefox = false
let mockSafari = false
const mockWarn = jest.fn()
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_WEB_FIREFOX() {
    return mockFirefox
  },
  get IS_WEB_SAFARI() {
    return mockSafari
  },
}))
jest.mock('#/logger', () => ({
  logger: {warn: (...args: unknown[]) => mockWarn(...args)},
}))

class FakeVideo {
  currentTime = 0
  duration = NaN
  muted = true
  paused = true
  ended = false
  volume = 0.4
  readyState = 4
  readonly listeners = new Map<string, Listener>()
  readonly log: string[] = []
  signal?: AbortSignal
  play = jest.fn(function (this: FakeVideo): Promise<void> | undefined {
    this.log.push('play')
    return Promise.resolve()
  })
  pause = jest.fn(function (this: FakeVideo) {
    this.log.push('pause')
  })
  addEventListener(
    name: string,
    callback: Listener,
    options: {signal: AbortSignal},
  ) {
    this.log.push(name)
    this.signal = options.signal
    this.listeners.set(name, callback)
    options.signal.addEventListener('abort', () => this.listeners.delete(name))
  }
  emit(name: 'canplay'): Promise<void> | undefined
  emit(name: string): void
  emit(name: string) {
    return this.listeners.get(name)?.()
  }
}
function mediaHook(video: FakeVideo | null) {
  const ref = {current: video} as unknown as RefObject<HTMLVideoElement | null>
  const rendered = renderHook(
    () => ({player: useVideoElement(ref), volume: useVideoVolumeState()}),
    {wrapper: VolumeProvider},
  )
  return {...rendered, ref}
}
const mediaDescriptor = Object.getOwnPropertyDescriptor(
  globalThis,
  'HTMLMediaElement',
)
const documentDescriptor = Object.getOwnPropertyDescriptor(
  globalThis,
  'document',
)
const scrollYDescriptor = Object.getOwnPropertyDescriptor(window, 'scrollY')
const scrollToDescriptor = Object.getOwnPropertyDescriptor(window, 'scrollTo')
function restore(
  object: object,
  key: string,
  descriptor: PropertyDescriptor | undefined,
) {
  if (descriptor) Object.defineProperty(object, key, descriptor)
  else Reflect.deleteProperty(object, key)
}

beforeEach(() => {
  mockWeb = true
  mockFirefox = false
  mockSafari = false
  mockWarn.mockReset()
  Object.defineProperty(globalThis, 'HTMLMediaElement', {
    configurable: true,
    value: {HAVE_FUTURE_DATA: 3},
  })
})
afterEach(() => {
  restore(globalThis, 'HTMLMediaElement', mediaDescriptor)
  restore(globalThis, 'document', documentDescriptor)
  restore(window, 'scrollY', scrollYDescriptor)
  restore(window, 'scrollTo', scrollToDescriptor)
  jest.useRealTimers()
})

test('registers media events in native order, updates actual state, cleans the same signal, and preserves callbacks', () => {
  jest.useFakeTimers()
  const video = new FakeVideo()
  video.currentTime = 1.234
  video.duration = 20.999
  const {result, rerender, unmount} = mediaHook(video)
  const {play, pause, togglePlayPause, changeMuted} = result.current.player
  expect(video.log).toEqual([
    'timeupdate',
    'durationchange',
    'play',
    'pause',
    'volumechange',
    'error',
    'canplay',
    'canplaythrough',
    'waiting',
    'playing',
    'stalled',
    'ended',
  ])
  expect(result.current.player).toMatchObject({
    playing: false,
    muted: true,
    currentTime: 1.23,
    duration: 21,
    buffering: false,
    error: false,
    canPlay: false,
  })
  expect(video.volume).toBe(1)
  act(() => result.current.volume[1](0.7))
  expect(video.volume).toBe(0.7)
  video.currentTime = 4.567
  video.duration = Infinity
  act(() => {
    video.emit('timeupdate')
    video.emit('durationchange')
    video.emit('play')
  })
  expect(result.current.player).toMatchObject({
    currentTime: 4.57,
    duration: Infinity,
    playing: true,
  })
  act(() => changeMuted(prev => !prev))
  expect(video.muted).toBe(false)
  act(() => {
    video.emit('volumechange')
    video.emit('error')
  })
  expect(result.current.player).toMatchObject({muted: false, error: true})
  act(() => video.emit('waiting'))
  act(() => jest.advanceTimersByTime(499))
  expect(result.current.player.buffering).toBe(false)
  act(() => video.emit('stalled'))
  act(() => jest.advanceTimersByTime(499))
  expect(result.current.player.buffering).toBe(false)
  act(() => jest.advanceTimersByTime(1))
  expect(result.current.player.buffering).toBe(true)
  act(() => video.emit('playing'))
  expect(result.current.player).toMatchObject({buffering: false, error: false})
  act(() => {
    video.emit('error')
    video.emit('ended')
  })
  expect(result.current.player).toMatchObject({
    playing: false,
    buffering: false,
    error: false,
  })
  rerender({})
  expect(result.current.player).toMatchObject({
    play,
    pause,
    togglePlayPause,
    changeMuted,
  })
  act(() => video.emit('waiting'))
  expect(jest.getTimerCount()).toBeGreaterThan(0)
  unmount()
  expect(video.signal?.aborted).toBe(true)
  expect(video.listeners.size).toBe(0)
  expect(jest.getTimerCount()).toBe(0)
})

test('Safari progress clears a spurious stalled buffering timer', () => {
  jest.useFakeTimers()
  mockSafari = true
  const video = new FakeVideo()
  const {result} = mediaHook(video)
  act(() => video.emit('stalled'))
  act(() => jest.advanceTimersByTime(500))
  expect(result.current.player.buffering).toBe(true)
  video.currentTime = 1.1
  act(() => video.emit('timeupdate'))
  expect(result.current.player).toMatchObject({
    buffering: false,
    currentTime: 1.1,
  })
  act(() => video.emit('stalled'))
  act(() => video.emit('timeupdate'))
  act(() => jest.advanceTimersByTime(500))
  expect(result.current.player.buffering).toBe(false)
})

test('queues playback until ready, preserves original rejection identity and suppresses only known errors', async () => {
  const video = new FakeVideo()
  video.ended = true
  video.currentTime = 4
  video.readyState = 2
  const {result} = mediaHook(video)
  act(() => result.current.player.play())
  expect(video.currentTime).toBe(0)
  expect(video.play).not.toHaveBeenCalled()
  const allowed = new Error('The request is not allowed by the user agent')
  video.play.mockRejectedValueOnce(allowed)
  await act(async () => video.emit('canplay'))
  expect(video.play).toHaveBeenCalledTimes(1)
  expect(result.current.player.canPlay).toBe(true)
  await act(async () => video.emit('canplay'))
  expect(video.play).toHaveBeenCalledTimes(1)
  act(() => result.current.player.togglePlayPause())
  const raw = {message: 'unexpected', marker: Symbol('reason')}
  video.play.mockRejectedValueOnce(raw)
  await act(async () => {
    await expect(video.emit('canplay')).rejects.toBe(raw)
  })
  video.play.mockReturnValueOnce(undefined)
  await act(async () => video.emit('canplay'))
  expect(video.play).toHaveBeenCalledTimes(3)
  act(() => result.current.player.play())
  act(() => result.current.player.pause())
  await act(async () => video.emit('canplay'))
  expect(video.pause).toHaveBeenCalledTimes(1)
  expect(video.play).toHaveBeenCalledTimes(3)
  video.readyState = 4
  video.play.mockRejectedValueOnce(
    new Error('The play() request was interrupted by a call to pause()'),
  )
  await act(async () => {
    result.current.player.play()
    await Promise.resolve()
  })
  expect(mockWarn).not.toHaveBeenCalled()
  video.play.mockRejectedValueOnce(raw)
  await act(async () => {
    result.current.player.play()
    await Promise.resolve()
  })
  expect(mockWarn).toHaveBeenCalledWith('Error playing video:', {message: raw})
})

test('absent media ref leaves controls inert and starts no listeners', () => {
  const {result} = mediaHook(null)
  act(() => {
    result.current.player.play()
    result.current.player.pause()
    result.current.player.togglePlayPause()
    result.current.player.changeMuted(false)
  })
  expect(result.current.player).toMatchObject({
    playing: false,
    duration: 0,
    currentTime: 0,
    muted: true,
    canPlay: false,
  })
})

test('bandwidth estimate retains actual values and ignores NaN', () => {
  expect(Bandwidth.get()).toBeUndefined()
  Bandwidth.set(NaN)
  expect(Bandwidth.get()).toBeUndefined()
  Bandwidth.set(2_345.67)
  expect(Bandwidth.get()).toBe(2_345.67)
  Bandwidth.set(NaN)
  expect(Bandwidth.get()).toBe(2_345.67)
  Bandwidth.set(Infinity)
  expect(Bandwidth.get()).toBe(Infinity)
  Bandwidth.set(-0)
  expect(Object.is(Bandwidth.get(), -0)).toBe(true)
})

function fullscreenEnvironment() {
  const doc = Object.assign(new EventTarget(), {
    fullscreenElement: null as object | null,
    exitFullscreen: jest.fn(() => Promise.resolve()),
  })
  const node = {requestFullscreen: jest.fn(() => Promise.resolve())}
  const ref = {current: node} as unknown as RefObject<HTMLElement | null>
  const scrollTo = jest.fn()
  Object.defineProperty(globalThis, 'document', {
    configurable: true,
    value: doc,
  })
  Object.defineProperty(window, 'scrollY', {configurable: true, value: 123})
  Object.defineProperty(window, 'scrollTo', {
    configurable: true,
    value: scrollTo,
  })
  const dispatch = (fullscreen: boolean) => {
    doc.fullscreenElement = fullscreen ? node : null
    doc.dispatchEvent(new Event('fullscreenchange'))
  }
  return {doc, node, ref, scrollTo, dispatch}
}

test.each([
  {firefox: false, safari: false, restored: true},
  {firefox: true, safari: false, restored: false},
  {firefox: false, safari: true, restored: false},
])(
  'fullscreen store restores scroll only for Chromium $firefox/$safari',
  ({firefox, safari, restored}) => {
    jest.useFakeTimers()
    mockFirefox = firefox
    mockSafari = safari
    const {doc, node, ref, scrollTo, dispatch} = fullscreenEnvironment()
    const {result, rerender, unmount} = renderHook(() => useFullscreen(ref))
    const callback = result.current[1]
    expect(result.current[0]).toBe(false)
    rerender({})
    expect(result.current[1]).toBe(callback)
    act(() => callback())
    expect(node.requestFullscreen).toHaveBeenCalledTimes(1)
    act(() => dispatch(true))
    expect(result.current[0]).toBe(true)
    act(() => result.current[1]())
    expect(doc.exitFullscreen).toHaveBeenCalledTimes(1)
    act(() => dispatch(false))
    expect(result.current[0]).toBe(false)
    act(() => jest.advanceTimersByTime(99))
    expect(scrollTo).not.toHaveBeenCalled()
    act(() => jest.advanceTimersByTime(1))
    if (restored) expect(scrollTo).toHaveBeenCalledWith(0, 123)
    else expect(scrollTo).not.toHaveBeenCalled()
    unmount()
  },
)

test('fullscreen with no ref throws on entry but still observes and exits fullscreen', () => {
  const {doc, dispatch} = fullscreenEnvironment()
  const {result} = renderHook(() => useFullscreen())
  expect(() => result.current[1]()).toThrow('No ref provided')
  act(() => dispatch(true))
  expect(result.current[0]).toBe(true)
  act(() => result.current[1]())
  expect(doc.exitFullscreen).toHaveBeenCalledTimes(1)
})
