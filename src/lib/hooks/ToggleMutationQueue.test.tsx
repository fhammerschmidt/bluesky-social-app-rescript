import {renderHook} from '@testing-library/react-native'

import {useToggleMutationQueue} from './ToggleMutationQueue'

function deferred<T>() {
  let resolve!: (value: T) => void
  let reject!: (reason: unknown) => void
  const promise = new Promise<T>((res, rej) => {
    resolve = res
    reject = rej
  })
  return {promise, resolve, reject}
}

it('replaces the queued value and passes the confirmed state to the next mutation', async () => {
  const first = deferred<string>()
  const second = deferred<string>()
  const mutation = jest
    .fn()
    .mockReturnValueOnce(first.promise)
    .mockReturnValueOnce(second.promise)
  const onSuccess = jest.fn()
  const {result} = renderHook(() =>
    useToggleMutationQueue({
      initialState: 'initial',
      runMutation: mutation,
      onSuccess,
    }),
  )

  const active = result.current(true)
  const replaced = result.current(false).catch((reason: unknown) => reason)
  const queued = result.current(false)
  const abort = await replaced
  expect(abort).toBeInstanceOf(Error)
  expect(abort).toMatchObject({name: 'AbortError'})
  if (!(abort instanceof Error)) throw new Error('Expected AbortError')
  expect(Object.hasOwn(abort, 'message')).toBe(false)
  expect(mutation).toHaveBeenCalledTimes(1)

  first.resolve('confirmed-first')
  await expect(active).resolves.toBe('confirmed-first')
  expect(mutation).toHaveBeenNthCalledWith(2, 'confirmed-first', false)
  expect(onSuccess).not.toHaveBeenCalled()

  second.resolve('confirmed-second')
  await expect(queued).resolves.toBe('confirmed-second')
  expect(onSuccess).toHaveBeenCalledTimes(1)
  expect(onSuccess).toHaveBeenCalledWith('confirmed-second')
})

it('rejects with the raw reason and continues the queue without another await', async () => {
  const first = deferred<string>()
  const second = deferred<string>()
  const reason = {
    get RE_EXN_ID() {
      throw new Error('do not inspect native rejection')
    },
  }
  const mutation = jest
    .fn()
    .mockReturnValueOnce(first.promise)
    .mockReturnValueOnce(second.promise)
  const onSuccess = jest.fn()
  const {result} = renderHook(() =>
    useToggleMutationQueue({
      initialState: 'initial',
      runMutation: mutation,
      onSuccess,
    }),
  )

  const active = result.current(true).catch(error => error)
  const queued = result.current(false)
  first.reject(reason)
  expect(await active).toBe(reason)
  expect(mutation).toHaveBeenNthCalledWith(2, 'initial', false)
  second.resolve('confirmed')
  await expect(queued).resolves.toBe('confirmed')
  expect(onSuccess).toHaveBeenCalledWith('confirmed')
})

it('keeps the toggle callback stable while using the latest options for a new queue', async () => {
  const runMutation = jest.fn((state: string) => Promise.resolve(state))
  const onSuccess = jest.fn()
  const {result, rerender} = renderHook(
    ({initialState}: {initialState: string}) =>
      useToggleMutationQueue({initialState, runMutation, onSuccess}),
    {initialProps: {initialState: 'first'}},
  )
  const toggle = result.current
  rerender({initialState: 'latest'})
  expect(result.current).toBe(toggle)
  await expect(toggle(true)).resolves.toBe('latest')
  expect(runMutation).toHaveBeenCalledWith('latest', true)
  expect(onSuccess).toHaveBeenCalledWith('latest')
})
