import {renderHookAsync} from '@testing-library/react-native'

import {callOnce, useCallOnce} from './once'

test('plain once sets its guard before invoking, discards return, and keeps rejection guard', () => {
  const fn = callOnce()
  const callback = jest.fn(() => 'ignored')
  expect(fn(callback)).toBeUndefined()
  expect(fn(callback)).toBeUndefined()
  expect(callback).toHaveBeenCalledTimes(1)
  const failed = callOnce()
  const reason = new Error('test')
  expect(() =>
    failed(() => {
      throw reason
    }),
  ).toThrow(reason)
  expect(failed(callback)).toBeUndefined()
  expect(callback).toHaveBeenCalledTimes(1)
})

test('hook supports default callback, invocation override, stable memo dependency and guard across changes', async () => {
  const a = jest.fn(() => 'ignored')
  const b = jest.fn()
  const {result, rerenderAsync} = await renderHookAsync(
    ({cb}: {cb: () => void}) => useCallOnce(cb),
    {initialProps: {cb: a}},
  )
  const initial = result.current
  await rerenderAsync({cb: a})
  expect(result.current).toBe(initial)
  expect(result.current()).toBeUndefined()
  expect(a).toHaveBeenCalledTimes(1)
  await rerenderAsync({cb: b})
  expect(result.current).not.toBe(initial)
  result.current()
  expect(b).not.toHaveBeenCalled()
  const override = await renderHookAsync(() => useCallOnce())
  expect(override.result.current(b)).toBeUndefined()
  expect(b).toHaveBeenCalledTimes(1)
  expect(override.result.current(a)).toBeUndefined()
  expect(a).toHaveBeenCalledTimes(1)
})
