import {type Client} from '@atproto/lex'
import {i18n} from '@lingui/core'

import {AbortError} from '#/lib/async/cancelable'
import {VIDEO_SERVICE, VIDEO_SERVICE_DID} from '#/lib/constants'
import {UploadLimitError} from '#/lib/media/video/errors'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {app, com} from '#/lexicons'
import {
  abortUpload,
  completedStatus,
  finishUpload,
  getUploadStatus,
  MultipartUploadError,
  startUpload,
} from '../multipart/multipartApi'
import {
  delay,
  isRetryableMultipartError,
  retryDelayMs,
} from '../multipart/multipartUtils'
import {type UploadStatusResponse} from '../multipart/types'
import {
  getServiceAuthToken,
  getVideoUploadLimits,
  SERVICE_AUTH_TTL_SEC,
  serviceAuthExp,
} from '../videoUploadShared'

const mockAuthCall = jest.fn<Promise<unknown>, [unknown, unknown]>()
const mockServiceCall = jest.fn<Promise<unknown>, [unknown]>()
const mockLexClient = jest.fn<unknown, [unknown]>()
const client = {call: mockAuthCall} as unknown as Client
const mockVideoClient = {call: mockServiceCall}
const token = 'synthetic-token'
const jobId = 'job/a'
const rawFailure = {
  get RE_EXN_ID() {
    throw new Error('must not inspect native exception')
  },
}
function rejectRaw() {
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- deliberately arbitrary native rejection value
  return Promise.reject(rawFailure)
}
jest.mock('#/lib/lexClient', () => ({
  createLexClient: (options: unknown) => mockLexClient(options),
}))

beforeEach(() => {
  jest.resetAllMocks()
  mockAuthCall.mockResolvedValue({token})
  mockLexClient.mockReturnValue(mockVideoClient)
  jest
    .spyOn(globalThis, 'fetch')
    .mockRejectedValue(new Error('unexpected network request'))
  i18n.loadAndActivate({locale: 'en', messages: en})
})
afterEach(() => {
  jest.useRealTimers()
  jest.restoreAllMocks()
})
function response(text: string, status = 200) {
  return {
    ok: status >= 200 && status < 300,
    status,
    text: jest.fn<Promise<string>, []>().mockResolvedValue(text),
  } as unknown as Response
}

test('service auth explicit audience overrides dispatch; URL fallback and raw exp semantics retained', async () => {
  await expect(
    getServiceAuthToken({
      client,
      aud: 'did:web:video.example',
      dispatchUrl: 'invalid',
      lxm: 'com.atproto.repo.uploadBlob',
      exp: 12.9,
    }),
  ).resolves.toBe(token)
  await expect(
    getServiceAuthToken({
      client,
      dispatchUrl: new URL('https://pds.example/path'),
      lxm: 'com.atproto.repo.uploadBlob',
    }),
  ).resolves.toBe(token)
  expect(mockAuthCall.mock.calls).toEqual([
    [
      com.atproto.server.getServiceAuth,
      {
        aud: 'did:web:video.example',
        lxm: 'com.atproto.repo.uploadBlob',
        exp: 12,
      },
    ],
    [
      com.atproto.server.getServiceAuth,
      {
        aud: 'did:web:pds.example',
        lxm: 'com.atproto.repo.uploadBlob',
        exp: undefined,
      },
    ],
  ])
  await expect(
    getServiceAuthToken({client, lxm: 'com.atproto.repo.uploadBlob'}),
  ).rejects.toThrow('Missing service auth audience: no aud or dispatchUrl')
  await expect(
    getServiceAuthToken({
      client,
      dispatchUrl: 'invalid',
      lxm: 'com.atproto.repo.uploadBlob',
    }),
  ).rejects.toThrow('Agent does not have a PDS URL')
  await expect(
    getServiceAuthToken({
      client,
      aud: 'did:web:video.example',
      lxm: 'com.atproto.repo.uploadBlob',
      exp: Infinity,
    }),
  ).rejects.toThrow('Invalid service auth exp: Infinity')
  expect(mockAuthCall).toHaveBeenCalledTimes(2)
  jest.spyOn(Date, 'now').mockReturnValue(1700000000500)
  expect(serviceAuthExp()).toBe(1700000000 + SERVICE_AUTH_TTL_SEC)
  expect(serviceAuthExp(-0.2)).toBe(1699999999)
})

test('upload limits use exact scoped client, localized fallback and raw error identity', async () => {
  mockServiceCall
    .mockResolvedValueOnce({canUpload: true})
    .mockResolvedValueOnce({canUpload: false, message: 'quota'})
    .mockResolvedValueOnce({canUpload: false})
    .mockRejectedValueOnce(new Error('network error'))
    .mockRejectedValueOnce(rawFailure)
  await expect(getVideoUploadLimits(client, i18n)).resolves.toBeUndefined()
  await expect(getVideoUploadLimits(client, i18n)).rejects.toMatchObject({
    name: 'UploadLimitError',
    message: 'quota',
  })
  i18n.loadAndActivate({locale: 'de', messages: de})
  await expect(getVideoUploadLimits(client, i18n)).rejects.toMatchObject({
    name: UploadLimitError.name,
    message:
      'Du hast vorübergehend das Limit für Video-Uploads erreicht. Bitte versuche es später erneut.',
  })
  await expect(getVideoUploadLimits(client, i18n)).rejects.toMatchObject({
    name: 'UploadLimitError',
    message: 'network error',
  })
  await expect(getVideoUploadLimits(client, i18n)).rejects.toBe(rawFailure)
  expect(mockLexClient.mock.calls).toEqual(
    Array(5).fill([
      {service: VIDEO_SERVICE, headers: {authorization: `Bearer ${token}`}},
    ]),
  )
  expect(mockAuthCall.mock.calls).toEqual(
    Array(5).fill([
      com.atproto.server.getServiceAuth,
      {
        aud: VIDEO_SERVICE_DID,
        lxm: 'app.bsky.video.getUploadLimits',
        exp: undefined,
      },
    ]),
  )
  expect(mockServiceCall.mock.calls).toEqual(
    Array(5).fill([app.bsky.video.getUploadLimits]),
  )
})

test('multipart routes, exact method/headers/body and absent signal keys', async () => {
  const signal = new AbortController().signal
  const successful = response('{"jobId":"job"}')
  jest.mocked(fetch).mockResolvedValue(successful)
  await expect(
    startUpload({
      token,
      video: {size: 123, mimeType: 'video/mp4'},
      name: 'synthetic.mp4',
      signal,
    }),
  ).resolves.toEqual({jobId: 'job'})
  await finishUpload(jobId, token, signal)
  await getUploadStatus(jobId, token)
  await abortUpload(jobId, token)
  const calls = jest.mocked(fetch).mock.calls.map(([url, options]) => {
    if (typeof url !== 'string') throw new Error('expected URL string')
    return {url: new URL(url), options}
  })
  expect(calls.map(({url}) => url.pathname)).toEqual([
    '/xrpc/app.bsky.video.startUpload',
    '/xrpc/app.bsky.video.finishUpload',
    '/xrpc/app.bsky.video.getUploadStatus',
    '/xrpc/app.bsky.video.abortUpload',
  ])
  expect(calls.map(({url}) => url.origin)).toEqual(
    Array(4).fill(new URL(VIDEO_SERVICE).origin),
  )
  expect(calls[2]?.url.searchParams.get('jobId')).toBe(jobId)
  expect(calls.map(({options}) => options)).toEqual([
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        sizeBytes: 123,
        mimeType: 'video/mp4',
        name: 'synthetic.mp4',
      }),
      signal,
    },
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({jobId}),
      signal,
    },
    {
      method: 'GET',
      headers: {Authorization: `Bearer ${token}`},
      body: undefined,
      signal: undefined,
    },
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({jobId}),
      signal: undefined,
    },
  ])
})

test.each([
  ['null', null],
  ['false', false],
  ['0', 0],
  ['"value"', 'value'],
  ['', undefined],
  ['not json', undefined],
] as const)(
  'successful raw JSON output %s is preserved',
  async (text, expected) => {
    jest.mocked(fetch).mockResolvedValueOnce(response(text))
    await expect(getUploadStatus(jobId, token)).resolves.toBe(expected)
  },
)

test('native response errors preserve precedence, public class and retryability', async () => {
  jest
    .mocked(fetch)
    .mockResolvedValueOnce(
      response('{"error":"ServiceOverloaded","message":"busy"}', 503),
    )
    .mockResolvedValueOnce(response('{"error":"InvalidRequest"}', 400))
    .mockResolvedValueOnce(response('invalid json', 429))
  await expect(getUploadStatus(jobId, token)).rejects.toMatchObject({
    name: 'MultipartUploadError',
    message: 'busy',
    error: 'ServiceOverloaded',
    status: 503,
  })
  await expect(getUploadStatus(jobId, token)).rejects.toBeInstanceOf(
    MultipartUploadError,
  )
  await expect(getUploadStatus(jobId, token)).rejects.toMatchObject({
    name: 'MultipartUploadError',
    message: 'Video service returned 429',
    error: undefined,
    status: 429,
  })
  expect(isRetryableMultipartError(new TypeError('network'))).toBe(true)
  expect(isRetryableMultipartError(new MultipartUploadError('unknown'))).toBe(
    true,
  )
  expect(
    isRetryableMultipartError(
      new MultipartUploadError('busy', 'ServiceOverloaded', 400),
    ),
  ).toBe(true)
  expect(
    isRetryableMultipartError(
      new MultipartUploadError('rate limit', undefined, 429),
    ),
  ).toBe(true)
  expect(
    isRetryableMultipartError(
      new MultipartUploadError('invalid', 'InvalidRequest', 400),
    ),
  ).toBe(false)
  expect(isRetryableMultipartError(rawFailure)).toBe(false)
  const statusError = new MultipartUploadError('getter')
  let reads = 0
  Object.defineProperty(statusError, 'status', {
    get() {
      reads++
      return reads === 1 ? 400 : 429
    },
  })
  expect(isRetryableMultipartError(statusError)).toBe(true)
  expect(reads).toBe(2)
})

test('pre-aborted request skips fetch; in-flight abort remaps only fetch rejection', async () => {
  const first = new AbortController()
  first.abort()
  await expect(
    getUploadStatus(jobId, token, first.signal),
  ).rejects.toBeInstanceOf(AbortError)
  expect(fetch).not.toHaveBeenCalled()
  const second = new AbortController()
  jest.mocked(fetch).mockImplementationOnce(() => {
    second.abort()
    return rejectRaw()
  })
  await expect(
    getUploadStatus(jobId, token, second.signal),
  ).rejects.toBeInstanceOf(AbortError)
  jest.mocked(fetch).mockRejectedValueOnce(rawFailure)
  await expect(getUploadStatus(jobId, token)).rejects.toBe(rawFailure)
  const third = new AbortController()
  jest.mocked(fetch).mockResolvedValueOnce({
    text: () => {
      third.abort()
      return rejectRaw()
    },
  } as unknown as Response)
  await expect(getUploadStatus(jobId, token, third.signal)).rejects.toBe(
    rawFailure,
  )
})

test('fetch and text boundaries use the original single continuation each', async () => {
  let finishFetch!: (value: Response) => void
  let finishText!: (value: string) => void
  const pendingFetch = new Promise<Response>(resolve => {
    finishFetch = resolve
  })
  const pendingText = new Promise<string>(resolve => {
    finishText = resolve
  })
  const readText = jest.fn(() => pendingText)
  jest.mocked(fetch).mockReturnValueOnce(pendingFetch)
  const pending = getUploadStatus(jobId, token)
  let settled = false
  void pending.then(() => {
    settled = true
  })
  finishFetch({ok: true, text: readText} as unknown as Response)
  await Promise.resolve()
  expect(readText).toHaveBeenCalledTimes(1)
  expect(settled).toBe(false)
  finishText('{"jobId":"done"}')
  await Promise.resolve()
  expect(settled).toBe(false)
  await Promise.resolve()
  expect(settled).toBe(true)
  expect(await pending).toEqual({jobId: 'done'})
})

test('completed status preserves raw job identity and rejects incomplete status', () => {
  const job = {progress: 1, unknown: Symbol('raw')}
  const status = {
    state: 'completed',
    completedJobId: jobId,
    jobStatus: job,
  } as unknown as UploadStatusResponse
  expect(completedStatus(status)).toStrictEqual({
    completedJobId: jobId,
    jobStatus: job,
  })
  expect(completedStatus(status)?.jobStatus).toBe(job)
  expect(completedStatus({...status, state: 'failed'})).toBeUndefined()
  expect(completedStatus({...status, completedJobId: ''})).toBeUndefined()
})

test('abortable delay retains listener identity and original pre-aborted timer behavior', async () => {
  jest.useFakeTimers()
  const first = new AbortController()
  const add = jest.spyOn(first.signal, 'addEventListener'),
    remove = jest.spyOn(first.signal, 'removeEventListener')
  const pending = delay(50, first.signal)
  expect(add).toHaveBeenCalledWith('abort', expect.any(Function), {once: true})
  jest.advanceTimersByTime(50)
  await expect(pending).resolves.toBeUndefined()
  expect(remove).toHaveBeenCalledWith('abort', add.mock.calls[0]?.[1])
  const second = new AbortController()
  const aborted = delay(50, second.signal)
  const handled = expect(aborted).rejects.toBeInstanceOf(AbortError)
  second.abort()
  await handled
  expect(jest.getTimerCount()).toBe(0)
  const third = new AbortController()
  third.abort()
  const originalPreAborted = delay(50, third.signal)
  jest.advanceTimersByTime(50)
  await expect(originalPreAborted).resolves.toBeUndefined()
})

test('retry jitter and cap are exact', () => {
  jest.spyOn(Math, 'random').mockReturnValue(0.25)
  expect([
    retryDelayMs(0),
    retryDelayMs(1),
    retryDelayMs(2),
    retryDelayMs(10),
  ]).toEqual([156.25, 312.5, 625, 5000])
})
