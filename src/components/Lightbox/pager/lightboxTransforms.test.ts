import {
  applyRounding,
  createTransform,
  prependPan,
  prependPinch,
  prependScale,
  prependTransform,
  prependTranslate,
  readTransform,
  type TransformMatrix,
} from './lightboxTransforms'

it('creates an independent identity matrix for every gesture', () => {
  const a = createTransform(),
    b = createTransform()
  expect(a).toEqual([1, 0, 0, 0, 1, 0, 0, 0, 1])
  expect(a).not.toBe(b)
  prependTranslate(a, 3, 4)
  expect(readTransform(a)).toEqual([3, 4, 1])
  expect(readTransform(b)).toEqual([0, 0, 1])
})
it('composes pan and pinch around the original origin without replacing the matrix', () => {
  const a = createTransform()
  expect(prependPan(a, {x: 3, y: 4})).toBeUndefined()
  expect(prependPinch(a, 2, {x: 10, y: 20}, {x: 0, y: 0})).toBeUndefined()
  expect(readTransform(a)).toEqual([-7, -16, 2])
  expect(a).toEqual([2, 0, -7, 0, 2, -16, 0, 0, 1])
  prependScale(a, 0.5)
  expect(readTransform(a)).toEqual([-7, -16, 1])
})
it('rounds translation and quantizes both scale axes in the original order', () => {
  const matrix: TransformMatrix = [1.004, 0, -0.5, 0, 2, 1.5, 0, 0, 1]
  applyRounding(matrix)
  expect(matrix[0]).toBe(1.005)
  expect(matrix[4]).toBe(1.005)
  expect(Object.is(matrix[2], -0)).toBe(true)
  expect(matrix[5]).toBe(2)
})
it('multiplies ordinary affine matrices in place', () => {
  const a = createTransform()
  prependTranslate(a, 3, 4)
  const b = createTransform()
  prependScale(b, 2)
  prependTransform(a, b)
  expect(a).toEqual([2, 0, 3, 0, 2, 4, 0, 0, 1])
  expect(b).toEqual([2, 0, 0, 0, 2, 0, 0, 0, 1])
})
it('preserves sequential right-hand reads even when both arguments alias', () => {
  const a: TransformMatrix = [1, 2, 3, 4, 5, 6, 7, 8, 9]
  prependTransform(a, a)
  expect(a).toEqual([30, 36, 42, 182, 217, 252, 1729, 2060, 2391])
})
it('preserves raw getter and assignment order for matrix views', () => {
  const calls: string[] = []
  const a = new Proxy(createTransform(), {
    get(target, key, receiver) {
      calls.push('get:' + String(key))
      return Reflect.get(target, key, receiver) as unknown
    },
    set(target, key, value, receiver) {
      calls.push('set:' + String(key))
      return Reflect.set(target, key, value, receiver)
    },
  })
  expect(readTransform(a)).toEqual([0, 0, 1])
  expect(calls).toEqual(['get:0', 'get:2', 'get:5'])
  calls.length = 0
  applyRounding(a)
  expect(calls).toEqual([
    'get:2',
    'set:2',
    'get:5',
    'set:5',
    'get:0',
    'set:0',
    'get:0',
    'set:4',
  ])
})
