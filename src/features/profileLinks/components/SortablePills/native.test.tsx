import {type PropsWithChildren, useRef as mockUseRef} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {act, renderAsync} from '@testing-library/react-native'

import {SortablePills} from '../SortablePills'

type Layout = {nativeEvent: {layout: {width: number; height: number}}}
type AnimatedProps = PropsWithChildren<{
  onLayout?: (e: Layout) => void
  style?: unknown
  pointerEvents?: string
}>
type DragConfig = {
  manualActivation?: boolean
  activateAfterLongPress?: number
  onTouchesDown?: (e: {
    changedTouches: {x: number}[]
    handlerTag: number
  }) => void
  onTouchesMove?: (e: {handlerTag: number}) => void
  onActivate: () => void
  onUpdate: (e: {translationX: number; translationY: number}) => void
  onFinalize: () => void
}
const mockAnimated = jest.fn((_props: AnimatedProps) => {})
const mockDetectors = jest.fn((_gesture: DragConfig[]) => {})
const mockFrame = jest.fn((_callback: () => void, _active: boolean) => {})
const mockTrace: unknown[][] = []
const mockHandle = {
  setActive: (v: boolean) => mockTrace.push(['frameActive', v]),
}
const mockHaptics = {
  dragStart: () => mockTrace.push(['dragStart']),
  selection: () => mockTrace.push(['selection']),
}
jest.mock('#/alf', () => ({
  atoms: {
    absolute: {position: 'absolute'},
    relative: {position: 'relative'},
    w_full: {width: '100%'},
  },
  useTheme: () => ({palette: {black: '#000'}}),
  web: () => undefined,
}))
jest.mock('#/env', () => ({IS_IOS: true}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => mockHaptics}))
jest.mock('react-native-worklets', () => ({
  scheduleOnRN: (fn: (...args: never[]) => void, ...args: never[]) => {
    mockTrace.push(['schedule', args])
    fn(...args)
  },
}))
jest.mock('react-native-gesture-handler', () => ({
  GestureStateManager: {
    fail: (tag: number) => mockTrace.push(['fail', tag]),
    activate: (tag: number) => mockTrace.push(['activate', tag]),
  },
  usePanGesture: (config: DragConfig) => config,
  useCompetingGestures: (a: DragConfig, b: DragConfig) => [a, b],
  GestureDetector: ({
    gesture,
    children,
  }: PropsWithChildren<{gesture: DragConfig[]}>) => {
    'use no memo'
    mockDetectors(gesture)
    return <MockView>{children}</MockView>
  },
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (props: AnimatedProps) => {
      'use no memo'
      mockAnimated(props)
      return (
        <MockView
          onLayout={props.onLayout}
          style={props.style as never}
          pointerEvents={props.pointerEvents as never}>
          {props.children}
        </MockView>
      )
    },
  },
  useSharedValue: <T,>(initial: T) => {
    const ref = mockUseRef({
      value: initial,
      get: () => ref.current.value,
      set: (value: T) => {
        ref.current.value = value
      },
    })
    return ref.current
  },
  useFrameCallback: (fn: () => void, active: boolean) => {
    mockFrame(fn, active)
    return mockHandle
  },
  useAnimatedStyle: (fn: () => unknown) => fn(),
  withTiming: (v: number, _options: unknown) => v,
}))
const items = ['c', 'a', 'b'].map(key => ({
  key,
  label: key.toUpperCase(),
  node: <MockText>{`node-${key}`}</MockText>,
  ghost: <MockText>{`ghost-${key}`}</MockText>,
}))
const layout = (width: number, height = 20): Layout => ({
  nativeEvent: {layout: {width, height}},
})
const latestRoot = () =>
  mockAnimated.mock.calls
    .map(([p]) => p)
    .filter(
      p =>
        Array.isArray(p.style) &&
        (p.style as unknown[]).some(
          s =>
            typeof s === 'object' &&
            s !== null &&
            'position' in s &&
            s.position === 'relative',
        ),
    )
    .at(-1)!
const latestGestures = () =>
  mockDetectors.mock.calls.map(([p]) => p).slice(-items.length)
async function cases(C: typeof SortablePills) {
  jest.clearAllMocks()
  mockTrace.length = 0
  const reorder = jest.fn((keys: string[]) => mockTrace.push(['reorder', keys]))
  const dragState = jest.fn((dragging: boolean) =>
    mockTrace.push(['dragState', dragging]),
  )
  const tree = await renderAsync(
    <C
      items={items}
      onReorder={reorder}
      onDragStateChange={dragState}
      trailing={<MockText>trailing</MockText>}
    />,
  )
  expect(tree.getByText('node-a')).toBeTruthy()
  expect(tree.queryByText('ghost-a')).toBeNull()
  const measurements = mockAnimated.mock.calls
    .map(([p]) => p)
    .filter(p => p.onLayout && p !== latestRoot())
  expect(measurements).toHaveLength(4)
  act(() => {
    latestRoot().onLayout?.(layout(145))
    measurements.forEach(p => p.onLayout?.(layout(60)))
  })
  const gestures = latestGestures()
  const grip = gestures[0][0]
  const hold = gestures[0][1]
  expect(grip.manualActivation).toBe(true)
  expect(hold.activateAfterLongPress).toBe(250)
  expect(grip.onActivate).toBe(hold.onActivate)
  act(() => grip.onTouchesDown?.({changedTouches: [{x: 2}], handlerTag: 1}))
  act(() => grip.onTouchesMove?.({handlerTag: 2}))
  expect(mockTrace.slice(-2)).toEqual([
    ['fail', 1],
    ['activate', 2],
  ])
  act(() => grip.onActivate())
  expect(tree.getByText('ghost-a')).toBeTruthy()
  expect(dragState).toHaveBeenLastCalledWith(true)
  // Move a left over c, then release on the new placeholder.
  act(() => grip.onUpdate({translationX: -75, translationY: 0}))
  act(() => grip.onFinalize())
  for (let i = 0; i < 60 && tree.queryByText('ghost-a'); i++)
    act(() => mockFrame.mock.lastCall![0]())
  expect(tree.queryByText('ghost-a')).toBeNull()
  expect(dragState.mock.calls).toEqual([[true], [false]])
  expect(reorder).toHaveBeenLastCalledWith(['a', 'c', 'b'])
  expect(mockTrace.some(t => t[0] === 'selection')).toBe(true)
  expect(mockTrace.filter(t => t[0] === 'frameActive')).toEqual([
    ['frameActive', true],
    ['frameActive', false],
  ])
  const out = {
    trace: [...mockTrace],
    reorders: [...reorder.mock.calls],
    drag: [...dragState.mock.calls],
  }
  await tree.unmountAsync()
  return out
}
test('native row preserves grip/hold, stable rendered order and drag/settle callback sequence', async () => {
  await cases(SortablePills)
})
