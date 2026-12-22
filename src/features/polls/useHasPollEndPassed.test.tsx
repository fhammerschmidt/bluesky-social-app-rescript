import {type PropsWithChildren, StrictMode} from 'react'
import {act, renderHook} from '@testing-library/react-native'

import {type PollEnd} from './pollState'
import {useHasPollEndPassed} from './useHasPollEndPassed'

const START = Date.parse('2026-12-15T12:00:00Z')
const custom = (delay: number): PollEnd => ({
  endsAt: new Date(START + delay).toISOString(),
})

function StrictWrapper({children}: PropsWithChildren) {
  return <StrictMode>{children}</StrictMode>
}

beforeEach(() => {
  jest.useFakeTimers()
  jest.setSystemTime(START)
})
afterEach(() => {
  jest.clearAllTimers()
  jest.useRealTimers()
})

describe('useHasPollEndPassed', () => {
  it('updates at the deadline, not when the composer happens to rerender', () => {
    const {result} = renderHook(() => useHasPollEndPassed(custom(1000)))
    expect(result.current).toBe(false)
    act(() => jest.advanceTimersByTime(1000))
    expect(result.current).toBe(false)
    act(() => jest.advanceTimersByTime(1))
    expect(result.current).toBe(true)
  })

  it('uses the replacement deadline and cleans up when unmounted in Strict Mode', () => {
    const {result, rerender, unmount} = renderHook(
      ({end}: {end: PollEnd | undefined}) => useHasPollEndPassed(end),
      {initialProps: {end: custom(1000)}, wrapper: StrictWrapper},
    )
    act(() => jest.advanceTimersByTime(400))
    rerender({end: custom(2000)})
    act(() => jest.advanceTimersByTime(601))
    expect(result.current).toBe(false)
    act(() => jest.advanceTimersByTime(1000))
    expect(result.current).toBe(true)
    rerender({end: custom(3000)})
    expect(result.current).toBe(false)
    const timersBefore = jest.getTimerCount()
    unmount()
    expect(jest.getTimerCount()).toBeLessThan(timersBefore)
  })

  it('does not set a deadline timer for durations or delays beyond the native limit', () => {
    const {result, rerender} = renderHook(
      ({end}: {end: PollEnd | undefined}) => useHasPollEndPassed(end),
      {initialProps: {end: undefined}},
    )
    const timersBefore = jest.getTimerCount()
    rerender({end: {duration: 60_000}})
    expect(result.current).toBe(false)
    expect(jest.getTimerCount()).toBe(timersBefore)
    rerender({end: custom(2 ** 31)})
    expect(result.current).toBe(false)
    expect(jest.getTimerCount()).toBe(timersBefore)
    rerender({end: custom(-1)})
    expect(result.current).toBe(true)
  })
})
