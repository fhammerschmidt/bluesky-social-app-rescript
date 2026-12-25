import {type ComponentType, type ReactNode, useRef as mockUseRef} from 'react'
import {StyleSheet} from 'react-native'
import {act, fireEvent, render, screen} from '@testing-library/react-native'

type Props = React.ComponentProps<typeof import('./ImageItem').make>
const Fallback =
  jest.requireActual<typeof import('./ImageItem')>('./ImageItem.res.js').make
const Android = jest.requireActual<typeof import('./ImageItem')>(
  './ImageItem.android.res.js',
).make
const Ios = jest.requireActual<typeof import('./ImageItem')>(
  './ImageItem.ios.res.js',
).make

type Shared<T> = {get: () => T; set: (value: T) => void; value: T}
type PinchEvent = {focalX: number; focalY: number; scale: number}
type PanEvent = {translationX: number; translationY: number}
type TapEvent = {absoluteX: number; absoluteY: number}
type GestureConfig<E> = {
  enabled?: boolean
  minPointers?: number
  averageTouches?: boolean
  numberOfTaps?: number
  onActivate?: (event: E) => void
  onUpdate?: (event: E) => void
  onDeactivate?: (event: E) => void
}
type ScrollHandler = {
  onScroll: (event: {zoomScale?: number | null}) => void
  onBeginDrag: () => void
  onEndDrag: () => void
}
type Reaction = {
  prepare: () => boolean
  react: (next: boolean, previous: boolean | null) => void
}
type StyleWorklet = () => Record<string, unknown>
type ScrollProps = {
  children?: ReactNode
  ref: React.Ref<unknown>
  maximumZoomScale: number
  animatedProps: {bounces: boolean}
}
const mockPinch: GestureConfig<PinchEvent>[] = []
const mockPan: GestureConfig<PanEvent>[] = []
const mockTaps: GestureConfig<TapEvent>[] = []
const mockScroll: ScrollHandler[] = []
const mockReaction: Reaction[] = []
const mockStyles: StyleWorklet[] = []
const mockAnimatedProps: Array<() => {bounces: boolean}> = []
const mockShared: Array<Shared<unknown>> = []
const mockQueue: Array<() => void> = []
const mockSpring = jest.fn((value: number[], _config: object) => value)
const mockZoomTo = jest.fn<
  void,
  [{x: number; y: number; width: number; height: number; animated: boolean}]
>()
const mockEdgeRef = jest.fn()
const mockScrollProps: ScrollProps[] = []
const mockSetRef = jest.fn()
let mockGlass = true

jest.mock('#/env', () => ({
  get IS_LIQUID_GLASS() {
    return mockGlass
  },
}))
jest.mock('#/alf', () => ({
  atoms: {
    absolute: {position: 'absolute'},
    inset_0: {top: 0, bottom: 0, left: 0, right: 0},
  },
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => ({top: 20, bottom: 10, left: 0, right: 0}),
  useSafeAreaFrame: () => ({x: 0, y: 0, width: 400, height: 600}),
}))
jest.mock('react-native-gesture-handler', () => ({
  usePinchGesture: (config: GestureConfig<PinchEvent>) => {
    mockPinch.push(config)
    return config
  },
  usePanGesture: (config: GestureConfig<PanEvent>) => {
    mockPan.push(config)
    return config
  },
  useTapGesture: (config: GestureConfig<TapEvent>) => {
    mockTaps.push(config)
    return config
  },
  useExclusiveGestures: (...gestures: unknown[]) => gestures,
  useSimultaneousGestures: (...gestures: unknown[]) => gestures,
  GestureDetector: ({children}: {children: ReactNode}) => children,
}))
jest.mock('react-native-worklets', () => ({
  scheduleOnRN: <Args extends unknown[]>(
    callback: (...args: Args) => void,
    ...args: Args
  ) => {
    mockQueue.push(() => callback(...args))
  },
}))
function mockUseAnimatedRef() {
  const ref = mockUseRef<((value: unknown) => void) & {current?: unknown}>(
    undefined,
  )
  if (!ref.current) {
    const callback = (value: unknown) => {
      callback.current = value
      mockSetRef(value)
    }
    callback.current = undefined as unknown
    ref.current = callback
  }
  return ref.current
}
function mockUseSharedValue<T>(initial: T) {
  const ref = mockUseRef<Shared<T>>(undefined)
  if (!ref.current) {
    const value = {
      value: initial,
      get: () => value.value,
      set: (next: T) => {
        value.value = next
      },
    }
    ref.current = value
    mockShared.push(value as Shared<unknown>)
  }
  return ref.current
}

jest.mock('react-native-reanimated', () => {
  const {createElement, useImperativeHandle} =
    jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    __esModule: true,
    default: {
      View,
      ScrollView: (props: ScrollProps) => {
        mockScrollProps.push(props)
        useImperativeHandle(
          props.ref,
          () => ({
            getScrollResponder: () => ({scrollResponderZoomTo: mockZoomTo}),
          }),
          [],
        )
        return createElement(View, null, props.children)
      },
    },
    useAnimatedRef: mockUseAnimatedRef,
    useSharedValue: mockUseSharedValue,
    useAnimatedReaction: (
      prepare: Reaction['prepare'],
      react: Reaction['react'],
    ) => {
      mockReaction.push({prepare, react})
    },
    useAnimatedStyle: (callback: StyleWorklet) => {
      mockStyles.push(callback)
      return callback()
    },
    useAnimatedProps: (callback: () => {bounces: boolean}) => {
      mockAnimatedProps.push(callback)
      return callback()
    },
    useAnimatedScrollHandler: (config: ScrollHandler) => {
      mockScroll.push(config)
      return config
    },
    Reanimated3DefaultSpringConfig: {
      damping: 20,
      stiffness: 100,
      marker: 'native',
    },
    withSpring: (value: number[], config: object) => mockSpring(value, config),
  }
})
jest.mock('@bsky.app/expo-scroll-edge-effect', () => ({
  ScrollEdgeEffectProvider: ({children}: {children: ReactNode}) => children,
  useScrollEdgeEffectRef: () => mockEdgeRef,
  ScrollEdgeEffect: (props: object) => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(View, {testID: 'edge', ...props})
  },
}))
jest.mock('expo-image', () => ({
  Image: (props: object) => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(View, {testID: 'image', ...props})
  },
}))

const frame = {x: 0, y: 0, width: 400, height: 600}
function fixture(): Props {
  const initial: Props['transforms']['value'] = {
    scaleAndMoveTransform: [{translateX: 5}, {scale: 1}],
    cropFrameTransform: [{scaleX: 1}, {scaleY: 1}],
    cropContentTransform: [{scaleX: 1}, {scaleY: 1}],
    borderRadius: 3,
    isResting: true,
    isHidden: false,
  }
  const transforms: Props['transforms'] = {
    value: initial,
    get: () => initial,
    set: jest.fn(),
    addListener: jest.fn(),
    removeListener: jest.fn(),
    modify: jest.fn(),
  }
  return {
    imageSrc: {
      uri: 'image',
      thumbUri: 'thumb',
      alt: 'alt',
      type: 'circle-avi',
      dimensions: null,
      thumbDimensions: null,
      thumbRect: null,
    },
    onRequestClose: jest.fn(),
    onTap: jest.fn(),
    onZoom: jest.fn(),
    onLoad: jest.fn(),
    isScrollViewBeingDragged: false,
    showControls: true,
    measureSafeArea: jest.fn(() => frame),
    imageAspect: 2,
    imageDimensions: {width: 800, height: 400},
    dismissSwipePan: {} as Props['dismissSwipePan'],
    transforms,
  }
}
function last<T>(items: T[], offset = 1): T {
  return items[items.length - offset]
}
function flushRN() {
  act(() => {
    for (const callback of mockQueue.splice(0)) callback()
  })
}
function renderItem(
  Component: ComponentType<Props>,
  overrides?: Partial<Props>,
) {
  const props = {...fixture(), ...overrides}
  return {props, ...render(<Component {...props} />)}
}
beforeEach(() => {
  jest.clearAllMocks()
  mockGlass = true
  for (const list of [
    mockPinch,
    mockPan,
    mockTaps,
    mockScroll,
    mockReaction,
    mockStyles,
    mockAnimatedProps,
    mockShared,
    mockQueue,
    mockScrollProps,
  ])
    list.length = 0
})

test('fallback is inert, with no native gesture or image dependency', () => {
  renderItem(Fallback)
  expect(screen.queryByTestId('image')).toBeNull()
  expect(mockShared).toHaveLength(0)
  expect(mockTaps).toHaveLength(0)
})

test('Android clamps pinch and pan, commits both, and resets zoom on double tap', () => {
  const {props} = renderItem(Android)
  expect(last(mockPan)).toMatchObject({
    enabled: true,
    minPointers: 2,
    averageTouches: true,
  })
  const pinch = last(mockPinch)
  pinch.onActivate?.({focalX: 200, focalY: 300, scale: 1})
  pinch.onUpdate?.({focalX: 200, focalY: 300, scale: 9})
  expect(mockShared[3].get()).toBe(4)
  const zoom = last(mockReaction, 2)
  expect(zoom.prepare()).toBe(true)
  zoom.react(true, null)
  expect(props.onZoom).not.toHaveBeenCalled()
  flushRN()
  expect(props.onZoom).toHaveBeenLastCalledWith(true)
  expect(last(mockPan).minPointers).toBe(1)
  expect(screen.getByTestId('image').props.allowDownscaling).toBe(false)
  last(mockPinch).onDeactivate?.({focalX: 200, focalY: 300, scale: 4})
  expect(mockShared[0].get()).toEqual([4, 0, 0, 0, 4, 0, 0, 0, 1])
  expect(mockShared[3].get()).toBe(1)
  last(mockPan).onUpdate?.({translationX: 1000, translationY: 1000})
  expect(mockShared[1].get()).toEqual({x: 600, y: 100})
  last(mockPan).onDeactivate?.({translationX: 0, translationY: 0})
  expect(mockShared[0].get()).toEqual([4, 0, 600, 0, 4, 100, 0, 0, 1])
  expect(mockShared[1].get()).toEqual({x: 0, y: 0})
  const container = last(mockStyles, 3)()
  expect(container.transform).toEqual([
    {translateX: 5},
    {scale: 1},
    {translateX: 600},
    {translateY: 100},
    {scale: 4},
  ])
  last(mockTaps).onDeactivate?.({absoluteX: 200, absoluteY: 300})
  expect(mockShared[0].get()).toEqual([1, 0, 0, 0, 1, 0, 0, 0, 1])
  expect(mockSpring).toHaveBeenLastCalledWith([1, 0, 0, 0, 1, 0, 0, 0, 1], {
    damping: 20,
    stiffness: 100,
    marker: 'native',
    overshootClamping: true,
  })
  last(mockTaps).onDeactivate?.({absoluteX: 200, absoluteY: 300})
  expect(mockShared[0].get()).toEqual([3, 0, 0, 0, 3, 0, 0, 0, 1])
  last(mockTaps, 2).onDeactivate?.({absoluteX: 200, absoluteY: 300})
  flushRN()
  expect(props.onTap).toHaveBeenCalledTimes(1)
})

test('Android keeps gesture types stable when disabling them and skips unknown dimensions', () => {
  const {props, rerender} = renderItem(Android, {
    imageDimensions: undefined,
    imageAspect: undefined,
  })
  last(mockPinch).onUpdate?.({focalX: 0, focalY: 0, scale: 4})
  last(mockPan).onUpdate?.({translationX: 30, translationY: 50})
  last(mockTaps).onDeactivate?.({absoluteX: 100, absoluteY: 100})
  expect(mockShared[3].get()).toBe(1)
  expect(mockShared[1].get()).toEqual({x: 0, y: 0})
  expect(mockSpring).not.toHaveBeenCalled()
  expect(props.measureSafeArea).toHaveBeenCalledTimes(4)
  expect(last(mockStyles)().opacity).toBe(0)
  rerender(<Android {...props} isScrollViewBeingDragged />)
  for (const config of [
    last(mockPinch),
    last(mockPan),
    last(mockTaps),
    last(mockTaps, 2),
  ]) {
    expect(config.enabled).toBe(false)
    expect(config.onDeactivate).toBeInstanceOf(Function)
  }
})

test('iOS preserves scroll zoom, bounces, native zoom responder and live text', () => {
  const {props} = renderItem(Ios)
  expect(last(mockScrollProps).maximumZoomScale).toBe(4)
  expect(last(mockAnimatedProps)()).toEqual({bounces: false})
  last(mockScroll).onBeginDrag()
  expect(last(mockAnimatedProps)()).toEqual({bounces: true})
  last(mockScroll).onEndDrag()
  expect(last(mockAnimatedProps)()).toEqual({bounces: false})
  last(mockTaps).onDeactivate?.({absoluteX: 200, absoluteY: 300})
  expect(mockZoomTo).not.toHaveBeenCalled()
  flushRN()
  const zoomRect = mockZoomTo.mock.lastCall![0]
  expect(zoomRect).toMatchObject({animated: true, height: 200, y: 200})
  expect(zoomRect.width).toBeCloseTo(400 / 3)
  expect(zoomRect.x).toBeCloseTo(200 - 200 / 3)
  last(mockScroll).onScroll({zoomScale: 2})
  flushRN()
  expect(props.onZoom).toHaveBeenLastCalledWith(true)
  expect(last(mockAnimatedProps)()).toEqual({bounces: true})
  expect(screen.getByTestId('image').props.enableLiveTextInteraction).toBe(
    false,
  )
  last(mockTaps).onDeactivate?.({absoluteX: 200, absoluteY: 300})
  flushRN()
  expect(mockZoomTo).toHaveBeenLastCalledWith({
    x: 0,
    y: 0,
    width: 400,
    height: 600,
    animated: true,
  })
  last(mockScroll).onScroll({zoomScale: null})
  flushRN()
  expect(props.onZoom).toHaveBeenLastCalledWith(false)
  expect(screen.getByTestId('image').props.enableLiveTextInteraction).toBe(true)
})

test('iOS preserves merged native ref and tap configs on an unrelated render', () => {
  const {props, rerender} = renderItem(Ios)
  const ref = last(mockScrollProps).ref
  const singleTap = last(mockTaps, 2)
  const doubleTap = last(mockTaps)
  const attached = mockSetRef.mock.calls.length
  rerender(<Ios {...props} showControls={false} />)
  expect(last(mockScrollProps).ref).toBe(ref)
  expect(last(mockTaps, 2)).toBe(singleTap)
  expect(last(mockTaps)).toBe(doubleTap)
  expect(mockSetRef).toHaveBeenCalledTimes(attached)
  expect(screen.getByTestId('edge').props.effect).toBe('hidden')
  expect(screen.getByTestId('image').props.enableLiveTextInteraction).toBe(
    false,
  )
  last(mockTaps, 2).onDeactivate?.({absoluteX: 0, absoluteY: 0})
  flushRN()
  expect(props.onTap).toHaveBeenCalledTimes(1)
})

test.each([
  {platform: 'Android', Component: Android, cachePolicy: 'memory-disk'},
  {platform: 'iOS', Component: Ios, cachePolicy: 'memory'},
])(
  '$platform loader, image source and once-only load notification',
  ({Component, cachePolicy}) => {
    const {props} = renderItem(Component)
    const image = screen.getByTestId('image')
    expect(image.props).toMatchObject({
      source: {uri: 'image'},
      placeholder: {uri: 'thumb'},
      accessibilityLabel: 'alt',
      accessibilityHint: '',
      accessibilityIgnoresInvertColors: true,
      cachePolicy,
      allowDownscaling: true,
    })
    expect(StyleSheet.flatten(image.props.style)).toMatchObject({
      flex: 1,
      borderRadius: 100000,
    })
    const loader = last(mockReaction)
    expect(loader.prepare()).toBe(true)
    loader.react(true, null)
    flushRN()
    fireEvent(image, 'load', {source: {width: 700, height: 350}})
    expect(props.onLoad).toHaveBeenCalledWith({width: 700, height: 350})
    expect(screen.getByTestId('image').props.onLoad).toBeUndefined()
    expect(last(mockReaction).prepare()).toBe(false)
    last(mockReaction).react(false, true)
    flushRN()
  },
)

test('iOS unknown aspect uses resting zoom and tolerates a detached native responder', () => {
  mockGlass = false
  renderItem(Ios, {imageAspect: undefined, imageDimensions: undefined})
  expect(last(mockScrollProps).maximumZoomScale).toBe(2)
  expect(screen.queryByTestId('edge')).toBeNull()
  last(mockTaps).onDeactivate?.({absoluteX: 10, absoluteY: 20})
  flushRN()
  expect(mockZoomTo).toHaveBeenLastCalledWith({
    x: 0,
    y: 0,
    width: 400,
    height: 600,
    animated: true,
  })
  const ref = last(mockScrollProps).ref
  act(() => {
    if (typeof ref === 'function') ref(null)
  })
  last(mockTaps).onDeactivate?.({absoluteX: 10, absoluteY: 20})
  flushRN()
  expect(mockZoomTo).toHaveBeenCalledTimes(1)
})
