import {type Client} from '@atproto/lex'

import {AbortError} from '#/lib/async/cancelable'
import {MultipartUploadError} from './multipartApi'
import {
  abortThenRethrowOrResolve,
  createTokenProvider,
  getUploadStatusWithRetry,
  throwIfAborted,
} from './multipartRecovery'

const jobId = 'job'
const token = 'synthetic-token'
const dispatchUrl = new URL('https://pds.example/path')
const client = {
  call: jest.fn().mockRejectedValue(new Error('unexpected actual client call')),
} as unknown as Client
const mockAuth = jest.fn<Promise<string>, [unknown]>()
const mockStatus = jest.fn<Promise<unknown>, [string, string, AbortSignal?]>()
const mockAbort = jest.fn<Promise<unknown>, [string, string, AbortSignal?]>()
const rawFailure = {
  get RE_EXN_ID() {
    throw new Error('must not inspect native reason')
  },
}
const job = {jobId: 'finished', progress: 1, identity: Symbol('raw job')}
const now = 1700000000500

jest.mock('../videoUploadShared', () => ({
  ...jest.requireActual<object>('../videoUploadShared'),
  getServiceAuthToken: (options: unknown) => mockAuth(options),
}))
jest.mock('./multipartApi', () => ({
  ...jest.requireActual<object>('./multipartApi'),
  getUploadStatus: (...args: [string, string, AbortSignal?]) =>
    mockStatus(...args),
  abortUpload: (...args: [string, string, AbortSignal?]) => mockAbort(...args),
}))

beforeEach(() => {
  jest.resetAllMocks()
  jest
    .spyOn(globalThis, 'fetch')
    .mockRejectedValue(new Error('unexpected live request'))
  jest.spyOn(Date, 'now').mockReturnValue(now)
})
afterEach(() => {
  jest.useRealTimers()
  jest.restoreAllMocks()
})

function provider(signal = new AbortController().signal) {
  return createTokenProvider(client, dispatchUrl, signal)
}

test('token provider joins concurrent force refreshes and caches until the original expiry margin', async () => {
  let finish!: (value: string) => void
  mockAuth.mockReturnValueOnce(
    new Promise(resolve => {
      finish = resolve
    }),
  )
  const p = provider()
  const first = p.get(),
    joined = p.get(true)
  expect(first).not.toBe(joined)
  expect(mockAuth).toHaveBeenCalledTimes(1)
  expect(mockAuth.mock.calls[0]?.[0]).toMatchObject({
    client,
    dispatchUrl,
    lxm: 'com.atproto.repo.uploadBlob',
    exp: 1700001800,
  })
  finish('first')
  expect(await Promise.all([first, joined])).toEqual(['first', 'first'])
  let cachedSettled = false
  void p.get().then(value => {
    expect(value).toBe('first')
    cachedSettled = true
  })
  await Promise.resolve()
  expect(cachedSettled).toBe(true)
  expect(mockAuth).toHaveBeenCalledTimes(1)
  jest.mocked(Date.now).mockReturnValue(1700001740000 - 1)
  expect(await p.get()).toBe('first')
  jest.mocked(Date.now).mockReturnValue(1700001740000)
  mockAuth.mockResolvedValueOnce('second')
  expect(await p.get()).toBe('second')
  expect(mockAuth).toHaveBeenCalledTimes(2)
  mockAuth.mockResolvedValueOnce('forced')
  expect(await p.get(true)).toBe('forced')
  expect(mockAuth).toHaveBeenCalledTimes(3)
})

test('raw refresh rejection is shared and finally allows later independent refresh', async () => {
  mockAuth.mockRejectedValueOnce(rawFailure).mockResolvedValueOnce('recovered')
  const p = provider()
  const one = p.get(),
    two = p.get(true)
  const handled = [
    expect(one).rejects.toBe(rawFailure),
    expect(two).rejects.toBe(rawFailure),
  ]
  await Promise.all(handled)
  expect(mockAuth).toHaveBeenCalledTimes(1)
  expect(await p.get()).toBe('recovered')
  expect(mockAuth).toHaveBeenCalledTimes(2)
})

test('actual retry delays for token refresh and pre-aborted provider', async () => {
  jest.useFakeTimers()
  mockAuth
    .mockRejectedValueOnce(new TypeError('retry'))
    .mockRejectedValueOnce(new TypeError('retry'))
    .mockResolvedValueOnce('recovered')
  const result = provider().get()
  await jest.advanceTimersByTimeAsync(499)
  expect(mockAuth).toHaveBeenCalledTimes(1)
  await jest.advanceTimersByTimeAsync(1)
  expect(mockAuth).toHaveBeenCalledTimes(2)
  await jest.advanceTimersByTimeAsync(999)
  expect(mockAuth).toHaveBeenCalledTimes(2)
  await jest.advanceTimersByTimeAsync(1)
  expect(await result).toBe('recovered')
  expect(mockAuth).toHaveBeenCalledTimes(3)
  const aborted = new AbortController()
  aborted.abort()
  await expect(provider(aborted.signal).get()).rejects.toBeInstanceOf(
    AbortError,
  )
  expect(mockAuth).toHaveBeenCalledTimes(3)
  expect(() => throwIfAborted(aborted.signal)).toThrow(AbortError)
})

test('status retries retain exact delay and originating raw rejection', async () => {
  jest.useFakeTimers()
  const signal = new AbortController().signal
  const status = {
    state: 'completed',
    completedJobId: 'finished',
    jobStatus: job,
  }
  mockStatus
    .mockRejectedValueOnce(
      new MultipartUploadError('busy', 'ServiceOverloaded', 503),
    )
    .mockResolvedValueOnce(status)
  const pending = getUploadStatusWithRetry(jobId, token, signal)
  await jest.advanceTimersByTimeAsync(499)
  expect(mockStatus).toHaveBeenCalledTimes(1)
  await jest.advanceTimersByTimeAsync(1)
  expect(await pending).toBe(status)
  expect(mockStatus.mock.calls).toEqual([
    [jobId, token, signal],
    [jobId, token, signal],
  ])
  mockStatus.mockRejectedValueOnce(rawFailure)
  await expect(getUploadStatusWithRetry(jobId, token, signal)).rejects.toBe(
    rawFailure,
  )
  expect(mockStatus).toHaveBeenCalledTimes(3)
})

test('abort retry keeps timeout until backoff completes and preserves originating Error identity', async () => {
  jest.useFakeTimers()
  jest.spyOn(Math, 'random').mockReturnValue(0)
  const cause = new Error('original upload failed')
  mockAbort
    .mockRejectedValueOnce(new TypeError('retry abort'))
    .mockResolvedValueOnce({state: 'aborted'})
  const result = abortThenRethrowOrResolve(jobId, token, cause)
  const handled = expect(result).rejects.toBe(cause)
  await Promise.resolve()
  expect(mockAbort).toHaveBeenCalledTimes(1)
  expect(jest.getTimerCount()).toBe(2)
  await jest.advanceTimersByTimeAsync(249)
  expect(mockAbort).toHaveBeenCalledTimes(1)
  expect(jest.getTimerCount()).toBe(2)
  await jest.advanceTimersByTimeAsync(1)
  await handled
  expect(mockAbort).toHaveBeenCalledTimes(2)
  const first = mockAbort.mock.calls[0]?.[2],
    second = mockAbort.mock.calls[1]?.[2]
  expect(first).toBeInstanceOf(AbortSignal)
  expect(second).toBeInstanceOf(AbortSignal)
  expect(first).not.toBe(second)
  expect(jest.getTimerCount()).toBe(0)
})

test('abort completion race returns raw job identity; failure policy retains native classes', async () => {
  mockAbort
    .mockResolvedValueOnce({state: 'completed', completedJobId: 'finished'})
    .mockResolvedValueOnce({state: 'aborted'})
    .mockResolvedValueOnce({state: 'failed', failureReason: 'service failure'})
    .mockResolvedValueOnce({
      state: 'completed',
      completedJobId: 'without-status',
    })
  mockStatus
    .mockResolvedValueOnce({
      state: 'completed',
      completedJobId: 'finished',
      jobStatus: job,
    })
    .mockResolvedValueOnce({state: 'completed'})
  await expect(
    abortThenRethrowOrResolve(jobId, token, rawFailure),
  ).resolves.toBe(job)
  expect(mockStatus.mock.calls[0]?.slice(0, 2)).toEqual([jobId, token])
  expect(mockStatus.mock.calls[0]?.[2]).toBeUndefined()
  await expect(
    abortThenRethrowOrResolve(jobId, token, rawFailure),
  ).rejects.toMatchObject({
    name: 'MultipartUploadError',
    message: 'Multipart upload failed',
  })
  await expect(
    abortThenRethrowOrResolve(jobId, token, rawFailure),
  ).rejects.toMatchObject({
    name: 'MultipartUploadError',
    message: 'service failure',
    error: 'UploadFailed',
  })
  await expect(
    abortThenRethrowOrResolve(jobId, token, rawFailure),
  ).rejects.toMatchObject({
    name: 'MultipartUploadError',
    message: 'Multipart upload completed',
    error: undefined,
  })
  expect(mockAbort).toHaveBeenCalledTimes(4)
})
