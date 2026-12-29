import {
  createElement as mockCreateElement,
  type PropsWithChildren,
  useRef as mockUseRef,
} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {act, render} from '@testing-library/react-native'

import {SortableList} from '../../DraggableList'

type Item = {key: string; payload: object}
type Shared<T> = {value: T; get: () => T; set: (v: T) => void}
type Gesture = {
  onActivate: () => void
  onUpdate: (e: {translationY: number}) => void
  onDeactivate: () => void
  onFinalize: () => void
}
type StyleProps = PropsWithChildren<{
  style?: unknown
  testID?: string
  hitSlop?: unknown
  ref?: unknown
}>
const mockTrace: unknown[][] = []
const mockQueue: (() => void)[] = []
const mockFinish: ((finished: boolean) => void)[] = []
const mockShared: Shared<unknown>[] = []
const mockGestures: Gesture[] = []
const mockStyles: (() => unknown)[] = []
const mockViews: StyleProps[] = []
const mockFrames: (() => void)[] = []
let mockIos = true
let mockMeasureFailure = false
const mockScrollRef = {current: null}
const mockScrollOffset = {get: () => 10}
const mockConfig = {stiffness: 100}
const mockHaptics = {
  dragStart: () => mockTrace.push(['haptic', 'start']),
  selection: () => mockTrace.push(['haptic', 'selection']),
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => ({
    atoms: {
      bg_contrast_25: {backgroundColor: '#eee'},
      text_contrast_medium: {color: '#777'},
    },
  }),
  web: () => undefined,
}))
jest.mock('#/env', () => ({
  get IS_IOS() {
    return mockIos
  },
}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => mockHaptics}))
jest.mock('#/components/icons/SvgIconDotGrid', () => ({
  DotGrid2x3_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('react-native-worklets', () => ({
  scheduleOnRN: (fn: (...args: never[]) => void, ...args: never[]) => {
    mockTrace.push(['schedule', args])
    mockQueue.push(() => fn(...args))
  },
}))
jest.mock('react-native-gesture-handler', () => ({
  usePanGesture: (g: Gesture) => {
    mockGestures.push(g)
    return g
  },
  GestureDetector: ({children}: PropsWithChildren) =>
    mockCreateElement(MockView, {}, children),
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (p: StyleProps) => {
      mockViews.push(p)
      return mockCreateElement(MockView, {testID: p.testID}, p.children)
    },
  },
  get Reanimated3DefaultSpringConfig() {
    return mockConfig
  },
  useSharedValue: <T,>(initial: T) => {
    const ref: {current: Shared<T>} = mockUseRef<Shared<T>>({
      value: initial,
      get: () => ref.current.value,
      set: (value: T) => {
        ref.current.value = value
      },
    })
    if (!mockShared.includes(ref.current as Shared<unknown>))
      mockShared.push(ref.current as Shared<unknown>)
    return ref.current
  },
  useAnimatedRef: () => mockUseRef(null),
  useAnimatedStyle: (fn: () => unknown) => {
    mockStyles.push(fn)
    return fn()
  },
  useFrameCallback: (fn: () => void) => {
    mockFrames.push(fn)
    return {setActive: () => {}}
  },
  withTiming: (v: number, p: unknown, finish?: (finished: boolean) => void) => {
    mockTrace.push(['timing', v, p])
    if (finish) mockFinish.push(finish)
    return v
  },
  withSpring: (v: number, p: unknown) => {
    mockTrace.push(['spring', v, p === mockConfig])
    return v
  },
  measure: (ref: unknown) => {
    mockTrace.push(['measure', ref === mockScrollRef])
    return mockMeasureFailure
      ? null
      : {pageY: ref === mockScrollRef ? 100 : 110, height: 132}
  },
  scrollTo: (ref: unknown, x: number, y: number, animated: boolean) => {
    mockTrace.push(['scroll', ref === mockScrollRef, x, y, animated])
  },
}))
const items: Item[] = ['a', 'b', 'c'].map(key => ({key, payload: {key}}))
const keyExtractor = (item: Item) => item.key
function control(
  Component: typeof SortableList,
  scenario:
    | 'reorder'
    | 'cancel'
    | 'cancelAtRest'
    | 'interrupted'
    | 'stale'
    | 'noScroll'
    | 'measureRetry',
  ios: boolean,
) {
  mockIos = ios
  mockMeasureFailure = scenario === 'measureRetry'
  for (const a of [
    mockTrace,
    mockQueue,
    mockFinish,
    mockShared,
    mockGestures,
    mockStyles,
    mockViews,
    mockFrames,
  ])
    a.length = 0
  const trace: unknown[][] = []
  let current = items
  let screen: ReturnType<typeof render>
  const onReorder = (data: Item[]) => {
    trace.push([
      'reorder',
      data.map(x => x.key),
      data.every(x => items.includes(x)),
    ])
    current = data
    screen.rerender(view())
  }
  const onDragStart = () => trace.push(['start'])
  const onDragEnd = () => trace.push(['end'])
  const view = () =>
    mockCreateElement(Component<Item>, {
      data: current,
      keyExtractor,
      itemHeight: 44,
      onReorder,
      onDragStart,
      onDragEnd,
      ...(scenario === 'noScroll'
        ? {}
        : {
            scrollRef: mockScrollRef as never,
            scrollOffset: mockScrollOffset as never,
          }),
      renderItem: (item, handle) =>
        mockCreateElement(
          MockView,
          {},
          handle,
          mockCreateElement(MockText, {}, item.key),
        ),
    })
  screen = render(view())
  const initialTree = screen.toJSON()
  const initialViews = mockViews.map(p => ({
    style: p.style,
    testID: p.testID,
    hitSlop: p.hitSlop,
    hasRef: !!p.ref,
  }))
  const state = () => structuredClone(mockShared[0].value)
  type Snapshot = {
    phase: string
    state: unknown
    dragY: unknown
    scrollCompensation: unknown
    isGestureActive: unknown
    styles: unknown[]
    order: string[]
  }
  const snapshots: Snapshot[] = []
  const flush = () => {
    while (mockQueue.length) act(() => mockQueue.shift()!())
  }
  const records = () => mockStyles.slice(-current.length).map(fn => fn())
  const capture = (phase: string) =>
    snapshots.push({
      phase,
      state: state(),
      dragY: mockShared[1].value,
      scrollCompensation: mockShared[2].value,
      isGestureActive: mockShared[3].value,
      styles: records(),
      order: current.map(x => x.key),
    })
  const g = () => mockGestures.slice(-current.length)
  const frame = () => mockFrames.at(-1)!()
  capture('idle')
  const initialGesture = g()[0]
  screen.rerender(view())
  const stableCommit = initialGesture.onDeactivate === g()[0].onDeactivate
  act(() => g()[0].onActivate())
  flush()
  capture('activate')
  act(() =>
    g()[0].onUpdate({translationY: scenario === 'cancelAtRest' ? 0 : 70}),
  )
  flush()
  capture('move')
  act(frame)
  capture('frame')
  if (scenario === 'measureRetry') {
    mockMeasureFailure = false
    act(frame)
    capture('measurementRetry')
  }
  if (scenario === 'cancel' || scenario === 'cancelAtRest') {
    act(() => g()[0].onUpdate({translationY: 0}))
    act(() => g()[0].onFinalize())
    flush()
    capture('cancel')
  } else {
    act(() => g()[0].onDeactivate())
    capture('snap')
    if (scenario === 'interrupted') {
      act(() => g()[1].onActivate())
      flush()
      capture('interrupted')
      act(() => mockFinish.shift()!(false))
      capture('cancelledTiming')
    } else {
      if (scenario === 'stale') {
        current = [items[0], items[2]]
        screen.rerender(view())
        capture('externalChange')
      }
      act(() => mockFinish.shift()!(true))
      flush()
      capture('finish')
    }
  }
  const result = {
    initialTree,
    initialViews,
    stableCommit,
    snapshots,
    trace,
    workletTrace: structuredClone(mockTrace),
  }
  screen.unmount()
  return result
}
it('keeps the original drop callback stable and commits snapped slots before scheduling reorder', () => {
  for (const ios of [true, false]) {
    const result = control(SortableList, 'reorder', ios)
    expect(result.stableCommit).toBe(true)
    expect(
      result.initialViews.filter(p => p.testID === 'feed-drag-handle'),
    ).toHaveLength(3)
    expect(
      result.initialViews.find(p => p.testID === 'feed-drag-handle')?.hitSlop,
    ).toEqual({top: 8, bottom: 8, left: 8, right: 8})
    expect(
      result.snapshots.find(s => s.phase === 'move')?.styles[0],
    ).toMatchObject(
      ios
        ? {zIndex: 999, shadowOpacity: 0.08, shadowRadius: 4}
        : {zIndex: 999, elevation: 3},
    )
    expect(result.snapshots.find(s => s.phase === 'snap')).toMatchObject({
      dragY: 88,
      isGestureActive: false,
      order: ['a', 'b', 'c'],
    })
    expect(result.snapshots.at(-1)).toMatchObject({
      state: {slots: {b: 0, c: 1, a: 2}, activeKey: '', dragStartSlot: -1},
      dragY: 0,
      order: ['b', 'c', 'a'],
    })
    expect(result.trace).toEqual([
      ['start'],
      ['reorder', ['b', 'c', 'a'], true],
      ['end'],
    ])
    expect(result.workletTrace).toContainEqual(['scroll', true, 0, 14, false])
  }
})
it('interrupts a settling drop with a new drag and discards a stale reorder', () => {
  const interrupted = control(SortableList, 'interrupted', true)
  expect(interrupted.trace).toEqual([
    ['start'],
    ['reorder', ['b', 'c', 'a'], true],
    ['end'],
    ['start'],
  ])
  expect(interrupted.snapshots.at(-1)).toMatchObject({
    state: {activeKey: 'b', dragStartSlot: 0},
    isGestureActive: true,
    dragY: 0,
  })
  const stale = control(SortableList, 'stale', false)
  expect(stale.trace).toEqual([['start'], ['end']])
  expect(stale.snapshots.at(-1)).toMatchObject({
    state: {slots: {a: 0, c: 1}, activeKey: '', dragStartSlot: -1},
    order: ['a', 'c'],
  })
})
it('preserves frame measurement retries, missing scroll props and original cancellation boundaries', () => {
  const noScroll = control(SortableList, 'noScroll', true)
  expect(
    noScroll.workletTrace.filter(x => x[0] === 'measure' || x[0] === 'scroll'),
  ).toEqual([])
  expect(
    noScroll.snapshots.find(s => s.phase === 'frame')?.scrollCompensation,
  ).toBe(0)
  const retry = control(SortableList, 'measureRetry', true)
  expect(retry.workletTrace.filter(x => x[0] === 'measure')).toEqual([
    ['measure', true],
    ['measure', false],
    ['measure', true],
    ['measure', false],
  ])
  expect(
    retry.snapshots.find(s => s.phase === 'frame')?.scrollCompensation,
  ).toBe(0)
  expect(
    retry.snapshots.find(s => s.phase === 'measurementRetry')
      ?.scrollCompensation,
  ).toBe(4)
  const cancelled = control(SortableList, 'cancel', true)
  expect(cancelled.trace).toEqual([['start']])
  expect(cancelled.snapshots.at(-1)).toMatchObject({
    state: {activeKey: 'a'},
    dragY: 4,
    isGestureActive: false,
  })
  const atRest = control(SortableList, 'cancelAtRest', false)
  expect(atRest.trace).toEqual([['start'], ['end']])
  expect(atRest.snapshots.at(-1)).toMatchObject({
    state: {activeKey: '', dragStartSlot: -1},
    dragY: 0,
    isGestureActive: false,
  })
})
