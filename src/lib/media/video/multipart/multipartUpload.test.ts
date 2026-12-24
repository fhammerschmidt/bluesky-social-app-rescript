import {type Client} from '@atproto/lex'
import {i18n} from '@lingui/core'

import {AbortError} from '#/lib/async/cancelable'
import {type CompressedVideo} from '#/lib/media/video/types'
import {uploadVideo} from '../upload'
import {MultipartUploadError} from './multipartApi'
import {uploadVideoMultipart} from './multipartUpload'
import {type uploadParts} from './uploadParts'

const video: CompressedVideo = {
  uri: 'file:///synthetic.mp4',
  mimeType: 'video/mp4',
  size: 16,
}
const dispatchUrl = new URL('https://pds.example')
const client = {
  call: jest.fn().mockRejectedValue(new Error('unexpected actual client call')),
} as unknown as Client
const mockAuth = jest.fn<Promise<string>, [unknown]>()
const mockLimits = jest.fn<Promise<void>, [Client, typeof i18n]>()
const mockStart = jest.fn<Promise<unknown>, [unknown]>()
const mockFinish = jest.fn<Promise<unknown>, [string, string, AbortSignal]>()
const mockStatus = jest.fn<Promise<unknown>, [string, string, AbortSignal?]>()
const mockAbort = jest.fn<Promise<unknown>, [string, string, AbortSignal?]>()
const mockUpload = jest.fn<
  ReturnType<typeof uploadParts>,
  Parameters<typeof uploadParts>
>()
const mockCreateReader = jest.fn<unknown, [CompressedVideo]>()
const mockClose = jest.fn<void, []>()
const mockReader = {read: jest.fn(), close: mockClose}
const mockNanoid = jest.fn<string, [number?]>()
const job = {jobId: 'finished', progress: 1, identity: Symbol('raw job')}
const session = {
  jobId: 'job',
  partSizeBytes: 8,
  partCount: 2,
  expiresAt: 'unused',
}
const rawFailure = {
  get RE_EXN_ID() {
    throw new Error('must not inspect native reason')
  },
}

jest.mock('nanoid/non-secure', () => ({
  nanoid: (size?: number) => mockNanoid(size),
}))
jest.mock('../videoUploadShared', () => ({
  ...jest.requireActual<object>('../videoUploadShared'),
  getServiceAuthToken: (options: unknown) => mockAuth(options),
  getVideoUploadLimits: (...args: [Client, typeof i18n]) => mockLimits(...args),
}))
jest.mock('./multipartApi', () => ({
  ...jest.requireActual<object>('./multipartApi'),
  startUpload: (options: unknown) => mockStart(options),
  finishUpload: (...args: [string, string, AbortSignal]) => mockFinish(...args),
  getUploadStatus: (...args: [string, string, AbortSignal?]) =>
    mockStatus(...args),
  abortUpload: (...args: [string, string, AbortSignal?]) => mockAbort(...args),
}))
jest.mock('./readChunk', () => ({
  createChunkReader: (video: CompressedVideo) => mockCreateReader(video),
}))
jest.mock('./uploadParts', () => ({
  uploadParts: (...args: Parameters<typeof uploadParts>) => mockUpload(...args),
}))

beforeEach(() => {
  jest.resetAllMocks()
  jest
    .spyOn(globalThis, 'fetch')
    .mockRejectedValue(new Error('unexpected live request'))
  mockAuth.mockResolvedValueOnce('initial').mockResolvedValue('finish')
  mockLimits.mockResolvedValue(undefined)
  mockStart.mockResolvedValue(session)
  mockFinish.mockResolvedValue({jobStatus: job})
  mockAbort.mockResolvedValue({state: 'aborted'})
  mockCreateReader.mockReturnValue(mockReader)
  mockNanoid.mockReturnValue('abcdefghijkl')
  mockUpload.mockImplementation(options => {
    options.setProgress(0.5)
    return Promise.resolve([])
  })
})
afterEach(() => {
  jest.useRealTimers()
  jest.restoreAllMocks()
})
function options(signal = new AbortController().signal) {
  return {
    video,
    client,
    dispatchUrl,
    setProgress: jest.fn<void, [number]>(),
    signal,
  }
}
function expectClosed() {
  expect(mockClose).toHaveBeenCalledTimes(1)
}

test('happy path transfers, refreshes once at finish, returns raw job and removes same listener', async () => {
  const args = options()
  const add = jest.spyOn(args.signal, 'addEventListener'),
    remove = jest.spyOn(args.signal, 'removeEventListener')
  expect(await uploadVideoMultipart(args)).toBe(job)
  expect(mockAuth).toHaveBeenCalledTimes(2)
  expect(mockNanoid.mock.calls).toEqual([[12]])
  expect(mockStart.mock.calls).toEqual([
    [{token: 'initial', video, name: 'abcdefghijkl.mp4', signal: args.signal}],
  ])
  expect(mockCreateReader.mock.calls[0]?.[0]).toBe(video)
  expect(mockUpload.mock.calls[0]?.[0]).toMatchObject({
    parts: [
      {partNumber: 1, offset: 0, size: 8},
      {partNumber: 2, offset: 8, size: 8},
    ],
    reader: mockReader,
    totalBytes: 16,
    signal: args.signal,
  })
  expect(Object.keys(mockUpload.mock.calls[0]?.[0] ?? {})).toEqual([
    'parts',
    'reader',
    'uploadPart',
    'totalBytes',
    'setProgress',
    'signal',
  ])
  expect(mockFinish.mock.calls).toEqual([['job', 'finish', args.signal]])
  expect(args.setProgress.mock.calls).toEqual([[0.5]])
  expectClosed()
  expect(remove).toHaveBeenCalledWith('abort', add.mock.calls[0]?.[1])
  expect(mockAbort).not.toHaveBeenCalled()
})

test('finish failure races completion and returns existing raw job', async () => {
  mockFinish.mockRejectedValueOnce(new Error('lost response'))
  mockStatus.mockResolvedValueOnce({
    state: 'completed',
    completedJobId: 'finished',
    jobStatus: job,
  })
  expect(await uploadVideoMultipart(options())).toBe(job)
  expect(mockStatus).toHaveBeenCalledTimes(1)
  expect(mockUpload).toHaveBeenCalledTimes(1)
  expect(mockFinish).toHaveBeenCalledTimes(1)
  expect(mockAbort).not.toHaveBeenCalled()
  expectClosed()
})

test('created status resends only missing parts and scales progress with reused finish token', async () => {
  const args = options()
  mockFinish
    .mockRejectedValueOnce(new Error('missing part'))
    .mockResolvedValueOnce({jobStatus: job})
  mockStatus.mockResolvedValueOnce({state: 'created', receivedParts: [1]})
  expect(await uploadVideoMultipart(args)).toBe(job)
  expect(mockUpload).toHaveBeenCalledTimes(2)
  expect(mockUpload.mock.calls[1]?.[0]).toMatchObject({
    parts: [{partNumber: 2, offset: 8, size: 8}],
    reader: mockReader,
    totalBytes: 8,
    signal: args.signal,
  })
  expect(args.setProgress.mock.calls).toEqual([[0.5], [0.75]])
  expect(mockFinish.mock.calls).toEqual([
    ['job', 'finish', args.signal],
    ['job', 'finish', args.signal],
  ])
  expect(mockAuth).toHaveBeenCalledTimes(2)
  expectClosed()
})

test('finishing status waits one second and reuses the refreshed token', async () => {
  jest.useFakeTimers()
  mockFinish
    .mockRejectedValueOnce(new Error('finishing'))
    .mockResolvedValueOnce({jobStatus: job})
  mockStatus.mockResolvedValueOnce({state: 'finishing'})
  const pending = uploadVideoMultipart(options())
  await jest.advanceTimersByTimeAsync(999)
  expect(mockFinish).toHaveBeenCalledTimes(1)
  await jest.advanceTimersByTimeAsync(1)
  expect(await pending).toBe(job)
  expect(mockFinish).toHaveBeenCalledTimes(2)
  expect(mockAuth).toHaveBeenCalledTimes(2)
  expect(mockAbort).not.toHaveBeenCalled()
  expectClosed()
})

test('created without missing parts backs off 500/1000 then aborts and rethrows last finish Error', async () => {
  jest.useFakeTimers()
  const cause = new Error('third failure')
  mockFinish
    .mockRejectedValueOnce(new Error('one'))
    .mockRejectedValueOnce(new Error('two'))
    .mockRejectedValueOnce(cause)
  mockStatus.mockResolvedValue({state: 'created', receivedParts: [1, 2]})
  const pending = uploadVideoMultipart(options())
  const handled = expect(pending).rejects.toBe(cause)
  await jest.advanceTimersByTimeAsync(499)
  expect(mockFinish).toHaveBeenCalledTimes(1)
  await jest.advanceTimersByTimeAsync(1)
  expect(mockFinish).toHaveBeenCalledTimes(2)
  await jest.advanceTimersByTimeAsync(999)
  expect(mockFinish).toHaveBeenCalledTimes(2)
  await jest.advanceTimersByTimeAsync(1)
  await handled
  expect(mockFinish).toHaveBeenCalledTimes(3)
  expect(mockAbort).toHaveBeenCalledTimes(1)
  expect(mockAbort.mock.calls[0]?.slice(0, 2)).toEqual(['job', 'finish'])
  expect(mockUpload).toHaveBeenCalledTimes(1)
  expectClosed()
})

test('transfer failure abort race can resolve completion; reader always closes', async () => {
  mockUpload.mockRejectedValueOnce(rawFailure)
  mockAbort.mockResolvedValueOnce({
    state: 'completed',
    completedJobId: 'finished',
  })
  mockStatus.mockResolvedValueOnce({
    state: 'completed',
    completedJobId: 'finished',
    jobStatus: job,
  })
  expect(await uploadVideoMultipart(options())).toBe(job)
  expect(mockFinish).not.toHaveBeenCalled()
  expect(mockAbort.mock.calls[0]?.slice(0, 2)).toEqual(['job', 'initial'])
  expect(mockAuth).toHaveBeenCalledTimes(1)
  expectClosed()
})

test('bad multipart plan aborts before upload; reader construction failure still releases reservation', async () => {
  mockStart.mockResolvedValueOnce({...session, partCount: 3})
  await expect(uploadVideoMultipart(options())).rejects.toThrow(
    'Video service returned an invalid multipart plan',
  )
  expect(mockUpload).not.toHaveBeenCalled()
  expectClosed()
  expect(mockAbort).toHaveBeenCalledTimes(1)
  mockClose.mockClear()
  mockAbort.mockClear()
  const failure = new Error('reader failed')
  mockCreateReader.mockImplementationOnce(() => {
    throw failure
  })
  await expect(uploadVideoMultipart(options())).rejects.toBe(failure)
  expect(mockAbort).toHaveBeenCalledTimes(1)
  expect(mockClose).not.toHaveBeenCalled()
})

test('parent abort during transfer sends background abort once and closes reader', async () => {
  const controller = new AbortController(),
    args = options(controller.signal)
  let startTransfer!: () => void
  const transferStarted = new Promise<void>(resolve => {
    startTransfer = resolve
  })
  let rejectTransfer!: (reason: unknown) => void
  mockUpload.mockImplementationOnce(() => {
    startTransfer()
    return new Promise((_resolve, reject) => {
      rejectTransfer = reject
    })
  })
  const pending = uploadVideoMultipart(args)
  const handled = expect(pending).rejects.toBeInstanceOf(AbortError)
  await transferStarted
  controller.abort()
  rejectTransfer(rawFailure)
  await handled
  await Promise.resolve()
  expect(mockAbort).toHaveBeenCalledTimes(1)
  expect(mockAbort.mock.calls[0]?.slice(0, 2)).toEqual(['job', 'initial'])
  expect(mockAbort.mock.calls[0]?.[2]).toBeUndefined()
  expect(mockFinish).not.toHaveBeenCalled()
  expectClosed()
})

test.each([
  [
    {state: 'failed', failureReason: 'server fail'},
    'UploadFailed',
    'server fail',
  ],
  [{state: 'aborted'}, 'UploadAborted', 'Multipart upload aborted'],
  [{state: 'expired'}, 'UploadExpired', 'Multipart upload expired'],
  [
    {state: 'completed'},
    'InvalidUploadStatus',
    'Multipart upload completed without a job status',
  ],
  [
    {state: 'unknown'},
    'InvalidUploadStatus',
    'Multipart upload returned an unknown status',
  ],
] as const)(
  'finish terminal status %p preserves native error',
  async (status, error, message) => {
    mockFinish.mockRejectedValueOnce(new Error('lost response'))
    mockStatus.mockResolvedValueOnce(status)
    await expect(uploadVideoMultipart(options())).rejects.toMatchObject({
      name: 'MultipartUploadError',
      error,
      message,
    })
    expect(mockAbort).not.toHaveBeenCalled()
    expectClosed()
  },
)

test('missing-part resend failure aborts and preserves original Error identity', async () => {
  const cause = new Error('resend failed')
  mockFinish.mockRejectedValueOnce(new MultipartUploadError('missing'))
  mockStatus.mockResolvedValueOnce({state: 'created', receivedParts: [1]})
  mockUpload
    .mockImplementationOnce(() => Promise.resolve([]))
    .mockRejectedValueOnce(cause)
  await expect(uploadVideoMultipart(options())).rejects.toBe(cause)
  expect(mockAbort.mock.calls[0]?.slice(0, 2)).toEqual(['job', 'finish'])
  expectClosed()
})

test('pre-aborted or failed start never creates reader or abort listener', async () => {
  const controller = new AbortController()
  controller.abort()
  await expect(
    uploadVideoMultipart(options(controller.signal)),
  ).rejects.toBeInstanceOf(AbortError)
  expect(mockAuth).not.toHaveBeenCalled()
  mockStart.mockRejectedValueOnce(rawFailure)
  const args = options(),
    add = jest.spyOn(args.signal, 'addEventListener')
  await expect(uploadVideoMultipart(args)).rejects.toBe(rawFailure)
  expect(mockCreateReader).not.toHaveBeenCalled()
  expect(add).not.toHaveBeenCalled()
  expect(mockClose).not.toHaveBeenCalled()
})

test('reader close throw retains original finally ordering and overrides successful finish', async () => {
  const cause = new Error('close failure')
  mockClose.mockImplementationOnce(() => {
    throw cause
  })
  const args = options(),
    remove = jest.spyOn(args.signal, 'removeEventListener')
  await expect(uploadVideoMultipart(args)).rejects.toBe(cause)
  expect(mockFinish).toHaveBeenCalledTimes(1)
  expectClosed()
  expect(remove).not.toHaveBeenCalled()
})

test('top-level upload checks limits first and returns the raw multipart result', async () => {
  const args = {...options(), i18n}
  expect(await uploadVideo(args)).toBe(job)
  expect(mockLimits.mock.calls).toEqual([[client, i18n]])
  expect(mockLimits.mock.invocationCallOrder[0]).toBeLessThan(
    mockStart.mock.invocationCallOrder[0] ?? 0,
  )
  expectClosed()
})

test('top-level pre-abort skips limits; limits rejection stops before reservation', async () => {
  const controller = new AbortController()
  controller.abort()
  await expect(
    uploadVideo({...options(controller.signal), i18n}),
  ).rejects.toBeInstanceOf(AbortError)
  expect(mockLimits).not.toHaveBeenCalled()
  mockLimits.mockRejectedValueOnce(rawFailure)
  await expect(uploadVideo({...options(), i18n})).rejects.toBe(rawFailure)
  expect(mockStart).not.toHaveBeenCalled()
})
