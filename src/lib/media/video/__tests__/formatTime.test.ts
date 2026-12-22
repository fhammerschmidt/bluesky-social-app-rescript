import {formatTime} from '../formatTime'

describe('formatTime', () => {
  it('formats seconds as minutes and seconds', () => {
    expect(formatTime(0)).toBe('0:00')
    expect(formatTime(65)).toBe('1:05')
  })

  it('rounds fractional seconds', () => {
    expect(formatTime(12.5)).toBe('0:13')
  })

  it('handles an unknown duration', () => {
    expect(formatTime(NaN)).toBe('--')
  })
})

it('preserves negative durations and non-finite numeric behavior', () => {
  expect(formatTime(-0.49)).toBe('0:00')
  expect(formatTime(-61)).toBe('-2:-1')
  expect(formatTime(Infinity)).toBe('Infinity:NaN')
  expect(formatTime(2 ** 40 + 0.5)).toBe(
    Math.floor(Math.round(2 ** 40 + 0.5) / 60) +
      ':' +
      String(Math.round(2 ** 40 + 0.5) % 60).padStart(2, '0'),
  )
})
