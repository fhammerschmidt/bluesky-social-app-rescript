import {createElement, type ReactNode} from 'react'
import {View} from 'react-native'
import {render} from '@testing-library/react-native'

import * as Port from './PostControlButton'

const mockEvents: unknown[][] = []
const mockHaptics = {
  tap: () => mockEvents.push(['tap']),
  longPress: () => mockEvents.push(['longPress']),
}
const mockAtoms = {
  flex_row: {f: 1},
  align_center: {a: 1},
  gap_xs: {gap: 4},
  bg_transparent: {bg: 'transparent'},
  pointer_events_none: {pointerEvents: 'none'},
  user_select_none: {userSelect: 'none'},
  text_md: {fontSize: 18},
  text_sm: {fontSize: 14},
  font_semi_bold: {fontWeight: '600'},
}
const mockTheme = {
  palette: {contrast_500: 'grey'},
  atoms: {bg_contrast_25: {backgroundColor: 'white'}},
}
const mockCaptured: Record<string, unknown>[] = []
const mockText: Record<string, unknown>[] = []
const mockIcon: Record<string, unknown>[] = []
const mockRenderChild = (child: unknown, props: unknown) =>
  (child as (arg: unknown) => ReactNode)(props)
const mockArgs = {
  hovered: true,
  focused: false,
  pressed: true,
  disabled: false,
  interacting: true,
}
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => mockHaptics}))
jest.mock('#/components/Button', () => ({
  Button: (props: Record<string, unknown>) => {
    mockCaptured.push(props)
    const r = jest.requireActual<typeof import('react')>('react')
    const {View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    const child = props.children
    return r.createElement(
      View,
      null,
      typeof child === 'function'
        ? mockRenderChild(child, mockArgs)
        : (child as React.ReactNode),
    )
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: (props: Record<string, unknown>) => {
    mockText.push(props)
    return jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').Text,
        null,
        props.children as React.ReactNode,
      )
  },
}))
const icon = (props: Record<string, unknown>) => {
  mockIcon.push(props)
  return null
}
const last = <T,>(a: T[]) => a[a.length - 1]
const clear = () => {
  mockEvents.length = 0
  mockCaptured.length = 0
  mockIcon.length = 0
  mockText.length = 0
}
const event = {nativeEvent: {pageX: 1}}
const callback = (e: unknown) => mockEvents.push(['press', e === event])
const longCallback = (e: unknown) => mockEvents.push(['long', e === event])

test('forwards open props, merges hit slop and supplies the same render context', () => {
  clear()
  const child = createElement(
    View,
    null,
    createElement(Port.PostControlButtonIcon, {
      icon,
      style: {opacity: 0.5},
      width: 99,
      fill: 'red',
    }),
    createElement(Port.PostControlButtonText, {style: {fontSize: 7}}, '3'),
  )
  const ref = {current: null}
  const props = {
    label: 'button',
    ref,
    onPress: callback,
    onLongPress: longCallback,
    big: true,
    active: true,
    activeColor: 'red',
    hitSlop: {top: 1, right: 0},
    style: {padding: 99},
    color: 'negative',
    foo: 'open',
    children: (args: unknown) => {
      mockEvents.push(['render', args === mockArgs])
      return child
    },
  }
  const screen = render(createElement(Port.PostControlButton, props as never))
  const captured = last(mockCaptured)
  expect(captured).toMatchObject({
    style: {padding: 99},
    color: 'negative',
    foo: 'open',
    hitSlop: {top: 1, bottom: 10, left: 10, right: 0},
  })
  expect(captured.ref).toBe(ref)
  expect(last(mockIcon)).toMatchObject({
    width: 22,
    fill: 'red',
    style: [{color: 'red'}, mockAtoms.pointer_events_none, {opacity: 0.5}],
  })
  expect(last(mockText)).toMatchObject({
    style: [
      {color: 'red'},
      mockAtoms.user_select_none,
      mockAtoms.text_md,
      mockAtoms.font_semi_bold,
      {includeFontPadding: false, textAlignVertical: 'center'},
      {fontSize: 7},
    ],
  })
  expect(mockEvents).toEqual([['render', true]])
  const press = captured.onPress as (e: unknown) => unknown
  const long = captured.onLongPress as (e: unknown) => unknown
  expect([press(event), long(event)]).toEqual([undefined, undefined])
  expect(mockEvents).toEqual([
    ['render', true],
    ['tap'],
    ['press', true],
    ['longPress'],
    ['long', true],
  ])
  screen.unmount()
})
test('keeps haptic callbacks stable for unchanged callback/haptic inputs and updates context', () => {
  clear()
  const child = createElement(Port.PostControlButtonIcon, {icon})
  const props = {
    onPress: callback,
    onLongPress: longCallback,
    children: child,
    label: 'x',
    big: false,
    active: false,
    activeColor: 'red',
  }
  const screen = render(createElement(Port.PostControlButton, props as never))
  const first = last(mockCaptured)
  expect(last(mockIcon).width).toBe(18)
  screen.rerender(
    createElement(Port.PostControlButton, {
      ...props,
      big: true,
      active: true,
    } as never),
  )
  const second = last(mockCaptured)
  expect(second.onPress).toBe(first.onPress)
  expect(second.onLongPress).toBe(first.onLongPress)
  expect(last(mockIcon).width).toBe(22)
  expect((last(mockIcon).style as unknown[])[0]).toEqual({color: 'red'})
  screen.unmount()
})
