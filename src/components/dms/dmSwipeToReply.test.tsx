import {useRef as mockUseRef} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {act, renderAsync} from '@testing-library/react-native'

import {SwipeToReply} from './SwipeToReply'

type panConfig = {
  enabled: boolean
  activeOffsetX: number[]
  failOffsetY: number[]
  onUpdate: (event: {translationX: number}) => void
  onDeactivate: () => void
  onFinalize: () => void
}
const mockGesture = {id: 'gesture'}
const mockGestureConfig = jest.fn((_config: panConfig) => {})
const mockThreshold = jest.fn()
const mockReply = jest.fn()
const mockSchedule = jest.fn((_fn: () => void) => {})
const mockTiming = jest.fn((n: number, _options: {duration: number}) => n)
const mockSequence = jest.fn((...n: number[]) => n.at(-1))
const mockClamp = (n: number, min: number, max: number) =>
  Math.min(Math.max(n, min), max)
const mockInterpolate = (n: number, input: number[], output: number[]) =>
  output[0] + ((output[1] - output[0]) * (n - input[0])) / (input[1] - input[0])
const mockAnimatedStyle = jest.fn((_callback: () => unknown) => {})
let mockReduced = false
const mockTheme = {
  atoms: {
    bg_contrast_50: {backgroundColor: '#aaa'},
    text_contrast_medium: {color: '#777'},
  },
}
jest.mock('#/alf', () => ({
  atoms: {},
  platform: ({default: value}: {default: string}) => value,
  useTheme: () => mockTheme,
  tokens: {space: {md: 12}},
}))
jest.mock('#/lib/haptics/Haptics', () => ({
  useHaptics: () => ({threshold: mockThreshold}),
}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (icon: unknown) => icon,
}))
jest.mock('react-native-gesture-handler', () => ({
  usePanGesture: (config: panConfig) => {
    mockGestureConfig(config)
    return mockGesture
  },
}))
jest.mock('react-native-worklets', () => ({
  scheduleOnRN: (fn: () => void) => mockSchedule(fn),
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {View: MockView},
  useReducedMotion: () => mockReduced,
  useSharedValue: <T,>(initial: T) => {
    const ref = mockUseRef(initial)
    return {
      get: () => ref.current,
      set: (value: T) => {
        ref.current = value
      },
    }
  },
  withTiming: (...args: Parameters<typeof mockTiming>) => mockTiming(...args),
  withSequence: (...args: number[]) => mockSequence(...args),
  clamp: (...args: Parameters<typeof mockClamp>) => mockClamp(...args),
  interpolate: (...args: Parameters<typeof mockInterpolate>) =>
    mockInterpolate(...args),
  useAnimatedStyle: (callback: () => unknown) => {
    mockAnimatedStyle(callback)
    return callback()
  },
}))
const mockChild = jest.fn((_gesture: unknown) => <MockText>bubble</MockText>)
const getConfig = () => mockGestureConfig.mock.calls.at(-1)![0]
const getStyles = () =>
  mockAnimatedStyle.mock.calls.slice(-2).map(([callback]) => callback())
beforeEach(() => {
  jest.clearAllMocks()
  mockReduced = false
})
it('hands the raw gesture to the consumer and arms only the original inward axes', async () => {
  for (const isFromSelf of [false, true]) {
    const r = await renderAsync(
      <SwipeToReply isFromSelf={isFromSelf} onReply={mockReply} enabled={false}>
        {mockChild}
      </SwipeToReply>,
    )
    expect(mockChild.mock.calls.at(-1)![0]).toBe(mockGesture)
    expect(getConfig()).toMatchObject({
      enabled: false,
      activeOffsetX: isFromSelf ? [-10, 200] : [-200, 10],
      failOffsetY: [-10, 10],
    })
    expect(r.getByText('bubble')).toBeTruthy()
    expect(getStyles()).toStrictEqual([
      {transform: [{translateX: 0}]},
      {opacity: 0, transform: [{scale: 0.5}]},
    ])
    await r.unmountAsync()
  }
})
it('preserves inward resistance, threshold crossing, haptic scheduling and clean release/finalize', async () => {
  for (const isFromSelf of [false, true]) {
    mockSchedule.mockClear()
    mockTiming.mockClear()
    mockSequence.mockClear()
    const r = await renderAsync(
      <SwipeToReply isFromSelf={isFromSelf} onReply={mockReply}>
        {mockChild}
      </SwipeToReply>,
    )
    const g = getConfig()
    const direction = isFromSelf ? -1 : 1
    expect(g.enabled).toBe(true)
    act(() => g.onUpdate({translationX: -20 * direction}))
    expect(getStyles()[0]).toStrictEqual({transform: [{translateX: 0}]})
    act(() => g.onUpdate({translationX: 28 * direction}))
    expect(getStyles()).toStrictEqual([
      {transform: [{translateX: 28 * direction}]},
      {opacity: 0.5, transform: [{scale: 0.75}]},
    ])
    expect(mockSchedule).not.toHaveBeenCalled()
    act(() => g.onUpdate({translationX: 56 * direction}))
    expect(mockSchedule.mock.calls).toEqual([[mockThreshold]])
    expect(mockTiming.mock.calls).toEqual([
      [1.2, {duration: 175}],
      [1, {duration: 100}],
    ])
    expect(mockSequence).toHaveBeenCalledWith(1.2, 1)
    act(() => g.onUpdate({translationX: 88 * direction}))
    const expected = direction * (56 + 32 * (1 - Math.exp(-1)))
    expect(getStyles()[0]).toStrictEqual({transform: [{translateX: expected}]})
    expect(mockSchedule).toHaveBeenCalledTimes(1)
    act(() => g.onUpdate({translationX: 10 * direction}))
    act(() => g.onUpdate({translationX: 56 * direction}))
    expect(mockSchedule.mock.calls).toEqual([[mockThreshold], [mockThreshold]])
    act(() => g.onDeactivate())
    expect(mockSchedule.mock.calls.at(-1)![0]).toBe(mockReply)
    act(() => g.onFinalize())
    expect(mockTiming.mock.calls.at(-1)).toEqual([0, {duration: 200}])
    expect(getStyles()[0]).toStrictEqual({transform: [{translateX: 0}]})
    act(() => g.onDeactivate())
    expect(mockSchedule).toHaveBeenCalledTimes(3)
    await r.unmountAsync()
  }
})
it('cancellation and reduced motion skip pop/reply while preserving threshold haptics and reset', async () => {
  mockReduced = true
  const r = await renderAsync(
    <SwipeToReply isFromSelf={false} onReply={mockReply}>
      {mockChild}
    </SwipeToReply>,
  )
  const g = getConfig()
  act(() => g.onUpdate({translationX: 56}))
  expect(mockSchedule.mock.calls).toEqual([[mockThreshold]])
  expect(mockTiming).not.toHaveBeenCalled()
  expect(mockSequence).not.toHaveBeenCalled()
  act(() => g.onFinalize())
  expect(mockTiming.mock.calls).toEqual([[0, {duration: 200}]])
  expect(mockSchedule.mock.calls).toEqual([[mockThreshold]])
  await r.unmountAsync()
})
