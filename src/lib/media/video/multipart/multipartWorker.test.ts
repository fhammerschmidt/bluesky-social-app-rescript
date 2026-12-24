import {AbortError} from '#/lib/async/cancelable'
import {VIDEO_SERVICE} from '#/lib/constants'
import {MultipartUploadError} from './multipartApi'
import {type PartPlan, type UploadPartFn} from './types'
import {createUploadPart} from './uploadPart'
import {uploadParts} from './uploadParts'

const part: PartPlan = {partNumber: 2, offset: 10, size: 8}
const chunk = new Uint8Array([1, 2, 3, 4, 5, 6, 7, 8])
const rawFailure = {
  get RE_EXN_ID() {
    throw new Error('must not inspect native exception')
  },
}
const instances: MockXhr[] = []
const OriginalXhr = globalThis.XMLHttpRequest
class MockXhr {
  static HEADERS_RECEIVED = 2
  timeout = 0
  status = 0
  readyState = 0
  responseText = ''
  onerror: (() => void) | null = null
  ontimeout: (() => void) | null = null
  onabort: (() => void) | null = null
  onload: (() => void) | null = null
  onreadystatechange: (() => void) | null = null
  upload = {
    addEventListener: jest.fn<
      void,
      [string, (event: {loaded: number}) => void]
    >(),
  }
  open = jest.fn<void, [string, string]>()
  setRequestHeader = jest.fn<void, [string, string]>()
  send = jest.fn<void, [Uint8Array]>()
  abort = jest.fn(() => {
    this.onabort?.()
  })
  constructor() {
    instances.push(this)
  }
  load(status: number, text: string) {
    this.status = status
    this.responseText = text
    this.onload?.()
  }
  headers(status: number) {
    this.status = status
    this.readyState = MockXhr.HEADERS_RECEIVED
    this.onreadystatechange?.()
  }
}

beforeEach(() => {
  instances.length = 0
  globalThis.XMLHttpRequest = MockXhr as unknown as typeof XMLHttpRequest
})
afterEach(() => {
  globalThis.XMLHttpRequest = OriginalXhr
  jest.restoreAllMocks()
})
const getToken = () =>
  jest.fn<Promise<string>, [boolean?]>().mockResolvedValue('synthetic-token')
function input(signal = new AbortController().signal) {
  return {part, chunk, onProgress: jest.fn<void, [number]>(), signal}
}

async function firstXhr() {
  await Promise.resolve()
  const xhr = instances[0]
  if (!xhr) throw new Error('expected XHR after token turn')
  return xhr
}

test('XHR success preserves raw chunk, exact headers/progress and listener cleanup', async () => {
  const args = input()
  const get = getToken()
  const add = jest.spyOn(args.signal, 'addEventListener'),
    remove = jest.spyOn(args.signal, 'removeEventListener')
  const pending = createUploadPart('job/a', get)(args)
  const xhr = await firstXhr()
  expect(get.mock.calls).toEqual([[]])
  expect(xhr.timeout).toBe(120000)
  expect(xhr.open.mock.calls[0]?.[0]).toBe('POST')
  const url = new URL(xhr.open.mock.calls[0]?.[1] ?? '')
  expect(url.origin).toBe(new URL(VIDEO_SERVICE).origin)
  expect(url.pathname).toBe('/xrpc/app.bsky.video.uploadPart')
  expect([...url.searchParams.entries()]).toEqual([
    ['jobId', 'job/a'],
    ['partNumber', '2'],
  ])
  expect(xhr.setRequestHeader.mock.calls).toEqual([
    ['Content-Type', 'application/octet-stream'],
    ['Authorization', 'Bearer synthetic-token'],
  ])
  expect(xhr.send.mock.calls[0]?.[0]).toBe(chunk)
  expect(add).toHaveBeenCalledWith('abort', expect.any(Function), {once: true})
  xhr.upload.addEventListener.mock.calls[0]?.[1]({loaded: 3})
  xhr.load(200, '{"partNumber":null,"sizeBytes":null}')
  await expect(pending).resolves.toStrictEqual({partNumber: 2, sizeBytes: 8})
  expect(args.onProgress.mock.calls).toEqual([[3], [8]])
  expect(remove).toHaveBeenCalledWith('abort', add.mock.calls[0]?.[1])
  expect(xhr.onreadystatechange).toBeNull()
})

test('auth-required response refreshes on original continuation and aborts stalled header body', async () => {
  const args = input()
  const get = getToken()
  get.mockResolvedValueOnce('first').mockResolvedValueOnce('second')
  const pending = createUploadPart('job', get)(args)
  const first = await firstXhr()
  first.headers(401)
  expect(first.abort).toHaveBeenCalledTimes(1)
  await Promise.resolve()
  expect(get.mock.calls).toEqual([[], [true]])
  expect(args.onProgress.mock.calls).toEqual([[0]])
  await Promise.resolve()
  const second = instances[1]
  if (!second) throw new Error('expected refreshed XHR')
  expect(second.setRequestHeader.mock.calls[1]).toEqual([
    'Authorization',
    'Bearer second',
  ])
  expect(second.send.mock.calls[0]?.[0]).toBe(chunk)
  second.load(200, '{"partNumber":9,"sizeBytes":7}')
  await expect(pending).resolves.toStrictEqual({partNumber: 9, sizeBytes: 7})
  expect(args.onProgress.mock.calls).toEqual([[0], [8]])
})

test('non-auth 5xx headers reject without waiting for body and never refresh', async () => {
  const args = input()
  const get = getToken()
  const pending = createUploadPart('job', get)(args)
  const handled = expect(pending).rejects.toMatchObject({
    name: 'MultipartUploadError',
    status: 503,
    message: 'Video service returned 503',
  })
  const xhr = await firstXhr()
  xhr.headers(503)
  await handled
  expect(xhr.abort).toHaveBeenCalledTimes(1)
  expect(xhr.onreadystatechange).toBeNull()
  expect(get.mock.calls).toEqual([[]])
})

test.each([
  ['onerror', 'Network request failed'],
  ['ontimeout', 'Multipart part upload timed out'],
] as const)('native %s produces TypeError', (event, message) => {
  const pending = createUploadPart('job', getToken())(input())
  return (async () => {
    const handled = expect(pending).rejects.toMatchObject({
      name: 'TypeError',
      message,
    })
    const xhr = await firstXhr()
    xhr[event]?.()
    await handled
    expect(xhr.onreadystatechange).toBeNull()
  })()
})

test('abort signal cleans listener and native abort; already aborted never creates XHR', async () => {
  const controller = new AbortController(),
    args = input(controller.signal),
    get = getToken()
  const pending = createUploadPart('job', get)(args)
  const handled = expect(pending).rejects.toBeInstanceOf(AbortError)
  const xhr = await firstXhr()
  controller.abort()
  await handled
  expect(xhr.abort).toHaveBeenCalledTimes(1)
  expect(xhr.onreadystatechange).toBeNull()
  await expect(createUploadPart('job', get)(args)).rejects.toBeInstanceOf(
    AbortError,
  )
  expect(instances).toHaveLength(1)
  expect(get.mock.calls).toEqual([[], []])
})

test('getToken auth error refresh and arbitrary native rejection remain unchanged', async () => {
  const get = getToken().mockRejectedValueOnce(
    new MultipartUploadError('auth', 'AuthRequired'),
  )
  const args = input()
  const pending = createUploadPart('job', get)(args)
  await Promise.resolve()
  expect(get.mock.calls).toEqual([[], [true]])
  await Promise.resolve()
  const xhr = instances[0]
  if (!xhr) throw new Error('expected refreshed request')
  xhr.load(200, 'invalid json')
  await expect(pending).resolves.toStrictEqual({partNumber: 2, sizeBytes: 8})
  expect(args.onProgress.mock.calls).toEqual([[0], [8]])
  await expect(
    createUploadPart(
      'job',
      getToken().mockRejectedValueOnce(rawFailure),
    )(input()),
  ).rejects.toBe(rawFailure)
  expect(instances).toHaveLength(1)
})

const parts: PartPlan[] = [
  {partNumber: 1, offset: 0, size: 8},
  {partNumber: 2, offset: 8, size: 8},
]
function makeWorkerOptions(
  uploadPart: UploadPartFn,
  signal = new AbortController().signal,
) {
  return {
    parts,
    reader: {
      read: jest
        .fn<Promise<Uint8Array>, [number, number]>()
        .mockResolvedValue(chunk),
      close: jest.fn(),
    },
    uploadPart,
    totalBytes: 16,
    setProgress: jest.fn(),
    signal,
    concurrency: 1,
    maxAttempts: 1,
  }
}

test('actual worker calls reader with receiver and destructured upload callback without receiver', async () => {
  const receivers: unknown[] = []
  const uploadPart: UploadPartFn = function (this: unknown, args) {
    'use strict'
    const {part, chunk: read, onProgress} = args
    receivers.push(this)
    expect(read).toBe(chunk)
    onProgress(part.size)
    return Promise.resolve({partNumber: part.partNumber, sizeBytes: part.size})
  }
  const options = makeWorkerOptions(uploadPart)
  const originalRead = options.reader.read
  options.reader.read = jest.fn(function (
    this: unknown,
    offset: number,
    size: number,
  ) {
    expect(this).toBe(options.reader)
    return originalRead(offset, size)
  })
  const result = await uploadParts(options)
  expect(receivers).toHaveLength(2)
  expect(receivers.every(receiver => receiver === undefined)).toBe(true)
  expect(result).toStrictEqual([
    {partNumber: 1, sizeBytes: 8},
    {partNumber: 2, sizeBytes: 8},
  ])
  expect(options.setProgress).toHaveBeenLastCalledWith(1)
})

test('raw read and upload failures propagate without normalization, including exhausted zero attempts', async () => {
  const successful: UploadPartFn = ({part}) =>
    Promise.resolve({partNumber: part.partNumber, sizeBytes: part.size})
  const readFailure = makeWorkerOptions(successful)
  readFailure.reader.read.mockRejectedValueOnce(rawFailure)
  await expect(uploadParts(readFailure)).rejects.toBe(rawFailure)
  const uploadFailure = makeWorkerOptions(
    jest.fn().mockRejectedValue(rawFailure),
  )
  await expect(uploadParts(uploadFailure)).rejects.toBe(rawFailure)
  const zero = makeWorkerOptions(jest.fn())
  zero.maxAttempts = 0
  await expect(uploadParts(zero)).rejects.toBeUndefined()
  expect(zero.uploadPart).not.toHaveBeenCalled()
})

test('already-aborted parent retains original worker start then final abort behavior', async () => {
  const controller = new AbortController()
  controller.abort()
  const successful = jest.fn<
    ReturnType<UploadPartFn>,
    Parameters<UploadPartFn>
  >(({part}) =>
    Promise.resolve({partNumber: part.partNumber, sizeBytes: part.size}),
  )
  await expect(
    uploadParts(makeWorkerOptions(successful, controller.signal)),
  ).rejects.toBeInstanceOf(AbortError)
  expect(successful).toHaveBeenCalledTimes(parts.length)
})

test('XHR load errors preserve native class and original malformed-null event behavior', async () => {
  const pending = createUploadPart('job', getToken())(input())
  const handled = expect(pending).rejects.toMatchObject({
    name: 'MultipartUploadError',
    status: 400,
    error: 'Invalid',
    message: 'bad part',
  })
  const first = await firstXhr()
  first.load(400, '{"error":"Invalid","message":"bad part"}')
  await handled
  const controller = new AbortController()
  const invalid = createUploadPart('job', getToken())(input(controller.signal))
  const abort = expect(invalid).rejects.toBeInstanceOf(AbortError)
  await Promise.resolve()
  const second = instances[1]
  if (!second) throw new Error('expected second XHR')
  expect(() => second.load(200, 'null')).toThrow(TypeError)
  controller.abort()
  await abort
})

test('native Array.from truncation keeps zero-worker result sparse', async () => {
  const uploader = jest.fn<ReturnType<UploadPartFn>, Parameters<UploadPartFn>>()
  const options = makeWorkerOptions(uploader)
  options.concurrency = 0.5
  const results = await uploadParts(options)
  expect(results).toHaveLength(parts.length)
  expect(Object.keys(results)).toEqual([])
  expect(uploader).not.toHaveBeenCalled()
  expect(options.reader.read).not.toHaveBeenCalled()
})
