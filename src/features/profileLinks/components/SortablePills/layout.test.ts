import {
  GAP,
  GRIP_ZONE,
  HOLD_MS,
  isSameSet,
  layoutFor,
  rowHeightFor,
  TRAILING,
} from './types'

test('original wrap layout, half-pixel tolerance, trailing pill and missing measurements', () => {
  expect([GAP, GRIP_ZONE, HOLD_MS, TRAILING]).toEqual([
    8,
    36,
    250,
    '__trailing',
  ])
  const sizes = {
    a: {w: 50, h: 30},
    b: {w: 42.5, h: 20},
    c: {w: 60, h: 25},
    [TRAILING]: {w: 20, h: 10},
  }
  const frames = layoutFor(['a', 'missing', 'b', 'c'], sizes, 100, true)
  expect(frames).toEqual({
    a: {x: 0, y: 0, w: 50, h: 30},
    b: {x: 58, y: 0, w: 42.5, h: 20},
    c: {x: 0, y: 38, w: 60, h: 25},
    [TRAILING]: {x: 68, y: 38, w: 20, h: 10},
  })
  expect(rowHeightFor(frames)).toBe(63)
  expect(layoutFor(['a', 'b'], sizes, 99.9, false).b.y).toBe(38)
  expect(rowHeightFor({a: {x: 0, y: 12, w: 2, h: 0}}, {a: {w: 2, h: 3}})).toBe(
    15,
  )
  expect(rowHeightFor({a: {x: 0, y: 12, w: 2, h: 0}})).toBe(12)
  expect(isSameSet(['a', 'b'], ['b', 'a'])).toBe(true)
  expect(isSameSet(['a'], ['a', 'b'])).toBe(false)
  // Preserve the original length + membership rule, even for duplicate keys.
  expect(isSameSet(['a', 'a'], ['a', 'b'])).toBe(true)
})

test('no frames, missing dimensions, nonfinite widths and fallback height', () => {
  expect(layoutFor([], {}, 20, false)).toEqual({})
  expect(layoutFor(['a'], {}, 20, false)).toEqual({})
  expect(
    layoutFor(['a', 'b'], {a: {w: Infinity, h: 4}, b: {w: 2, h: 3}}, 20, false),
  ).toEqual({a: {x: 0, y: 0, w: Infinity, h: 4}, b: {x: 0, y: 12, w: 2, h: 3}})
  expect(rowHeightFor({a: {x: 0, y: 3, w: 1, h: NaN}}, {a: {w: 1, h: 8}})).toBe(
    11,
  )
  expect(rowHeightFor({})).toBe(0)
})
