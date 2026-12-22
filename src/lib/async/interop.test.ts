import {describe, expect, it, jest} from '@jest/globals'

import {accumulate} from './accumulate'
import {createLimit} from './limit'
import {timeout} from './timeout'
import {wait} from './wait'

function deferred<T>() {
  let resolve!: (value: T) => void
  let reject!: (reason: unknown) => void
  const promise = new Promise<T>((res, rej) => {
    resolve = res
    reject = rej
  })
  return {promise, resolve, reject}
}

describe('async utility interop', () => {
  it('waits for both the minimum duration and the supplied value', async () => {
    jest.useFakeTimers()
    try {
      const task = deferred<string>()
      const settled = jest.fn()
      const immediate = wait(10, 'immediate').then(settled)
      const slow = wait(5, task.promise).then(settled)
      await jest.advanceTimersByTimeAsync(9)
      expect(settled).not.toHaveBeenCalled()
      await jest.advanceTimersByTimeAsync(1)
      await immediate
      expect(settled.mock.calls).toEqual([['immediate']])
      task.resolve('slow')
      await slow
      expect(settled.mock.calls).toEqual([['immediate'], ['slow']])

      const timer = timeout(4).then(settled)
      await jest.advanceTimersByTimeAsync(3)
      expect(settled).toHaveBeenCalledTimes(2)
      await jest.advanceTimersByTimeAsync(1)
      await timer
      expect(settled).toHaveBeenLastCalledWith(undefined)
    } finally {
      jest.useRealTimers()
    }
  })

  it('wait rejects immediately with the original reason, without cancelling its timer', async () => {
    jest.useFakeTimers()
    try {
      const reason = {why: 'failed'}
      // Deliberately test arbitrary JavaScript rejection reasons.
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors
      const result = wait(10, Promise.reject(reason))
      await expect(result).rejects.toBe(reason)
      expect(jest.getTimerCount()).toBe(1)
      await jest.advanceTimersByTimeAsync(10)
      expect(jest.getTimerCount()).toBe(0)
    } finally {
      jest.useRealTimers()
    }
  })

  it('hands off the limited slot on a synchronous throw or rejected promise', async () => {
    const limit = createLimit(1)
    const reason = {why: 'failed'}
    const started: string[] = []
    const gate = deferred<number>()
    const first = limit(() => {
      started.push('first')
      return gate.promise
    })
    const second = limit(() => {
      started.push('second')
      // Deliberately test arbitrary JavaScript thrown values.
      // oxlint-disable-next-line typescript/only-throw-error
      throw reason
    })
    const third = limit(() => {
      started.push('third')
      // A foreign promise may reject with undefined.
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors
      return Promise.reject(undefined)
    })
    const fourth = limit(() => {
      started.push('fourth')
      return Promise.resolve('ok')
    })
    const all = Promise.allSettled([first, second, third, fourth])
    expect(started).toEqual(['first'])
    gate.resolve(42)
    expect(await all).toEqual([
      {status: 'fulfilled', value: 42},
      {status: 'rejected', reason},
      {status: 'rejected', reason: undefined},
      {status: 'fulfilled', value: 'ok'},
    ])
    expect(started).toEqual(['first', 'second', 'third', 'fourth'])
  })

  it('accumulates pages in order and stops for missing or empty cursors', async () => {
    const fetch = jest.fn((cursor: string | undefined) =>
      Promise.resolve({
        items: [cursor || 'first'],
        cursor: cursor ? '' : 'next',
      }),
    )
    await expect(accumulate(fetch)).resolves.toEqual(['first', 'next'])
    expect(fetch.mock.calls).toEqual([[undefined], ['next']])
    fetch.mockClear()
    await expect(accumulate(fetch, 0)).resolves.toEqual([])
    expect(fetch).not.toHaveBeenCalled()
    await expect(accumulate(fetch, 0.5)).resolves.toEqual(['first'])
    expect(fetch).toHaveBeenCalledTimes(1)
  })

  it('accumulate propagates rejections without replacing the reason', async () => {
    const reason = {why: 'failed'}
    // Deliberately test arbitrary JavaScript rejection reasons.
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors
    await expect(accumulate(() => Promise.reject(reason))).rejects.toBe(reason)
    await expect(
      accumulate(() => {
        // Deliberately test arbitrary JavaScript thrown values.
        // oxlint-disable-next-line typescript/only-throw-error
        throw reason
      }),
    ).rejects.toBe(reason)
  })
})
