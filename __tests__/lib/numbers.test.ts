import {clamp} from '../../src/lib/numbers'

describe('clamp', () => {
  const inputs: [number, number, number][] = [
    [100, 0, 200],
    [100, 0, 100],
    [0, 0, 100],
    [100, 0, -1],
    [4, 1, 1],
    [100, -100, 0],
    [400, 100, -100],
    [70, -1, 1],
    [Infinity, Infinity, Infinity],
  ]
  const outputs = [100, 100, 0, -1, 1, 0, -100, 1, Infinity]

  it('correctly clamps any given number and range', () => {
    for (let i = 0; i < inputs.length; i++) {
      const input = inputs[i]
      const result = clamp(...input)
      expect(result).toEqual(outputs[i])
    }
  })
})

it('preserves JavaScript numeric edge cases', () => {
  expect(Object.is(clamp(-0, -1, 1), -0)).toBe(true)
  expect(clamp(NaN, 0, 1)).toBeNaN()
  expect(clamp(2 ** 40 + 0.5, 0, Infinity)).toBe(2 ** 40 + 0.5)
})
