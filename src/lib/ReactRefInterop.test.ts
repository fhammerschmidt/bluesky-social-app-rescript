import {type Ref} from 'react'

import {mergeRefs} from './ReactRefInterop'

test('merges object and callback refs with original cleanup ordering', () => {
  const calls: string[] = []
  const value = {id: 1}
  let stored: typeof value | null = null
  const object = {
    get current() {
      return stored
    },
    set current(next) {
      stored = next
      calls.push(next === null ? 'object:null' : 'object:value')
    },
  }
  const callback = jest.fn((next: typeof value | null) => {
    calls.push(next === null ? 'legacy:null' : 'legacy:value')
  })
  const cleanup = jest.fn(() => {
    calls.push('cleanup')
  })
  const owned = jest.fn((next: typeof value | null) => {
    expect(next).toBe(value)
    calls.push('owned:value')
    return cleanup
  })
  const merged = mergeRefs([object, callback, owned, undefined, null])
  const stop = merged(value)
  expect(stored).toBe(value)
  expect(calls).toEqual(['object:value', 'legacy:value', 'owned:value'])
  expect(typeof stop).toBe('function')
  if (typeof stop === 'function') stop()
  expect(stored).toBeNull()
  expect(calls).toEqual([
    'object:value',
    'legacy:value',
    'owned:value',
    'object:null',
    'legacy:null',
    'cleanup',
  ])
  expect(owned).toHaveBeenCalledTimes(1)
})

test('legacy nonfunction return and raw falsey refs keep native JS behavior', () => {
  const value = {id: 1}
  const callback = jest.fn((_next: typeof value | null) => 42)
  const refs = [false, 0, '', null, undefined, callback] as unknown as (
    Ref<typeof value> | undefined
  )[]
  const stop = mergeRefs(refs)(value)
  if (typeof stop === 'function') stop()
  expect(callback.mock.calls).toEqual([[value], [null]])
})

test('the original native iterable closes on a raw callback failure', () => {
  const failure = new Error('foreign ref failure')
  const close = jest.fn(() => ({done: true, value: undefined}))
  const value = {id: 1}
  const callback = () => {
    throw failure
  }
  const iterable = {
    [Symbol.iterator]() {
      return {next: () => ({done: false, value: callback}), return: close}
    },
  }
  const merged = mergeRefs(iterable as unknown as Ref<typeof value>[])
  let caught: unknown
  try {
    merged(value)
  } catch (error) {
    caught = error
  }
  expect(caught).toBe(failure)
  expect(close).toHaveBeenCalledTimes(1)
})

test('reads the ref list when invoked and stops cleanup after an exception', () => {
  const failure = new Error('cleanup failed')
  const original = jest.fn<void, [object | null]>()
  const second = jest.fn((_next: object | null) => () => {
    throw failure
  })
  const thirdCleanup = jest.fn<void, []>()
  const third = jest.fn((_next: object | null) => thirdCleanup)
  const refs: Ref<object>[] = [original, third]
  const merged = mergeRefs(refs)
  refs[0] = second
  const stop = merged({})
  expect(original).not.toHaveBeenCalled()
  expect(second).toHaveBeenCalledTimes(1)
  expect(third).toHaveBeenCalledTimes(1)
  expect(() => {
    if (typeof stop === 'function') stop()
  }).toThrow(failure)
  expect(thirdCleanup).not.toHaveBeenCalled()
})
