import {createElement, type ReactNode} from 'react'
import {Text, View} from 'react-native'
import {act, render} from '@testing-library/react-native'

const Web = jest.requireActual<typeof import('../../DraggableList')>(
  '../../DraggableList.web.res.js',
).SortableList
jest.mock('#/alf', () => ({
  useTheme: () => ({
    atoms: {
      bg_contrast_25: {backgroundColor: '#eee'},
      text_contrast_medium: {color: '#777'},
    },
  }),
}))
jest.mock('#/components/icons/SvgIconDotGrid', () => ({
  DotGrid2x3_Stroke2_Corner0_Rounded: () => null,
}))
type Item = {key: string; extra: object}
const items: Item[] = ['a', 'b', 'c'].map(key => ({key, extra: {key}}))
function run(start: number, delta: number, cancel: boolean) {
  let current = items
  const trace: unknown[][] = []
  let screen: ReturnType<typeof render>
  const target = {
    setPointerCapture(this: unknown, id: number) {
      trace.push(['capture', id, this === target])
    },
  }
  const view = () =>
    createElement(Web<Item>, {
      data: current,
      keyExtractor: item => item.key,
      itemHeight: 44,
      onDragStart: () => trace.push(['start']),
      onDragEnd: () => trace.push(['end']),
      onReorder: data => {
        trace.push([
          'reorder',
          data.map(x => x.key),
          data.every(x => items.includes(x)),
        ])
        current = data
        screen.rerender(view())
      },
      renderItem: (item: Item, dragHandle: ReactNode) =>
        createElement(View, {}, dragHandle, createElement(Text, {}, item.key)),
    })
  screen = render(view())
  type Pointer = {
    target: typeof target
    pointerId: number
    clientY: number
    preventDefault: () => void
  }
  type PointerProps = {
    onPointerMove?: (e: Pointer) => void
    onPointerDown?: (e: Pointer) => void
    onPointerUp?: () => void
    onPointerCancel?: () => void
    style?: unknown
  }
  type RowStyle = {
    position?: string
    zIndex: number
    scale: number
    transform: unknown
  }
  const container = () =>
    screen
      .UNSAFE_getAllByType(View)
      .map(v => v.props as PointerProps)
      .find(v => typeof v.onPointerMove === 'function')!
  const handles = () =>
    screen
      .UNSAFE_getAllByType('div' as never)
      .map(v => v.props as PointerProps)
      .filter(v => typeof v.onPointerDown === 'function')
  const rows = () =>
    screen.UNSAFE_getAllByType(View).flatMap(v => {
      const style = (v.props as PointerProps).style
      if (!Array.isArray(style)) return []
      const first = (style as RowStyle[])[0]
      return first?.position === 'absolute' ? [first] : []
    })
  const event = (clientY: number): Pointer => ({
    target,
    pointerId: 19,
    clientY,
    preventDefault: () => {
      trace.push(['prevent'])
    },
  })
  act(() => container().onPointerMove!(event(100)))
  expect(trace).toEqual([])
  act(() => handles()[start].onPointerDown!(event(100)))
  act(() => container().onPointerMove!(event(100 + delta)))
  const during = rows()
  act(() => container()[cancel ? 'onPointerCancel' : 'onPointerUp']!())
  act(() => container().onPointerUp!())
  const after = rows()
  screen.unmount()
  return {trace, during, after, order: current.map(x => x.key)}
}
it('captures the original event target, shifts neighboring rows, and reorders exact objects', () => {
  const r = run(0, 70, false)
  expect(r.trace).toEqual([
    ['prevent'],
    ['capture', 19, true],
    ['start'],
    ['prevent'],
    ['reorder', ['b', 'c', 'a'], true],
    ['end'],
  ])
  expect(r.order).toEqual(['b', 'c', 'a'])
  expect(r.during[0]).toMatchObject({
    transform: [{translateY: 70}],
    zIndex: 999,
    scale: 1.03,
  })
  expect(r.during[1]).toMatchObject({transform: [{translateY: -44}], zIndex: 0})
  expect(r.after.every(s => s.zIndex === 0 && s.scale === 1)).toBe(true)
})
it('clamps both bounds, allows cancel to commit as before, and keeps no-move inert', () => {
  const down = run(1, 500, false)
  expect(down.order).toEqual(['a', 'c', 'b'])
  expect(down.during[1]).toMatchObject({transform: [{translateY: 44}]})
  const up = run(1, -500, true)
  expect(up.order).toEqual(['b', 'a', 'c'])
  expect(up.during[1]).toMatchObject({transform: [{translateY: -44}]})
  const same = run(1, 5, false)
  expect(same.order).toEqual(['a', 'b', 'c'])
  expect(same.trace).toEqual([
    ['prevent'],
    ['capture', 19, true],
    ['start'],
    ['prevent'],
    ['end'],
  ])
})
