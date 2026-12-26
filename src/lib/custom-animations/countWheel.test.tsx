import {createElement, type ReactNode, useEffect} from 'react'
import {Text} from 'react-native'
import {render} from '@testing-library/react-native'

let mockReduced = false
let mockAnimateMode: 'method' | 'undefined' | 'null' = 'method'
const mockAnimationTrace: unknown[][] = []
const mockRenderTrace: number[] = []
const mockMountTrace: unknown[][] = []
jest.mock('react-native', () => {
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  const React = jest.requireActual<typeof import('react')>('react')
  function MockView(props: Record<string, unknown>) {
    'use no memo'
    const {ref, children, ...rest} = props
    React.useImperativeHandle(
      ref as React.Ref<unknown>,
      () => {
        const name = props['aria-disabled'] ? 'previous' : 'current'
        const host = {
          get animate() {
            mockAnimationTrace.push(['get', name])
            if (mockAnimateMode === 'null') return null
            if (mockAnimateMode === 'undefined') return undefined
            return function (this: unknown, frames: unknown, options: unknown) {
              mockAnimationTrace.push([
                'animate',
                name,
                this === host,
                frames,
                options,
              ])
              return 'ignored'
            }
          },
        }
        return host
      },
      [],
    )
    return React.createElement(RN.View, rest, children as ReactNode)
  }
  return Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(RN),
      View: {enumerable: true, value: MockView},
    },
  )
})
jest.mock('react-native-reanimated', () => {
  const React = jest.requireActual<typeof import('react')>('react')
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  function AnimatedView(props: Record<string, unknown>) {
    'use no memo'
    const {entering, children, ...rest} = props
    const name =
      typeof entering === 'function' ? entering.name.toLowerCase() : undefined
    return React.createElement(
      RN.View,
      {...rest, testID: name},
      children as ReactNode,
    )
  }
  function LayoutConfig({children}: {children: ReactNode}) {
    return children
  }
  return {
    __esModule: true,
    default: {View: AnimatedView},
    LayoutAnimationConfig: LayoutConfig,
    useReducedMotion: () => mockReduced,
    Easing: {
      cubic: (x: number) => x * x * x,
      out: (f: (x: number) => number) => (x: number) => 1 - f(1 - x),
    },
    withTiming: (value: number, config: unknown) => ({value, config}),
  }
})
jest.mock('#/alf', () => ({
  atoms: {
    justify_center: {justifyContent: 'center'},
    absolute: {position: 'absolute'},
  },
}))
const NativePort: typeof import('./CountWheel') = require('./CountWheel.res.js')
const WebPort: typeof import('./CountWheel') = require('./CountWheel.web.res.js')
function CountChild({count}: {count: number}) {
  useEffect(() => {
    mockMountTrace.push(['mount', count])
    return () => {
      mockMountTrace.push(['unmount', count])
    }
  }, [])
  return <Text>{count}</Text>
}
const renderCount = ({count}: {count: number}) => {
  mockRenderTrace.push(count)
  return createElement(CountChild, {count})
}
type State = {
  count: number
  isToggled: boolean
  hasBeenToggled: boolean
  reduced?: boolean
}
const sequence: State[] = [
  {count: 2, isToggled: false, hasBeenToggled: false},
  {count: 3, isToggled: true, hasBeenToggled: true},
  {count: 2, isToggled: false, hasBeenToggled: true},
]
function run(impl: typeof NativePort.CountWheel, states: State[]) {
  mockAnimationTrace.length = 0
  mockRenderTrace.length = 0
  mockMountTrace.length = 0
  const {reduced, ...first} = states[0]
  mockReduced = !!reduced
  const screen = render(createElement(impl, {...first, renderCount}))
  const frames = [screen.toJSON()]
  for (const state of states.slice(1)) {
    const {reduced, ...props} = state
    mockReduced = !!reduced
    screen.rerender(createElement(impl, {...props, renderCount}))
    frames.push(screen.toJSON())
  }
  screen.unmount()
  return {
    frames,
    animations: mockAnimationTrace.slice(),
    mounts: mockMountTrace.slice(),
    renders: mockRenderTrace.slice(),
  }
}
test('native count wheel remounts keyed children for entering and exiting direction', () => {
  const result = run(NativePort.CountWheel, sequence)
  const frames = JSON.stringify(result.frames)
  expect(frames).toContain('enteringup')
  expect(frames).toContain('exitingup')
  expect(frames).toContain('enteringdown')
  expect(frames).toContain('exitingdown')
  expect(
    result.mounts.filter(event => event[0] === 'mount').length,
  ).toBeGreaterThan(3)
})

test('web animation calls retain host receiver, direction and native optional method behavior', () => {
  mockAnimateMode = 'method'
  const result = run(WebPort.CountWheel, sequence)
  const animations = result.animations.filter(event => event[0] === 'animate')
  expect(animations).toHaveLength(4)
  expect(animations[0]).toEqual([
    'animate',
    'current',
    true,
    [
      {opacity: 0, transform: 'translateY(18px)'},
      {opacity: 1, transform: 'translateY(0)'},
    ],
    {duration: 400, easing: 'cubic-bezier(0.4, 0, 0.2, 1)', fill: 'forwards'},
  ])
  expect(animations[1]?.[1]).toBe('previous')
  expect(animations[2]?.[3]).toEqual([
    {opacity: 0, transform: 'translateY(-18px)'},
    {opacity: 1, transform: 'translateY(0)'},
  ])
  for (const mode of ['undefined', 'null'] as const) {
    mockAnimateMode = mode
    const absent = run(WebPort.CountWheel, sequence)
    expect(absent.animations.every(event => event[0] === 'get')).toBe(true)
    expect(absent.animations).toHaveLength(4)
    expect(absent.frames).toEqual(result.frames)
  }
})

const {
  decideShouldRoll,
}: {
  decideShouldRoll: (isSet: boolean, count: number) => boolean
} = require('./CountAnimation.res.js')
test('count-wheel rolling thresholds retain direction and large count boundaries', () => {
  for (const [count, on, off] of [
    [0, false, false],
    [1, false, true],
    [2, true, true],
    [999, true, true],
    [1000, true, false],
    [1099, false, true],
    [1100, true, false],
    [1001, false, false],
    [NaN, false, false],
  ] as const) {
    expect(decideShouldRoll(true, count)).toBe(on)
    expect(decideShouldRoll(false, count)).toBe(off)
  }
})
