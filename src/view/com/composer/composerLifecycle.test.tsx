import {useRef as mockUseRef} from 'react'
import {Keyboard, type LayoutChangeEvent, StyleSheet} from 'react-native'
import type Animated from 'react-native-reanimated'
import {type AnimatedRef} from 'react-native-reanimated'
import {RichText} from '@bsky/sdk/richtext'
import {act, renderHook} from '@testing-library/react-native'

import {createPollDraft} from '#/features/polls/pollState'
import {
  isEmptyPost,
  useComposerCancelRef,
  useHideKeyboardOnBackground,
  useKeyboardVerticalOffset,
  useScrollTracker,
} from './ComposerLifecycle'
import {type PostDraft} from './state/composer'

let mockAppState = 'active'
let mockIOS = true
let mockIPad = false
let mockLiquid = false
let mockInsets = {bottom: 20, top: 52}
const mockScrollTo = jest.fn()
const mockScheduleOnUI = jest.fn(
  (callback: (height: number) => void, height: number) => callback(height),
)
const mockShared: Array<{get: () => number; set: (value: number) => void}> = []
type event = {
  contentOffset: {x: number; y: number}
  contentSize: {width: number; height: number}
  layoutMeasurement: {width: number; height: number}
}
let mockScrollHandler: {onScroll: (event: event) => void}
const mockColor = jest.fn(
  (v: number, _input: number[], output: string[]) => output[v],
)
jest.mock('#/env', () => ({
  get IS_IOS() {
    return mockIOS
  },
  get IS_IPAD() {
    return mockIPad
  },
  get IS_LIQUID_GLASS() {
    return mockLiquid
  },
}))
jest.mock('#/lib/appState', () => ({useAppState: () => mockAppState}))
jest.mock('#/alf', () => ({
  useTheme: () => ({atoms: {border_contrast_medium: {borderColor: '#123'}}}),
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => mockInsets,
}))
jest.mock('react-native-worklets', () => ({
  scheduleOnUI: (callback: (height: number) => void, height: number) =>
    mockScheduleOnUI(callback, height),
}))
jest.mock('react-native-reanimated', () => ({
  useSharedValue: (initial: number) => {
    const ref = mockUseRef<
      {get: () => number; set: (value: number) => void} | undefined
    >(undefined)
    if (!ref.current) {
      let value = initial
      ref.current = {
        get: () => value,
        set: (next: number) => {
          value = next
        },
      }
      mockShared.push(ref.current)
    }
    return ref.current
  },
  useDerivedValue: (callback: () => number) => ({get: callback}),
  withTiming: (value: number) => value,
  useAnimatedStyle: (callback: () => Record<string, unknown>) =>
    new Proxy(
      {},
      {
        get: (_target, key) => callback()[String(key)],
        ownKeys: () => Object.keys(callback()),
        getOwnPropertyDescriptor: () => ({
          enumerable: true,
          configurable: true,
        }),
      },
    ),
  interpolateColor: (v: number, input: number[], output: string[]) =>
    mockColor(v, input, output),
  scrollTo: (...args: unknown[]) => mockScrollTo(...args),
  useAnimatedScrollHandler: (handler: typeof mockScrollHandler) => {
    mockScrollHandler = handler
    return handler
  },
}))

const ref = {current: null} as unknown as AnimatedRef<Animated.ScrollView>
const scrollEvent = (
  offset: number,
  height: number,
  viewport: number,
): event => ({
  contentOffset: {x: 0, y: offset},
  contentSize: {width: 100, height},
  layoutMeasurement: {width: 100, height: viewport},
})
const layoutEvent = (height: number): LayoutChangeEvent =>
  ({
    nativeEvent: {layout: {x: 0, y: 0, width: 100, height}},
  }) as LayoutChangeEvent

beforeEach(() => {
  jest.clearAllMocks()
  mockShared.length = 0
  mockAppState = 'active'
  mockIOS = true
  mockIPad = false
  mockLiquid = false
  mockInsets = {bottom: 20, top: 52}
})

test('scroll lifecycle applies integer floors, top/bottom borders and sticky growth threshold', () => {
  const {result, rerender} = renderHook(
    ({stickyBottom}: {stickyBottom: boolean}) =>
      useScrollTracker({scrollViewRef: ref, stickyBottom}),
    {initialProps: {stickyBottom: true}},
  )
  expect(mockShared.map(value => value.get())).toEqual([0, Infinity, 0])
  expect(result.current.topBarAnimatedStyle).toEqual({
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderColor: 'transparent',
  })
  expect(result.current.bottomBarAnimatedStyle).toEqual({
    borderTopWidth: StyleSheet.hairlineWidth,
    borderColor: 'transparent',
  })
  act(() => mockScrollHandler.onScroll(scrollEvent(100.9, 300.8, 150.7)))
  expect(mockShared.map(value => value.get())).toEqual([100, 150, 300])
  expect(result.current.topBarAnimatedStyle.borderColor).toBe('#123')
  expect(result.current.bottomBarAnimatedStyle.borderColor).toBe('#123')
  const originalLayout = result.current.onScrollViewLayout
  const originalContent = result.current.onScrollViewContentSizeChange
  rerender({stickyBottom: true})
  expect(result.current.onScrollViewLayout).toBe(originalLayout)
  expect(result.current.onScrollViewContentSizeChange).toBe(originalContent)
  act(() => result.current.onScrollViewLayout(layoutEvent(201.25)))
  expect(mockShared[1].get()).toBe(201)
  expect(result.current.bottomBarAnimatedStyle.borderColor).toBe('transparent')
  act(() => result.current.onScrollViewContentSizeChange(100, 350.8))
  expect(mockScheduleOnUI).toHaveBeenCalledTimes(1)
  expect(mockScrollTo).toHaveBeenCalledWith(ref, 0, 350.8, true)
  expect(mockShared[2].get()).toBe(350)
  act(() => result.current.onScrollViewContentSizeChange(100, 300))
  expect(mockScrollTo).toHaveBeenCalledTimes(1)
  rerender({stickyBottom: false})
  act(() => result.current.onScrollViewContentSizeChange(100, 400))
  expect(mockScrollTo).toHaveBeenCalledTimes(1)
})

test.each([
  [true, true, true, 52, 20, -20],
  [true, false, true, 52, 20, 32],
  [true, false, false, 20, 20, 20],
  [true, false, false, 52, 20, 42],
  [false, false, false, 52, 20, -20],
  [false, false, false, 0, 0, -0],
])(
  'keyboard offset platform case %#',
  (ios, ipad, liquid, top, bottom, expected) => {
    mockIOS = ios
    mockIPad = ipad
    mockLiquid = liquid
    mockInsets = {top, bottom}
    const {result} = renderHook(useKeyboardVerticalOffset)
    expect(result.current).toBe(expected)
  },
)

test('dismisses the keyboard on iOS inactive transitions only', () => {
  const dismiss = jest.spyOn(Keyboard, 'dismiss')
  const {rerender} = renderHook(useHideKeyboardOnBackground)
  expect(dismiss).not.toHaveBeenCalled()
  mockAppState = 'inactive'
  rerender(undefined)
  expect(dismiss).toHaveBeenCalledTimes(1)
  rerender(undefined)
  expect(dismiss).toHaveBeenCalledTimes(1)
  mockAppState = 'background'
  rerender(undefined)
  expect(dismiss).toHaveBeenCalledTimes(1)
  mockIOS = false
  mockAppState = 'inactive'
  rerender(undefined)
  expect(dismiss).toHaveBeenCalledTimes(1)
  dismiss.mockRestore()
})

test('cancel ref starts null and retains caller-assigned handler', () => {
  const {result, rerender} = renderHook(useComposerCancelRef)
  const ref = result.current
  expect(ref.current).toBeNull()
  const cancel = {onPressCancel: jest.fn()}
  ref.current = cancel
  rerender(undefined)
  expect(result.current).toBe(ref)
  expect(result.current.current).toBe(cancel)
})

test('empty post checks Unicode trim and all existing embed/poll representations', () => {
  const post = (text: string): PostDraft => ({
    id: 'p',
    richtext: new RichText({text}),
    labels: [],
    shortenedGraphemeLength: 0,
    embed: {quote: undefined, media: undefined, link: undefined},
  })
  for (const text of ['', '\u00a0\n\u2000', '\ufeff', '  '])
    expect(isEmptyPost(post(text))).toBe(true)
  for (const text of ['hello', '\u200b', '😀'])
    expect(isEmptyPost(post(text))).toBe(false)
  const link = {
    type: 'link' as const,
    uri: 'at://did:plc:a/app.bsky.feed.post/1' as const,
  }
  expect(
    isEmptyPost({...post(''), embed: {...post('').embed, quote: link}}),
  ).toBe(false)
  expect(isEmptyPost({...post(''), embed: {...post('').embed, link}})).toBe(
    false,
  )
  expect(
    isEmptyPost({
      ...post(''),
      embed: {...post('').embed, media: {type: 'gallery', images: []}},
    }),
  ).toBe(false)
  expect(isEmptyPost({...post(''), poll: createPollDraft()})).toBe(false)
})
