import {type ReactNode, useRef as mockUseRef} from 'react'
import {act, render, screen} from '@testing-library/react-native'

import {type make as Item} from './ImageItem/ImageItem'
import {make as Pager, type Props} from './ImagePager'

type ItemProps = React.ComponentProps<typeof Item>
type HeaderProps = React.ComponentProps<
  typeof import('../chrome/LightboxHeader').Header
>
type FooterProps = React.ComponentProps<
  typeof import('../chrome/LightboxFooter').Footer
>
type Ref = {value: unknown; id?: string}
type Shared<T> = {
  value: T
  get: () => T
  set: (value: T) => void
  modify: (update: (value: T) => T) => void
}
type Reaction<T> = {
  prepare: () => T
  react: (value: T, previous: T | null) => void
}
type PagerProps = {
  onPageSelected: (e: {nativeEvent: {position: number}}) => void
  onPageScrollStateChanged: (e: {
    nativeEvent: {pageScrollState: string}
  }) => void
  initialPage: number
  scrollEnabled: boolean
  children: ReactNode
}
type DismissEvent = {
  translationX: number
  translationY: number
  velocityY: number
}
type GestureConfig = {
  enabled: boolean
  onUpdate: (event: DismissEvent) => void
  onDeactivate: (event: DismissEvent) => void
}
type Layout = {nativeEvent: {layout: {width: number; height: number}}}
type StyleWorklet = () => Record<string, unknown>
type Status = {hidden: boolean}
const mockPager: PagerProps[] = []
const mockItem = new Map<string, ItemProps>()
const mockHeaders: HeaderProps[] = []
const mockFooters: FooterProps[] = []
const mockStatus: Status[] = []
const mockLayouts: Array<(e: Layout) => void> = []
const mockShared: Array<Shared<unknown>> = []
const mockReactions: Array<Reaction<unknown>> = []
const mockStyles: StyleWorklet[] = []
const mockUI: Array<() => void> = []
const mockRN: Array<() => void> = []
const mockFrames: Array<() => void> = []
const mockIdle: Array<() => void> = []
const mockEventOrder: string[] = []
const mockTheme = {atoms: {bg: {backgroundColor: '#222'}}}
const mockMetric = jest.fn<void, [string, object]>(() => {
  mockEventOrder.push('metric')
})
const mockSetSystemUITheme = jest.fn()
const mockClearCache = jest.fn<Promise<boolean>, []>()
const mockUnlock = jest.fn<Promise<void>, []>()
const mockLock = jest.fn<Promise<void>, [number]>()
const mockSpring = jest.fn(
  (
    value: number,
    _config: {
      stiffness?: number
      mass?: number
      damping?: number
      overshootClamping?: boolean
      reduceMotion?: string
    },
  ) => value,
)
const mockSetNativeProps = jest.fn<void, [Ref, {opacity: number}]>()
const mockThumbRect = {x: 4, y: 5, width: 120, height: 80, pageX: 24, pageY: 35}
const mockNewThumbRect = {
  x: 8,
  y: 9,
  width: 150,
  height: 100,
  pageX: 44,
  pageY: 55,
}
const mockMeasureThumb = jest.fn<typeof mockNewThumbRect, [Ref]>(
  () => mockNewThumbRect,
)
let mockReducedMotion = false
let mockSafeArea: {
  x: number
  y: number
  width: number
  height: number
  pageX: number
  pageY: number
} | null

function mockUseSharedValue<T>(initial: T) {
  const ref = mockUseRef<Shared<T>>(undefined)
  if (!ref.current) {
    const shared = {
      value: initial,
      get: () => shared.value,
      set: (value: T) => {
        shared.value = value
      },
      modify: (update: (value: T) => T) => {
        shared.value = update(shared.value)
      },
    }
    ref.current = shared
    mockShared.push(shared as Shared<unknown>)
  }
  return ref.current
}
function mockUseAnimatedReaction<T>(
  prepare: () => T,
  react: (next: T, previous: T | null) => void,
) {
  const ref = mockUseRef<Reaction<T>>(undefined)
  if (!ref.current) {
    const slot = {prepare, react}
    ref.current = slot
    mockReactions.push(slot as Reaction<unknown>)
  } else {
    ref.current.prepare = prepare
    ref.current.react = react
  }
}
function mockUseAnimatedRef() {
  const ref = mockUseRef<Ref>({value: 'safe-area'})
  return ref.current
}

jest.mock('#/env', () => ({
  IS_IOS: true,
  IS_IPAD: false,
  IS_LIQUID_GLASS: true,
}))
jest.mock('#/alf', () => ({useTheme: () => mockTheme}))
jest.mock('#/alf/util/systemUI', () => ({
  setSystemUITheme: (mode: string, theme: object) =>
    mockSetSystemUITheme(mode, theme),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('@bsky.app/expo-bluesky-swiss-army', () => ({
  PlatformInfo: {getIsReducedMotionEnabled: () => mockReducedMotion},
}))
jest.mock('expo-screen-orientation', () => ({
  OrientationLock: {PORTRAIT_UP: 1},
  unlockAsync: () => mockUnlock(),
  lockAsync: (lock: number) => mockLock(lock),
}))
jest.mock('expo-status-bar', () => ({
  StatusBar: (props: Status) => {
    mockStatus.push(props)
    return null
  },
}))
jest.mock('expo-navigation-bar', () => ({NavigationBar: () => null}))
jest.mock('expo-image', () => ({
  Image: {clearMemoryCache: () => mockClearCache()},
}))
jest.mock('../measureThumb', () => ({
  measureThumb: (ref: Ref) => mockMeasureThumb(ref),
}))
jest.mock('../chrome/LightboxHeader', () => {
  const Header = (props: HeaderProps) => {
    mockHeaders.push(props)
    return null
  }
  return {Header, make: Header}
})
jest.mock('../chrome/LightboxFooter', () => {
  const Footer = (props: FooterProps) => {
    mockFooters.push(props)
    return null
  }
  return {Footer, make: Footer}
})
jest.mock('./ImageItem/ImageItem', () => {
  const ImageItem = (props: ItemProps) => {
    mockItem.set(props.imageSrc.uri, props)
    return null
  }
  return {make: ImageItem, default: ImageItem, __esModule: true}
})
jest.mock('react-native-pager-view', () => ({
  __esModule: true,
  default: (props: PagerProps) => {
    mockPager.push(props)
    return props.children
  },
}))
jest.mock('react-native-gesture-handler', () => ({
  usePanGesture: (config: GestureConfig) => config,
}))
jest.mock('react-native-worklets', () => ({
  scheduleOnUI: <Args extends unknown[]>(
    callback: (...args: Args) => void,
    ...args: Args
  ) => {
    mockUI.push(() => callback(...args))
  },
  scheduleOnRN: <Args extends unknown[]>(
    callback: (...args: Args) => void,
    ...args: Args
  ) => {
    mockRN.push(() => callback(...args))
  },
}))
jest.mock('react-native-reanimated', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    __esModule: true,
    default: {
      View: ({
        ref: _ref,
        onLayout,
        children,
        ...props
      }: {
        ref?: Ref
        onLayout?: (e: Layout) => void
        children?: ReactNode
      }) => {
        if (onLayout) mockLayouts.push(onLayout)
        return createElement(View, props, children)
      },
    },
    useAnimatedRef: mockUseAnimatedRef,
    useSharedValue: mockUseSharedValue,
    useAnimatedReaction: mockUseAnimatedReaction,
    useAnimatedStyle: (callback: StyleWorklet) => {
      mockStyles.push(callback)
      return callback()
    },
    useDerivedValue: (callback: () => unknown) => ({get: callback}),
    measure: (ref: Ref) => (ref.id ? mockNewThumbRect : mockSafeArea),
    setNativeProps: (ref: Ref, props: {opacity: number}) =>
      mockSetNativeProps(ref, props),
    interpolate: (v: number, input: number[], output: number[]) =>
      output[0] +
      ((v - input[0]) / (input[1] - input[0])) * (output[1] - output[0]),
    withSpring: (value: number, config: object) => mockSpring(value, config),
    ReduceMotion: {Never: 'never'},
  }
})

const thumbA: Ref = {id: 'first', value: 'mounted-a'}
const thumbB: Ref = {id: 'second', value: 'mounted-b'}
function fixture(): NonNullable<Props['lightbox']> {
  const images = [thumbA, thumbB].map((thumbRef, index) => ({
    uri: thumbRef.id!,
    thumbUri: 'thumb-' + index,
    dimensions: {width: 800, height: 400},
    thumbDimensions: null,
    thumbRect: index === 0 ? mockThumbRect : null,
    thumbRef: thumbRef as unknown as ItemProps['imageSrc']['thumbRef'],
    thumbBorderRadius: 10,
    alt: 'alt-' + index,
    type: 'image' as const,
  }))
  return {
    id: 'one',
    index: 0,
    images,
    metricsContext: {
      layout: 'carousel',
      postUri: 'at://post',
      postAuthorDid: 'did:plc:a',
      feedDescriptor: 'home',
    },
    onIndexChange: jest.fn<void, [number]>(() => {
      mockEventOrder.push('index')
    }),
  }
}
function controls(): Omit<Props, 'lightbox'> {
  return {
    onRequestClose: jest.fn(),
    onPressSave: jest.fn(),
    onPressShare: jest.fn(),
  }
}
function last<T>(array: T[], offset = 1): T {
  return array[array.length - offset]
}
function item(id: string) {
  return mockItem.get(id)!
}
function gesture(id: string) {
  return item(id).dismissSwipePan as unknown as GestureConfig
}
function flush(queue: Array<() => void>) {
  act(() => {
    for (const callback of queue.splice(0)) callback()
  })
}
function react(index: number, previous: unknown) {
  const reaction = mockReactions[index]
  act(() => reaction.react(reaction.prepare(), previous))
}
function frame() {
  flush(mockFrames)
}
function progress() {
  return mockShared[0].get()
}
function mountOpen(lightbox = fixture()) {
  const props = controls()
  const rendered = render(<Pager lightbox={lightbox} {...props} />)
  flush(mockUI)
  frame()
  frame()
  expect(progress()).toBe(1)
  return {...rendered, ...props, lightbox}
}

const originals = new Map<string, PropertyDescriptor | undefined>()
function globalValue(name: string, value: unknown) {
  if (!originals.has(name))
    originals.set(name, Object.getOwnPropertyDescriptor(globalThis, name))
  Object.defineProperty(globalThis, name, {
    configurable: true,
    writable: true,
    value,
  })
}
beforeEach(() => {
  jest.clearAllMocks()
  mockClearCache.mockResolvedValue(true)
  mockUnlock.mockResolvedValue(undefined)
  mockLock.mockResolvedValue(undefined)
  mockReducedMotion = false
  mockSafeArea = {x: 0, y: 0, width: 400, height: 600, pageX: 0, pageY: 0}
  mockItem.clear()
  thumbA.value = 'mounted-a'
  thumbB.value = 'mounted-b'
  for (const array of [
    mockPager,
    mockHeaders,
    mockFooters,
    mockStatus,
    mockLayouts,
    mockShared,
    mockReactions,
    mockStyles,
    mockUI,
    mockRN,
    mockFrames,
    mockIdle,
    mockEventOrder,
  ])
    array.length = 0
  globalValue('_WORKLET', false)
  globalValue('requestAnimationFrame', (callback: () => void) =>
    mockFrames.push(callback),
  )
  globalValue('requestIdleCallback', (callback: () => void) =>
    mockIdle.push(callback),
  )
})
afterEach(() => {
  for (const [name, descriptor] of originals) {
    if (descriptor) Object.defineProperty(globalThis, name, descriptor)
    else Reflect.deleteProperty(globalThis, name)
  }
  originals.clear()
})

test('keeps the host mounted and opens on the second UI frame, then hides thumbnail and unlocks rotation', () => {
  const props = controls()
  const {rerender} = render(<Pager lightbox={null} {...props} />)
  expect(mockPager).toHaveLength(0)
  expect(
    screen.UNSAFE_root.findAll(node => node.props['aria-hidden'] === true)
      .length,
  ).toBeGreaterThan(0)
  const lightbox = fixture()
  rerender(<Pager lightbox={lightbox} {...props} />)
  expect(last(mockPager).initialPage).toBe(0)
  expect(mockShared[1].get()).toEqual({0: mockThumbRect, 1: null})
  expect(progress()).toBe(0)
  flush(mockUI)
  frame()
  expect(progress()).toBe(0)
  expect(mockUnlock).not.toHaveBeenCalled()
  frame()
  expect(progress()).toBe(1)
  expect(mockSpring).toHaveBeenLastCalledWith(1, {
    mass: 1.25,
    damping: 300,
    stiffness: 800,
    overshootClamping: true,
  })
  react(1, null)
  expect(mockSetNativeProps).toHaveBeenLastCalledWith(thumbA, {opacity: 0})
  react(2, false)
  expect(mockUnlock).not.toHaveBeenCalled()
  flush(mockRN)
  expect(mockUnlock).toHaveBeenCalledTimes(1)
  expect(mockSetSystemUITheme).toHaveBeenCalledWith('lightbox', mockTheme)
})

test('page changes preserve notification order, image actions, dragging and current index through rotation', () => {
  const {lightbox, onPressSave, onPressShare} = mountOpen()
  react(1, null)
  act(() => last(mockPager).onPageSelected({nativeEvent: {position: 1}}))
  expect(lightbox.onIndexChange).toHaveBeenCalledWith(1)
  expect(mockEventOrder).toEqual(['index', 'metric'])
  expect(mockMetric).toHaveBeenLastCalledWith('post:photoEmbed:lightboxSwipe', {
    layout: 'carousel',
    fromImage: 1,
    toImage: 2,
    totalImages: 2,
    postUri: 'at://post',
    postAuthorDid: 'did:plc:a',
    feedDescriptor: 'home',
  })
  expect(last(mockHeaders)).toMatchObject({activeIndex: 1, imageCount: 2})
  expect(last(mockFooters).altText).toBe('alt-1')
  last(mockHeaders).onPressSave()
  last(mockHeaders).onPressShare()
  expect(onPressSave).toHaveBeenCalledWith('second')
  expect(onPressShare).toHaveBeenCalledWith('second')
  react(1, 0)
  expect(mockSetNativeProps.mock.calls.slice(-2)).toEqual([
    [thumbA, {opacity: 1}],
    [thumbB, {opacity: 0}],
  ])
  act(() =>
    last(mockPager).onPageScrollStateChanged({
      nativeEvent: {pageScrollState: 'dragging'},
    }),
  )
  expect(item('second').isScrollViewBeingDragged).toBe(true)
  expect(gesture('second').enabled).toBe(false)
  act(() =>
    last(mockPager).onPageScrollStateChanged({
      nativeEvent: {pageScrollState: 'idle'},
    }),
  )
  expect(gesture('second').enabled).toBe(true)
  act(() => last(mockFooters).onToggleAltExpanded())
  expect(last(mockFooters).isAltExpanded).toBe(true)
  act(() =>
    last(mockLayouts)({nativeEvent: {layout: {width: 600, height: 400}}}),
  )
  expect(last(mockPager).initialPage).toBe(1)
  expect(last(mockHeaders).activeIndex).toBe(1)
  expect(mockSetSystemUITheme).toHaveBeenCalledWith('theme', mockTheme)
})

test('zoom and tap retain control visibility, and header close updates the measured thumbnail', () => {
  const {onRequestClose} = mountOpen()
  act(() => item('first').onZoom(true))
  expect(last(mockPager).scrollEnabled).toBe(false)
  expect(last(mockStatus).hidden).toBe(true)
  expect(item('first').showControls).toBe(false)
  act(() => item('first').onZoom(false))
  expect(last(mockPager).scrollEnabled).toBe(true)
  act(() => item('first').onTap())
  expect(last(mockStatus).hidden).toBe(false)
  expect(item('first').showControls).toBe(true)
  last(mockHeaders).onRequestClose()
  expect(mockMeasureThumb).toHaveBeenCalledWith(thumbA)
  expect(mockShared[1].get()).toEqual({0: mockNewThumbRect, 1: null})
  expect(onRequestClose).toHaveBeenCalledTimes(1)
  expect(progress()).toBe(1)
})

test('dismiss thresholds cancel or close in UI before notifying JS and clear only after fully closed', () => {
  const {rerender, lightbox, ...props} = mountOpen()
  react(1, null)
  react(2, false)
  flush(mockRN)
  const pan = gesture('first')
  pan.onUpdate({translationX: 20, translationY: 100, velocityY: 200})
  expect(mockShared[3].get()).toBe(20)
  expect(mockShared[4].get()).toBe(100)
  react(3, false)
  flush(mockRN)
  expect(item('first').showControls).toBe(false)
  pan.onDeactivate({translationX: 20, translationY: 100, velocityY: 200})
  expect(mockShared[3].get()).toBe(0)
  expect(mockShared[4].get()).toBe(0)
  expect(mockSpring).toHaveBeenLastCalledWith(0, {
    stiffness: 700,
    damping: 50,
    mass: 1,
    reduceMotion: 'never',
  })
  react(3, true)
  flush(mockRN)
  expect(item('first').showControls).toBe(true)
  expect(props.onRequestClose).not.toHaveBeenCalled()
  pan.onUpdate({translationX: 4, translationY: -10, velocityY: 201})
  pan.onDeactivate({translationX: 4, translationY: -10, velocityY: 201})
  expect(progress()).toBe(1)
  pan.onUpdate({translationX: 20, translationY: 10, velocityY: 201})
  pan.onDeactivate({translationX: 20, translationY: 10, velocityY: 201})
  expect(progress()).toBe(0)
  expect(mockShared[5].get()).toBe(true)
  expect(mockShared[1].get()).toEqual({0: mockNewThumbRect, 1: null})
  expect(props.onRequestClose).not.toHaveBeenCalled()
  flush(mockRN)
  expect(props.onRequestClose).toHaveBeenCalledTimes(1)
  rerender(
    <Pager
      lightbox={null}
      onRequestClose={props.onRequestClose}
      onPressSave={props.onPressSave}
      onPressShare={props.onPressShare}
    />,
  )
  expect(mockClearCache).not.toHaveBeenCalled()
  react(1, 0)
  expect(mockSetNativeProps).toHaveBeenLastCalledWith(thumbA, {opacity: 1})
  react(2, true)
  react(0, false)
  flush(mockRN)
  expect(mockLock).toHaveBeenCalledWith(1)
  expect(mockIdle).toHaveLength(1)
  expect(mockClearCache).not.toHaveBeenCalled()
  flush(mockUI)
  expect(mockShared[1].get()).toEqual({})
  flush(mockIdle)
  expect(mockClearCache).toHaveBeenCalledTimes(1)
  expect(lightbox.images).toHaveLength(2)
})

test('reduced motion skips the open spring and unmounted thumbnail has no native mutation', () => {
  mockReducedMotion = true
  thumbA.value = null
  const {lightbox} = mountOpen()
  // Controls may use fast springs; the actual opening spring is distinguished by stiffness.
  expect(
    mockSpring.mock.calls.some(
      ([value, config]) => value === 1 && config.stiffness === 800,
    ),
  ).toBe(false)
  react(1, null)
  expect(mockSetNativeProps).not.toHaveBeenCalled()
  expect(lightbox.images[0].thumbRef).toBe(thumbA)
})

test('derived transforms use live UI thumbnail rect and safe-area fallback', () => {
  const {lightbox} = mountOpen()
  const shared = mockShared[0]
  shared.set(0)
  expect(item('first').transforms.get()).toMatchObject({
    isHidden: true,
    isResting: false,
  })
  shared.set(0.5)
  const fromJS = item('first').transforms.get()
  expect(fromJS.isHidden).toBe(false)
  expect(fromJS.isResting).toBe(false)
  const sharedRects = mockShared[1]
  sharedRects.set({0: mockNewThumbRect, 1: null})
  globalValue('_WORKLET', true)
  const fromUI = item('first').transforms.get()
  expect(fromUI.scaleAndMoveTransform).not.toEqual(fromJS.scaleAndMoveTransform)
  const log = jest.spyOn(console, 'error').mockImplementation(() => {})
  mockSafeArea = null
  expect(item('first').measureSafeArea()).toMatchObject({x: 0, y: 0})
  expect(log).toHaveBeenCalledWith(
    'Expected to always be able to measure safe area.',
  )
  log.mockRestore()
  expect(lightbox.images[0].thumbRect).toEqual(mockThumbRect)
})

test('a rapid close and reopen schedule springs in order on the second UI frame', () => {
  const {rerender, lightbox, onRequestClose, onPressSave, onPressShare} =
    mountOpen()
  const props = {onRequestClose, onPressSave, onPressShare}
  mockSpring.mockClear()
  rerender(<Pager lightbox={null} {...props} />)
  rerender(<Pager lightbox={{...lightbox, id: 'two'}} {...props} />)
  expect(mockUI).toHaveLength(2)
  flush(mockUI)
  frame()
  expect(progress()).toBe(1)
  frame()
  expect(
    mockSpring.mock.calls
      .filter(([, config]) => config.stiffness === 800)
      .map(([value]) => value),
  ).toEqual([0, 1])
  expect(progress()).toBe(1)
})
