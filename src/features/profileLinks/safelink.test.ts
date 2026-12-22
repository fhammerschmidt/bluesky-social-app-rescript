import {afterEach, describe, expect, it, jest} from '@jest/globals'

import {checkSafelink} from './safelink'

const respond = (body: unknown, ok = true) =>
  jest
    .spyOn(global, 'fetch')
    .mockResolvedValue({ok, json: () => Promise.resolve(body)} as Response)

describe('checkSafelink', () => {
  afterEach(() => {
    jest.restoreAllMocks()
  })

  it('returns the rule action for the URL', async () => {
    const fetch = respond({action: 'block'})
    await expect(checkSafelink('https://scam.com/x')).resolves.toBe('block')
    expect(fetch).toHaveBeenCalledWith(
      'https://go.bsky.app/safelink/check?u=https%3A%2F%2Fscam.com%2Fx',
      expect.anything(),
    )
  })

  it('treats unknown actions as no rule', async () => {
    respond({action: 'something-new'})
    await expect(checkSafelink('https://example.com')).resolves.toBe('none')
  })

  it('clears the timeout after a response without aborting it', async () => {
    jest.useFakeTimers()
    try {
      const fetch = respond({action: 'warn'})
      await expect(checkSafelink('https://example.com')).resolves.toBe('warn')
      const signal = fetch.mock.calls[0][1]?.signal
      expect(signal?.aborted).toBe(false)
      expect(jest.getTimerCount()).toBe(0)
      await jest.advanceTimersByTimeAsync(5000)
      expect(signal?.aborted).toBe(false)
    } finally {
      jest.useRealTimers()
    }
  })

  it('aborts an unavailable request after the original timeout', async () => {
    jest.useFakeTimers()
    try {
      const fetch = jest
        .spyOn(global, 'fetch')
        .mockImplementation((_url, options) => {
          const signal = options?.signal
          return new Promise<Response>((_resolve, reject) => {
            signal?.addEventListener('abort', () =>
              reject(new Error('aborted')),
            )
          })
        })
      const result = checkSafelink('https://example.com')
      const signal = fetch.mock.calls[0][1]?.signal
      await jest.advanceTimersByTimeAsync(4999)
      expect(signal?.aborted).toBe(false)
      await jest.advanceTimersByTimeAsync(1)
      expect(signal?.aborted).toBe(true)
      await expect(result).resolves.toBe('none')
      expect(jest.getTimerCount()).toBe(0)
    } finally {
      jest.useRealTimers()
    }
  })

  it('fails open when the check is unavailable', async () => {
    respond({}, false)
    await expect(checkSafelink('https://example.com')).resolves.toBe('none')
    jest.spyOn(global, 'fetch').mockRejectedValue(new Error('offline'))
    await expect(checkSafelink('https://example.com')).resolves.toBe('none')
  })
})
