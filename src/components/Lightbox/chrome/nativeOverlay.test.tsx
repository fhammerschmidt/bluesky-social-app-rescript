import {useRef as mockUseRef} from 'react'
import {
  Dimensions,
  LayoutAnimation,
  Modal,
  type ModalProps,
  ScrollView,
  type StyleProp,
  StyleSheet,
  View,
  type ViewStyle,
} from 'react-native'
import {act, fireEvent, render, screen} from '@testing-library/react-native'

import {ImageMenu} from './ImageMenu'
import {Footer} from './LightboxFooter'
import {Header} from './LightboxHeader'

let mockIos = true
let mockIpad = false
let mockAnchor = [11, 22, 32, 32] as [number, number, number, number]
let mockCallbacks: Array<(finished?: boolean) => void> = []
const mockQueue: Array<() => void> = []
const mockSpring = jest.fn((n: number, _options: object) => n)
const mockTiming = jest.fn(
  (n: number, _options: object, callback: (finished?: boolean) => void) => {
    mockCallbacks.push(callback)
    return n
  },
)
const mockSchedule = jest.fn((callback: (n: boolean) => void, n: boolean) =>
  mockQueue.push(() => callback(n)),
)

jest.mock('#/env', () => ({
  get IS_IOS() {
    return mockIos
  },
  get IS_ANDROID() {
    return !mockIos
  },
  get IS_IPAD() {
    return mockIpad
  },
}))
jest.mock('#/alf', () => ({
  atoms: {
    absolute: {position: 'absolute'},
    left_0: {left: 0},
    right_0: {right: 0},
    top_0: {top: 0},
    bottom_0: {bottom: 0},
    pointer_events_box_none: {pointerEvents: 'box-none'},
    flex_row: {flexDirection: 'row'},
    align_center: {alignItems: 'center'},
    justify_between: {justifyContent: 'space-between'},
    self_start: {alignSelf: 'flex-start'},
    inset_0: {top: 0, bottom: 0, left: 0, right: 0},
    mx_md: {marginHorizontal: 12},
    px_md: {paddingHorizontal: 12},
    py_sm: {paddingVertical: 8},
    text_sm: {fontSize: 14},
  },
  tokens: {space: {md: 12}},
  useTheme: () => ({palette: {white: '#fff'}}),
  platform: (styles: {ios: object; android: object}) =>
    mockIos ? styles.ios : styles.android,
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => ({left: 11, right: 29, top: 15, bottom: 20}),
  useSafeAreaFrame: () => ({width: 400, height: 600, x: 0, y: 0}),
}))
jest.mock('@lingui/react', () => ({
  useLingui: () => ({_: ({message}: {message: string}) => message}),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/icons/SvgIconDotGrid', () => ({
  DotGrid3x1_Stroke2_Corner0_Rounded:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/icons/SvgIconArrowShareRight', () => ({
  ArrowShareRight_Stroke2_Corner2_Rounded:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/icons/SvgIconDownload', () => ({
  Download_Stroke2_Corner0_Rounded:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: jest.requireActual<typeof import('react-native')>('react-native')
      .View,
  },
  useSharedValue: (n: number) => {
    const ref = mockUseRef(n)
    return {
      get: () => ref.current,
      set: (v: number) => {
        ref.current = v
      },
    }
  },
  useAnimatedStyle: (callback: () => object) => callback(),
  interpolate: (n: number, _input: number[], output: number[]) =>
    output[0] + n * (output[1] - output[0]),
  withSpring: (n: number, options: object) => mockSpring(n, options),
  withTiming: (
    n: number,
    options: object,
    callback: (finished?: boolean) => void,
  ) => mockTiming(n, options, callback),
}))
jest.mock('react-native-worklets', () => ({
  scheduleOnRN: (callback: (n: boolean) => void, n: boolean) =>
    mockSchedule(callback, n),
}))
jest.mock('expo-blur', () => ({
  BlurView:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))

const nativeView = View.prototype as unknown as {
  measureInWindow: (
    callback: (x: number, y: number, width: number, height: number) => void,
  ) => void
}
let measure: jest.SpyInstance
beforeEach(() => {
  mockIos = true
  mockIpad = false
  mockAnchor = [11, 22, 32, 32]
  mockCallbacks = []
  mockQueue.length = 0
  jest.clearAllMocks()
  measure = jest
    .spyOn(nativeView, 'measureInWindow')
    .mockImplementation(callback => callback(...mockAnchor))
})
afterEach(() => {
  measure.mockRestore()
})

function finish(finished?: boolean) {
  act(() => mockCallbacks.at(-1)?.(finished))
}
function flush() {
  act(() => {
    for (const work of mockQueue.splice(0)) work()
  })
}
function modal() {
  return screen.UNSAFE_getByType(Modal)
}
function open() {
  fireEvent.press(screen.getByRole('button', {name: 'Image options'}))
}

it('centers native header with unequal insets and retains close action', () => {
  const close = jest.fn()
  const {UNSAFE_getAllByType} = render(
    <Header
      onRequestClose={close}
      onPressShare={() => {}}
      onPressSave={() => {}}
      imageCount={3}
      activeIndex={1}
    />,
  )
  const outer = UNSAFE_getAllByType(View).find(
    view =>
      StyleSheet.flatten(view.props.style as StyleProp<ViewStyle>)
        ?.paddingTop === 23,
  )
  expect(StyleSheet.flatten(outer?.props.style)).toMatchObject({
    paddingTop: 23,
    paddingHorizontal: 41,
  })
  fireEvent.press(screen.getByRole('button', {name: 'Close image'}))
  expect(close).toHaveBeenCalledTimes(1)
})
it.each(['', undefined])('omits empty alt text %s', altText => {
  render(
    <Footer
      altText={altText}
      isAltExpanded={false}
      onToggleAltExpanded={() => {}}
    />,
  )
  expect(screen.queryByRole('button', {name: 'Expand alt text'})).toBeNull()
})
it.each([true, false])(
  'keeps selectable Text tap and long-hold rules on iOS=%s',
  ios => {
    mockIos = ios
    const toggle = jest.fn()
    const animation = jest
      .spyOn(LayoutAnimation, 'configureNext')
      .mockImplementation(() => {})
    const {rerender} = render(
      <Footer
        altText="Alternative text"
        isAltExpanded={false}
        onToggleAltExpanded={toggle}
      />,
    )
    const text = screen.getByText('Alternative text')
    expect(text.props.selectable).toBe(true)
    expect(text.props.numberOfLines).toBe(3)
    expect(typeof text.props.onLongPress).toBe(ios ? 'undefined' : 'function')
    const scroll = screen.UNSAFE_getByType(ScrollView)
    expect(StyleSheet.flatten(scroll.props.style)).toMatchObject({
      maxHeight: 300,
    })
    expect(scroll.props.scrollEnabled).toBe(false)
    fireEvent(scroll, 'momentumScrollBegin')
    fireEvent.press(text)
    expect(toggle).not.toHaveBeenCalled()
    fireEvent(scroll, 'momentumScrollEnd')
    fireEvent.press(text)
    expect(animation).toHaveBeenCalledWith({
      duration: 450,
      update: {type: 'spring', springDamping: 1},
    })
    expect(toggle).toHaveBeenCalledTimes(1)
    rerender(
      <Footer
        altText="Alternative text"
        isAltExpanded
        onToggleAltExpanded={toggle}
      />,
    )
    expect(
      screen.getByText('Alternative text').props.numberOfLines,
    ).toBeUndefined()
    expect(screen.UNSAFE_getByType(ScrollView).props.scrollEnabled).toBe(true)
    animation.mockRestore()
  },
)
it.each([true, false])('waits for completed dismissal on iOS=%s', ios => {
  mockIos = ios
  const share = jest.fn()
  const save = jest.fn()
  render(<ImageMenu onPressShare={share} onPressSave={save} />)
  expect(modal().props.visible).toBe(false)
  open()
  expect(mockSpring).toHaveBeenCalledWith(1, {
    damping: 18,
    mass: 0.6,
    stiffness: 240,
  })
  expect(modal().props.visible).toBe(true)
  expect(measure).toHaveBeenCalledTimes(2)
  fireEvent.press(screen.getByRole('button', {name: 'Share image'}))
  expect(mockTiming).toHaveBeenLastCalledWith(
    0,
    {duration: 150},
    expect.any(Function),
  )
  expect(share).toHaveBeenCalledTimes(ios ? 0 : 1)
  finish(false)
  expect(mockSchedule).not.toHaveBeenCalled()
  expect(modal().props.visible).toBe(true)
  finish(true)
  expect(mockSchedule).toHaveBeenCalledTimes(1)
  expect(modal().props.visible).toBe(true)
  flush()
  expect(modal().props.visible).toBe(false)
  expect(share).toHaveBeenCalledTimes(ios ? 0 : 1)
  act(() => {
    ;(modal().props as ModalProps).onDismiss?.()
  })
  expect(share).toHaveBeenCalledTimes(1)
  act(() => {
    ;(modal().props as ModalProps).onDismiss?.()
  })
  expect(share).toHaveBeenCalledTimes(1)
  expect(save).not.toHaveBeenCalled()
})
it('uses iPad orientations and backdrop dismiss without an action', () => {
  mockIpad = true
  const share = jest.fn(),
    save = jest.fn()
  render(<ImageMenu onPressShare={share} onPressSave={save} />)
  open()
  expect(modal().props.supportedOrientations).toEqual([
    'portrait',
    'portrait-upside-down',
    'landscape-left',
    'landscape-right',
  ])
  fireEvent.press(screen.getByRole('button', {name: 'Close menu'}))
  finish(undefined)
  expect(mockSchedule).not.toHaveBeenCalled()
  finish(true)
  flush()
  act(() => {
    ;(modal().props as ModalProps).onDismiss?.()
  })
  expect(share).not.toHaveBeenCalled()
  expect(save).not.toHaveBeenCalled()
})

it('retains the animated menu geometry and style callback through parent rerenders', () => {
  const share = jest.fn(),
    save = jest.fn()
  const {rerender} = render(
    <ImageMenu onPressShare={share} onPressSave={save} />,
  )
  open()
  const cards = screen
    .UNSAFE_getAllByType(View)
    .map(v => StyleSheet.flatten(v.props.style as StyleProp<ViewStyle>))
    .filter(s => s?.transformOrigin === 'top left')
  expect(cards).toContainEqual(
    expect.objectContaining({
      top: 60,
      left: 11,
      opacity: 1,
      transform: [{scale: 1}],
    }),
  )
  const findShare = () =>
    screen.UNSAFE_root.findAll(
      v =>
        v.props.accessibilityLabel === 'Share image' &&
        typeof v.props.style === 'function',
    )[0]?.props.style
  const style = findShare()
  expect(typeof style).toBe('function')
  rerender(<ImageMenu onPressShare={jest.fn()} onPressSave={save} />)
  expect(findShare()).toBe(style)
})

it('remeasures the anchor after a genuine window dimension change', () => {
  const initialWindow = Dimensions.get('window')
  try {
    render(<ImageMenu onPressShare={() => {}} onPressSave={() => {}} />)
    open()
    expect(measure).toHaveBeenCalledTimes(2)
    mockAnchor = [30, 40, 32, 32]
    act(() =>
      Dimensions.set({
        window: {...initialWindow, width: initialWindow.width + 100},
      }),
    )
    expect(measure).toHaveBeenCalledTimes(3)
    const cards = screen
      .UNSAFE_getAllByType(View)
      .map(v => StyleSheet.flatten(v.props.style as StyleProp<ViewStyle>))
      .filter(s => s?.transformOrigin === 'top left')
    expect(cards).toContainEqual(expect.objectContaining({top: 78, left: 30}))
  } finally {
    act(() => Dimensions.set({window: initialWindow}))
  }
})
