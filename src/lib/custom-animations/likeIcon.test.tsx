import {createElement, type ReactNode} from 'react'
import {render} from '@testing-library/react-native'

let mockReduced = false
let mockTheme = {
  palette: {pink: 'pink', contrast_500: 'grey'},
  atoms: {bg: {backgroundColor: 'white'}},
}
let mockMode: 'method' | 'undefined' | 'null' = 'method'
const mockAnimationTrace: unknown[][] = []
const mockKeyframes: unknown[] = []
const mockDurationTrace: unknown[][] = []
const mockIconTrace: unknown[][] = []
jest.mock('react-native', () => {
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  const React = jest.requireActual<typeof import('react')>('react')
  function MockView(props: Record<string, unknown>) {
    'use no memo'
    const {ref, children, ...rest} = props
    React.useImperativeHandle(
      ref as React.Ref<unknown>,
      () => {
        const style = props.style as {backgroundColor?: string} | undefined
        const name = style?.backgroundColor ?? 'heart'
        const host = {
          get animate() {
            mockAnimationTrace.push(['get', name])
            if (mockMode === 'null') return null
            if (mockMode === 'undefined') return undefined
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
  class Keyframe {
    durationV?: number
    definitions: unknown
    constructor(mockDefinitions: unknown) {
      this.definitions = mockDefinitions
      mockKeyframes.push(mockDefinitions)
    }
    duration(duration: number) {
      mockDurationTrace.push([
        this.definitions,
        duration,
        this instanceof Keyframe,
      ])
      this.durationV = duration
      return this
    }
  }
  function AnimatedView(props: Record<string, unknown>) {
    'use no memo'
    const {entering, children, ...rest} = props
    return React.createElement(
      RN.View,
      {...rest, testID: entering ? JSON.stringify(entering) : undefined},
      children as ReactNode,
    )
  }
  function LayoutConfig({children}: {children: ReactNode}) {
    return children
  }
  return {
    __esModule: true,
    default: {View: AnimatedView},
    Keyframe,
    LayoutAnimationConfig: LayoutConfig,
    useReducedMotion: () => mockReduced,
  }
})
jest.mock('#/alf', () => ({useTheme: () => mockTheme}))
jest.mock('#/components/icons/SvgIconHeart2', () => {
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  const React = jest.requireActual<typeof import('react')>('react')
  function Filled(props: Record<string, unknown>) {
    'use no memo'
    mockIconTrace.push(['filled', props])
    return React.createElement(RN.View, {...props, testID: 'filled'})
  }
  function Outline(props: Record<string, unknown>) {
    'use no memo'
    mockIconTrace.push(['outline', props])
    return React.createElement(RN.View, {...props, testID: 'outline'})
  }
  return {
    Heart2_Filled_Stroke2_Corner0_Rounded: Filled,
    Heart2_Stroke2_Corner0_Rounded: Outline,
  }
})
const NativePort: typeof import('./LikeIcon') = require('./LikeIcon.res.js')
const WebPort: typeof import('./LikeIcon') = require('./LikeIcon.web.res.js')
type State = {
  isLiked: boolean
  big?: boolean
  hasBeenToggled: boolean
  reduced?: boolean
  theme?: typeof mockTheme
}
const baseTheme = {
  palette: {pink: 'pink', contrast_500: 'grey'},
  atoms: {bg: {backgroundColor: 'white'}},
}
const secondTheme = {
  palette: {pink: 'hotpink', contrast_500: 'lightgrey'},
  atoms: {bg: {backgroundColor: 'black'}},
}
const sequence: State[] = [
  {isLiked: false, hasBeenToggled: false},
  {isLiked: true, hasBeenToggled: true},
  {isLiked: true, hasBeenToggled: true},
  {isLiked: false, hasBeenToggled: true},
  {isLiked: true, hasBeenToggled: true, reduced: true},
  {isLiked: false, hasBeenToggled: true, reduced: true},
  {isLiked: true, hasBeenToggled: true, big: true, theme: secondTheme},
  {isLiked: true, hasBeenToggled: true, big: true, theme: secondTheme},
  {isLiked: true, hasBeenToggled: false, big: true, theme: secondTheme},
  {isLiked: false, hasBeenToggled: false, big: true, theme: secondTheme},
]
function run(impl: typeof NativePort.AnimatedLikeIcon, states: State[]) {
  mockAnimationTrace.length = 0
  mockDurationTrace.length = 0
  mockIconTrace.length = 0
  const {theme, reduced, ...first} = states[0]
  mockTheme = theme ?? baseTheme
  mockReduced = !!reduced
  const screen = render(createElement(impl, first))
  const frames = [screen.toJSON()]
  for (const state of states.slice(1)) {
    const {theme, reduced, ...p} = state
    mockTheme = theme ?? baseTheme
    mockReduced = !!reduced
    screen.rerender(createElement(impl, p))
    frames.push(screen.toJSON())
  }
  screen.unmount()
  return {
    frames,
    animations: mockAnimationTrace.slice(),
    duration: mockDurationTrace.slice(),
    icons: mockIconTrace.slice(),
  }
}
test('native keyframe durations use the same builders and suppress reduced-motion animations', () => {
  expect(mockKeyframes).toHaveLength(3)
  expect(mockKeyframes[0]).toEqual({
    0: {transform: [{scale: 1}]},
    10: {transform: [{scale: 0.7}]},
    40: {transform: [{scale: 1.2}]},
    100: {transform: [{scale: 1}]},
  })
  const result = run(NativePort.AnimatedLikeIcon, sequence)
  expect(result.duration).toHaveLength(6)
  expect(
    result.duration.every(event => event[1] === 300 && event[2] === true),
  ).toBe(true)
  expect(result.icons).toHaveLength(8)
  expect(result.icons).toContainEqual([
    'filled',
    {style: {color: 'hotpink'}, width: 22},
  ])
  expect(result.icons).toContainEqual([
    'outline',
    {style: [{color: 'grey'}, {pointerEvents: 'none'}], width: 18},
  ])
})
test('web optional animate methods keep host receiver, three animations and the selected icon cache', () => {
  mockMode = 'method'
  const result = run(WebPort.AnimatedLikeIcon, sequence)
  const animations = result.animations.filter(event => event[0] === 'animate')
  expect(animations.map(event => event[1])).toEqual([
    'heart',
    'pink',
    'white',
    'heart',
    'pink',
    'white',
  ])
  expect(animations.every(event => event[2] === true)).toBe(true)
  expect(animations[0]?.[3]).toEqual([
    {transform: 'scale(1)'},
    {transform: 'scale(0.7)'},
    {transform: 'scale(1.2)'},
    {transform: 'scale(1)'},
  ])
  expect(animations[0]?.[4]).toEqual({
    duration: 600,
    easing: 'cubic-bezier(0.4, 0, 0.2, 1)',
    fill: 'forwards',
  })
  expect(result.icons).toHaveLength(7)
  for (const mode of ['undefined', 'null'] as const) {
    mockMode = mode
    const absent = run(WebPort.AnimatedLikeIcon, sequence)
    expect(absent.animations).toHaveLength(6)
    expect(absent.animations.every(event => event[0] === 'get')).toBe(true)
    expect(absent.frames).toEqual(result.frames)
  }
})
