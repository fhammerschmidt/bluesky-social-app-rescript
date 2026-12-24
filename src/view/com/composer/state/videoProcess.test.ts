import {type ImagePickerAsset} from 'expo-image-picker'
import {type Client} from '@atproto/lex'
import {setupI18n} from '@lingui/core'

import {AbortError} from '#/lib/async/cancelable'
import {UploadLimitError, VideoTooLargeError} from '#/lib/media/video/errors'
import {MultipartUploadError} from '#/lib/media/video/multipart/multipartApi'
import {
  type CompressedVideo,
  type ProbedMetadata,
} from '#/lib/media/video/types'
import {type uploadVideo} from '#/lib/media/video/upload'
import {type compressVideo} from '#/lib/media/video/videoCompress'
import {type VideoTelemetry} from '#/lib/media/video/videoTelemetry'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {logger} from '#/logger'
import {app} from '#/lexicons'
import {processVideo, type VideoAction} from './video'

const asset: ImagePickerAsset = {
  uri: 'file:///synthetic.mov',
  width: 10,
  height: 20,
}
const video: CompressedVideo = {
  uri: 'file:///compressed.mp4',
  size: 123,
  mimeType: 'video/mp4',
}
const metadata: ProbedMetadata = {
  mimeType: 'video/quicktime',
  codec: 'h264',
  width: 10,
  height: 20,
  duration: 1,
  bitrate: 23,
  fileSize: 123,
  hasAudio: true,
  frameRate: 30,
  rotation: 0,
  isHDR: false,
}
const client = {
  call: jest.fn().mockRejectedValue(new Error('unexpected actual client call')),
} as unknown as Client
const dispatchUrl = new URL('https://pds.example')
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const blob = {ref: Symbol('raw blob'), size: 123}
const uploaded = {jobId: 'job', progress: 0}
const completed = {
  jobStatus: {jobId: 'job', state: 'JOB_STATE_COMPLETED', blob},
}
const pending = {
  jobStatus: {jobId: 'job', state: 'JOB_STATE_ENCODING', progress: 43},
}
const mockCompress = jest.fn<
  ReturnType<typeof compressVideo>,
  Parameters<typeof compressVideo>
>()
const mockUpload = jest.fn<
  ReturnType<typeof uploadVideo>,
  Parameters<typeof uploadVideo>
>()
const mockPoll = jest.fn<Promise<unknown>, [unknown, unknown]>()
const mockCreateVideoClient = jest.fn(() => ({call: mockPoll}))

jest.mock('#/lib/media/video/videoCompress', () => ({
  compressVideo: (...args: Parameters<typeof compressVideo>) =>
    mockCompress(...args),
}))
jest.mock('#/lib/media/video/upload', () => ({
  uploadVideo: (...args: Parameters<typeof uploadVideo>) => mockUpload(...args),
}))
jest.mock('#/lib/media/video/videoUtil', () => ({
  ...jest.requireActual<object>('#/lib/media/video/videoUtil'),
  createTokenlessVideoServiceClient: () => mockCreateVideoClient(),
}))

beforeEach(() => {
  jest.clearAllMocks()
  jest
    .spyOn(globalThis, 'fetch')
    .mockRejectedValue(new Error('unexpected live request'))
  jest.spyOn(logger, 'error').mockImplementation(() => {})
  mockCreateVideoClient.mockImplementation(() => ({call: mockPoll}))
  mockCompress.mockReset().mockImplementation((_asset, opts) => {
    opts?.onProbe?.(metadata)
    opts?.onProgress?.(0.12999)
    return Promise.resolve(video)
  })
  mockUpload.mockReset().mockImplementation(options => {
    options.setProgress(0.87654)
    return Promise.resolve(uploaded as Awaited<ReturnType<typeof uploadVideo>>)
  })
  mockPoll.mockReset().mockResolvedValue(completed)
  i18n.activate('en')
})
afterEach(() => {
  jest.useRealTimers()
  jest.restoreAllMocks()
})

function context() {
  const controller = new AbortController()
  const events: Array<[string, ...unknown[]]> = []
  const record =
    (name: string) =>
    (...args: unknown[]) => {
      events.push([name, ...args])
    }
  const telemetry: VideoTelemetry = {
    uploadId: 'upload',
    engine: 'test',
    picked: record('picked'),
    compressStarted: record('compressStarted'),
    probed: record('probed'),
    compressSkipped: record('compressSkipped'),
    compressCompleted: record('compressCompleted'),
    compressFailed: record('compressFailed'),
    uploadStarted: record('uploadStarted'),
    uploadCompleted: record('uploadCompleted'),
    uploadFailed: record('uploadFailed'),
    processingStarted: record('processingStarted'),
    processingCompleted: record('processingCompleted'),
    processingFailed: record('processingFailed'),
    published: record('published'),
  }
  const dispatch = jest.fn<void, [VideoAction]>(action => {
    events.push(['dispatch', action])
  })
  const start = () =>
    processVideo(
      asset,
      dispatch,
      client,
      dispatchUrl,
      controller.signal,
      i18n,
      telemetry,
    )
  const errors = () =>
    dispatch.mock.calls
      .map(([action]) => action)
      .filter(
        (action): action is Extract<VideoAction, {type: 'to_error'}> =>
          action.type === 'to_error',
      )
      .map(action => action.error)
  return {controller, events, telemetry, dispatch, start, errors}
}

test('success retains native stage turns, progress rounding, action/property order and raw SDK identity', async () => {
  expect(processVideo.length).toBe(7)
  expect(processVideo.name).toBe('processVideo')
  const c = context(),
    {signal} = c.controller
  const run = c.start()
  expect(c.events).toEqual([
    ['compressStarted'],
    ['probed', metadata],
    ['dispatch', {type: 'update_progress', progress: 0.12, signal}],
  ])
  expect(mockUpload).not.toHaveBeenCalled()
  await Promise.resolve()
  expect(mockUpload).toHaveBeenCalledTimes(1)
  expect(mockPoll).not.toHaveBeenCalled()
  expect(Object.keys(mockCompress.mock.calls[0]?.[1] ?? {})).toEqual([
    'onProgress',
    'signal',
    'onProbe',
  ])
  expect(Object.keys(mockUpload.mock.calls[0]?.[0] ?? {})).toEqual([
    'video',
    'client',
    'dispatchUrl',
    'signal',
    'i18n',
    'setProgress',
  ])
  expect(mockUpload.mock.calls[0]?.[0].video).toBe(video)
  expect(mockUpload.mock.calls[0]?.[0].client).toBe(client)
  expect(mockUpload.mock.calls[0]?.[0].dispatchUrl).toBe(dispatchUrl)
  await Promise.resolve()
  expect(mockPoll).toHaveBeenCalledWith(app.bsky.video.getJobStatus, {
    jobId: 'job',
  })
  await run
  expect(c.events).toEqual([
    ['compressStarted'],
    ['probed', metadata],
    ['dispatch', {type: 'update_progress', progress: 0.12, signal}],
    ['compressCompleted', {size: 123, mimeType: 'video/mp4'}],
    [
      'dispatch',
      {
        type: 'compressing_to_uploading',
        video,
        compressionSkipped: false,
        signal,
      },
    ],
    ['uploadStarted', 123],
    ['dispatch', {type: 'update_progress', progress: 0.87654, signal}],
    ['uploadCompleted', 'job'],
    ['processingStarted', 'job'],
    ['dispatch', {type: 'uploading_to_processing', jobId: 'job', signal}],
    ['processingCompleted'],
    ['dispatch', {type: 'to_done', blobRef: blob, signal}],
  ])
  expect(c.dispatch.mock.calls.at(-1)?.[0]).toMatchObject({blobRef: blob})
  expect(
    (
      c.dispatch.mock.calls.at(-1)?.[0] as Extract<
        VideoAction,
        {type: 'to_done'}
      >
    ).blobRef,
  ).toBe(blob)
})

test.each([
  'gif',
  'below-byte-threshold',
  'no-webcodecs',
  'compress-error-fallback',
] as const)(
  'skip reason %s preserves telemetry and raw getter timing',
  async reason => {
    const reads: string[] = []
    const value: CompressedVideo = {
      ...video,
      get passthroughReason() {
        reads.push('skip')
        return reason
      },
    }
    mockCompress.mockResolvedValue(value)
    const c = context()
    await c.start()
    // App Babel's React Compiler memoizes the repeated property read in both versions.
    expect(reads).toEqual(['skip'])
    expect(c.events).toContainEqual([
      'compressSkipped',
      {size: 123, mimeType: 'video/mp4', skipReason: reason},
    ])
    expect(c.dispatch.mock.calls[0]?.[0]).toEqual({
      type: 'compressing_to_uploading',
      video: value,
      compressionSkipped: reason !== 'compress-error-fallback',
      signal: c.controller.signal,
    })
    expect(mockUpload.mock.calls[0]?.[0].video).toBe(value)
  },
)

test('native cancellation at compression and upload produces no failure action or log', async () => {
  mockCompress.mockRejectedValueOnce(new AbortError())
  const first = context()
  await first.start()
  expect(first.events).toEqual([['compressStarted']])
  expect(mockUpload).not.toHaveBeenCalled()
  mockUpload.mockRejectedValueOnce(new AbortError())
  const second = context()
  await second.start()
  expect(second.errors()).toEqual([])
  expect(second.events.some(([name]) => name === 'uploadFailed')).toBe(false)
  expect(mockPoll).not.toHaveBeenCalled()
  expect(logger.error).not.toHaveBeenCalled()
})

test('raw compression rejection (including a throwing exn-tag getter) reaches logger/telemetry unchanged', async () => {
  const raw = {
    get RE_EXN_ID() {
      throw new Error('do not inspect native reason')
    },
  }
  mockCompress.mockRejectedValue(raw)
  const c = context()
  await c.start()
  expect(c.errors()).toEqual(['An error occurred while compressing the video.'])
  expect(c.events.find(([name]) => name === 'compressFailed')?.[1]).toBe(raw)
  expect(logger.error).toHaveBeenCalledWith('Error compressing video', {
    safeMessage: raw,
  })
  expect(mockUpload).not.toHaveBeenCalled()
})

test('video-too-large message preserves numeric interpolation and German catalog', async () => {
  const reason = new VideoTooLargeError()
  mockCompress.mockRejectedValue(reason)
  const first = context()
  await first.start()
  expect(first.errors()[0]).toContain('300')
  expect(logger.error).not.toHaveBeenCalled()
  i18n.activate('de')
  const second = context()
  await second.start()
  expect(second.errors()[0]).toContain('300')
  expect(second.errors()[0]).not.toBe(first.errors()[0])
  expect(second.events.find(([name]) => name === 'compressFailed')?.[1]).toBe(
    reason,
  )
})

test.each([
  [
    'User is not allowed to upload videos',
    'You are not allowed to upload videos.',
  ],
  [
    'Uploading is disabled at the moment',
    'Hold up! We’re gradually giving access to video, and you’re still waiting in line. Check back soon!',
  ],
  [
    "Failed to get user's upload stats",
    'We were unable to determine if you are allowed to upload videos. Please try again.',
  ],
  [
    'User has exceeded daily upload bytes limit',
    "You've reached your daily limit for video uploads (too many bytes)",
  ],
  [
    'User has exceeded daily upload videos limit',
    "You've reached your daily limit for video uploads (too many videos)",
  ],
  [
    'Account is not old enough to upload videos',
    'Your account is not yet old enough to upload videos. Please try again later.',
  ],
  [
    'file size (100000001 bytes) is larger than the maximum allowed size (100000000 bytes)',
    'The selected video is larger than 300 MB. Please try again with a smaller file.',
  ],
  [
    'file size (300000001 bytes) is larger than the maximum allowed size (300000000 bytes)',
    'The selected video is larger than 300 MB. Please try again with a smaller file.',
  ],
  [
    'Confirm your email address to upload videos',
    'Please confirm your email address to upload videos.',
  ],
] as const)(
  'maps service-specific upload message %s without log',
  async (message, expected) => {
    for (const reason of [
      new UploadLimitError(message),
      new MultipartUploadError(message),
    ]) {
      mockUpload.mockRejectedValueOnce(reason)
      const c = context()
      await c.start()
      expect(c.errors()).toEqual([expected])
      expect(c.events.find(([name]) => name === 'uploadFailed')?.[1]).toBe(
        reason,
      )
    }
    expect(logger.error).not.toHaveBeenCalled()
    expect(mockPoll).not.toHaveBeenCalled()
  },
)

test('network and unknown raw upload errors retain distinct logging and original identity', async () => {
  const net = new Error('Network request failed')
  mockUpload.mockRejectedValueOnce(net)
  const first = context()
  await first.start()
  expect(first.errors()).toEqual([
    'An error occurred while uploading the video. Please check your internet connection and try again.',
  ])
  expect(logger.error).not.toHaveBeenCalled()
  const reason = new Error('unexpected failure')
  mockUpload.mockRejectedValueOnce(reason)
  const second = context()
  await second.start()
  expect(second.errors()).toEqual([
    'An error occurred while uploading the video. unexpected failure',
  ])
  expect(logger.error).toHaveBeenLastCalledWith('Error uploading video', {
    safeMessage: reason,
  })
  const raw = Symbol('unknown')
  mockUpload.mockRejectedValueOnce(raw)
  const third = context()
  await third.start()
  expect(third.errors()).toEqual([
    'An error occurred while uploading the video. ',
  ])
  expect(third.events.find(([name]) => name === 'uploadFailed')?.[1]).toBe(raw)
})

test('pending poll forwards original status, waits 1500ms, then retry failure waits 5000ms', async () => {
  jest.useFakeTimers()
  mockPoll
    .mockResolvedValueOnce(pending)
    .mockRejectedValueOnce(new Error('transient'))
    .mockResolvedValue(completed)
  const c = context(),
    run = c.start()
  await jest.advanceTimersByTimeAsync(0)
  expect(mockPoll).toHaveBeenCalledTimes(1)
  expect(
    (
      c.dispatch.mock.calls.at(-1)?.[0] as Extract<
        VideoAction,
        {type: 'update_job_status'}
      >
    ).jobStatus,
  ).toBe(pending.jobStatus)
  await jest.advanceTimersByTimeAsync(1499)
  expect(mockPoll).toHaveBeenCalledTimes(1)
  await jest.advanceTimersByTimeAsync(1)
  expect(mockPoll).toHaveBeenCalledTimes(2)
  await jest.advanceTimersByTimeAsync(4999)
  expect(mockPoll).toHaveBeenCalledTimes(2)
  await jest.advanceTimersByTimeAsync(1)
  await run
  expect(mockPoll).toHaveBeenCalledTimes(3)
  expect(mockCreateVideoClient).toHaveBeenCalledTimes(3)
  expect(c.errors()).toEqual([])
  expect(logger.error).not.toHaveBeenCalled()
})

test('50 missing-status failures terminate, a successful pending poll resets the retry counter', async () => {
  jest.useFakeTimers()
  const transient = Symbol('poll failure')
  for (let i = 0; i < 49; i++) mockPoll.mockRejectedValueOnce(transient)
  mockPoll.mockResolvedValueOnce(pending).mockRejectedValue(transient)
  const c = context(),
    run = c.start()
  await jest.runAllTimersAsync()
  await run
  expect(mockPoll).toHaveBeenCalledTimes(100)
  expect(c.errors()).toEqual(['Video failed to process'])
  expect(c.events.find(([name]) => name === 'processingFailed')?.[1]).toBe(
    transient,
  )
  expect(logger.error).toHaveBeenCalledTimes(1)
})

test.each([
  ['validation_failure', 'video_too_long', 'The selected video is too long.'],
  [
    'validation_failure',
    'unknown',
    'The selected video could not be processed.',
  ],
  [
    undefined,
    'bad_aspect_ratio',
    'The selected video has an unsupported aspect ratio.',
  ],
  ['', 'unsupported_codec', 'The selected video uses an unsupported format.'],
  [
    'encoding_failure',
    'encoded_video_too_large',
    'The selected video could not be encoded.',
  ],
  [
    'pds_upload_failure',
    undefined,
    'The video could not be uploaded to your hosting provider. Please try again.',
  ],
  [
    'pds_upload_unsupported_blob_size',
    undefined,
    'Your hosting provider does not support videos this large. Please try again with a smaller file.',
  ],
  ['generic_failure', undefined, 'Video failed to process'],
] as const)(
  'terminal processing error %s/%s keeps localized policy',
  async (failureCode, error, expected) => {
    mockPoll.mockResolvedValueOnce({
      jobStatus: {jobId: 'job', state: 'JOB_STATE_FAILED', failureCode, error},
    })
    const c = context()
    await c.start()
    expect(c.errors()).toEqual([expected])
    const raw = c.events.find(([name]) => name === 'processingFailed')?.[1]
    expect(raw).toBeInstanceOf(Error)
    expect((raw as Error).message).toBe(error ?? 'Job failed to process')
    expect(logger.error).toHaveBeenCalledWith('Error processing video', {
      safeMessage: raw,
    })
    expect(mockPoll).toHaveBeenCalledTimes(1)
  },
)

test('completed with no blob is terminal and does not retry', async () => {
  mockPoll.mockResolvedValue({
    jobStatus: {jobId: 'job', state: 'JOB_STATE_COMPLETED', blob: null},
  })
  const c = context()
  await c.start()
  expect(c.errors()).toEqual(['Video failed to process'])
  expect(c.events.find(([name]) => name === 'processingFailed')?.[1]).toEqual(
    new Error('Job completed, but did not return a blob'),
  )
  expect(mockPoll).toHaveBeenCalledTimes(1)
})

test('abort during retry does not shorten original timer and stops next poll', async () => {
  jest.useFakeTimers()
  mockPoll.mockRejectedValueOnce(new Error('transient'))
  const c = context()
  let finished = false
  const run = c.start().then(() => {
    finished = true
  })
  await jest.advanceTimersByTimeAsync(0)
  c.controller.abort()
  await jest.advanceTimersByTimeAsync(4999)
  expect(finished).toBe(false)
  await jest.advanceTimersByTimeAsync(1)
  await run
  expect(mockPoll).toHaveBeenCalledTimes(1)
  expect(c.errors()).toEqual([])
  expect(logger.error).not.toHaveBeenCalled()
})

test('client construction errors escape outside polling catch; completed dispatch errors escape too', async () => {
  const reason = Symbol('raw client error')
  mockCreateVideoClient.mockImplementationOnce(() => {
    // oxlint-disable-next-line typescript/only-throw-error
    throw reason
  })
  const first = context()
  await expect(first.start()).rejects.toBe(reason)
  expect(first.errors()).toEqual([])
  expect(logger.error).not.toHaveBeenCalled()
  const second = context()
  second.dispatch.mockImplementation(action => {
    // oxlint-disable-next-line typescript/only-throw-error
    if (action.type === 'to_done') throw reason
  })
  await expect(second.start()).rejects.toBe(reason)
  expect(second.errors()).toEqual([])
  expect(logger.error).not.toHaveBeenCalled()
})
