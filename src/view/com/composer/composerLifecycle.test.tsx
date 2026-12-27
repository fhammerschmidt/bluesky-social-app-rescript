import {useRef as mockUseRef} from 'react'
import {Keyboard, type LayoutChangeEvent, StyleSheet} from 'react-native'
import type Animated from 'react-native-reanimated'
import {type AnimatedRef} from 'react-native-reanimated'
import {RichText} from '@bsky/sdk/richtext'
import {act, renderHook} from '@testing-library/react-native'

import {createPollDraft} from '#/features/polls/pollState'
import {useComposerLanguage} from './ComposerLanguage'
import {
  isEmptyPost,
  useComposerCancelRef,
  useComposerScrollNavigation,
  useHideKeyboardOnBackground,
  useKeyboardVerticalOffset,
  useScrollTracker,
} from './ComposerLifecycle'
import {type ComposerState, type PostDraft} from './state/composer'
import {type TextInputRef} from './text-input/TextInput.types'

let mockAppState = 'active'
let mockWeb = false
let mockAndroid = false
let mockSafari = false
let mockCurrent: unknown = null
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
  get IS_WEB() {
    return mockWeb
  },
  get IS_ANDROID() {
    return mockAndroid
  },
  get IS_WEB_SAFARI() {
    return mockSafari
  },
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
jest.mock('#/analytics', () => ({AnalyticsContext: {}, utils: {}}))
jest.mock('#/state/persisted/PersistedStore', () => ({
  defaults: {languagePrefs: {}},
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
  useAnimatedRef: () => mockUseRef(mockCurrent),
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
  mockWeb = false
  mockAndroid = false
  mockSafari = false
  mockCurrent = null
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

test('composer language selection retains reply identity and rate-limits nudges', () => {
  const reply = ['de', 'en']
  const now = jest.spyOn(Date, 'now')
  const {result, rerender} = renderHook(
    ({primary, langs}: {primary: string; langs: string[] | undefined}) =>
      useComposerLanguage(primary, langs),
    {initialProps: {primary: 'en', langs: reply}},
  )
  expect(result.current.currentLanguages).toEqual(['en'])
  expect(result.current.replyToLanguages).toBe(reply)
  const setter = result.current.setSelectedPostLanguage
  act(() => setter('fr,,de'))
  expect(result.current.currentLanguages).toEqual(['fr', 'de'])
  expect(result.current.replyToLanguages).toBe(reply)
  rerender({primary: 'es', langs: ['ja']})
  expect(result.current.setSelectedPostLanguage).toBe(setter)
  act(() => setter(null))
  expect(result.current.currentLanguages).toEqual(['es'])
  act(() => result.current.onSelectLanguage('it'))
  expect(result.current.currentLanguages).toEqual(['it'])
  expect(result.current.replyToLanguages).toEqual([])
  for (const [stamp, expected] of [
    [10000, 0],
    [10001, 10001],
    [20001, 10001],
    [1700000000000, 1700000000000],
    [1700000010000, 1700000000000],
    [1700000010001, 1700000010001],
  ]) {
    now.mockReturnValue(stamp)
    act(() => result.current.onLanguageNudge())
    expect(result.current.languageNudgeAt).toBe(expected)
  }
  now.mockRestore()
})
test('native scroll navigation centers and clamps with active focus consumed only once', () => {
  const content = {}
  const scrollTo = jest.fn()
  mockCurrent = {
    getInnerViewRef: () => content,
    measure: (cb: (x: number, y: number, w: number, h: number) => void) =>
      cb(0, 0, 100, 80),
    scrollTo,
  }
  const focus = jest.fn()
  const input = {
    current: {focus},
  } as unknown as React.RefObject<TextInputRef | null>
  const state = {mutableNeedsFocusActive: true} as ComposerState
  const {result, rerender} = renderHook(
    ({state}: {state: ComposerState}) =>
      useComposerScrollNavigation(state, input, true),
    {initialProps: {state}},
  )
  expect(state.mutableNeedsFocusActive).toBe(false)
  expect(focus).toHaveBeenCalledTimes(1)
  for (const [y, height, expected] of [
    [100, 20, 70],
    [10, 10, 0],
  ]) {
    const target = {
      measureLayout: (
        node: unknown,
        cb: (x: number, y: number, w: number, h: number) => void,
      ) => {
        expect(node).toBe(content)
        cb(0, y, 100, height)
      },
    } as unknown as Parameters<typeof result.current.scrollIntoView>[0]
    result.current.scrollIntoView(target)
    expect(scrollTo).toHaveBeenLastCalledWith({y: expected, animated: true})
  }
  rerender({state})
  expect(focus).toHaveBeenCalledTimes(1)
  mockAndroid = true
  const next = {mutableNeedsFocusActive: true} as ComposerState
  rerender({state: next})
  expect(next.mutableNeedsFocusActive).toBe(false)
  expect(focus).toHaveBeenCalledTimes(1)
})
test('Safari wheel listener cleans up and web scrolling uses original receiver and one getter read', () => {
  mockWeb = true
  mockSafari = true
  const el = {
    addEventListener: jest.fn(
      (
        _name: string,
        _listener: (e: {
          deltaX: number
          deltaY: number
          preventDefault: () => void
        }) => void,
        _opts: {passive: boolean},
      ) => {},
    ),
    removeEventListener: jest.fn(),
  }
  mockCurrent = {getScrollableNode: () => el}
  const state = {mutableNeedsFocusActive: false} as ComposerState
  const {result, unmount} = renderHook(() =>
    useComposerScrollNavigation(state, {current: null}, false),
  )
  expect(el.addEventListener).toHaveBeenCalledTimes(1)
  const [name, listener, opts] = el.addEventListener.mock.calls[0]
  expect(name).toBe('wheel')
  expect(opts).toEqual({passive: false})
  for (const [deltaX, deltaY, expected] of [
    [1, 2, false],
    [2, 2, false],
    [-3, 2, true],
    [NaN, 2, true],
  ] as const) {
    const preventDefault = jest.fn()
    listener({deltaX, deltaY, preventDefault})
    expect(Boolean(preventDefault.mock.calls.length)).toBe(expected)
  }
  const target = {
    get scrollIntoView() {
      getter()
      return scroll
    },
  }
  const getter = jest.fn()
  const scroll = jest.fn(function (this: unknown, options: unknown) {
    expect(this).toBe(target)
    expect(options).toEqual({behavior: 'smooth', block: 'center'})
  })
  result.current.scrollIntoView(
    target as unknown as Parameters<typeof result.current.scrollIntoView>[0],
  )
  expect(getter).toHaveBeenCalledTimes(1)
  expect(scroll).toHaveBeenCalledTimes(1)
  result.current.scrollIntoView(
    {} as Parameters<typeof result.current.scrollIntoView>[0],
  )
  unmount()
  expect(el.removeEventListener).toHaveBeenCalledWith('wheel', listener)
})
