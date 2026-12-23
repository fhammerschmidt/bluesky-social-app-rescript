import {type ImagePickerAsset} from 'expo-image-picker'
import {parseCid} from '@atproto/lex'

import {type VideoTelemetry} from '#/lib/media/video/videoTelemetry'
import {type app} from '#/lexicons'
import {
  createVideoState,
  NO_VIDEO,
  type VideoAction,
  videoReducer,
  type VideoState,
} from './video'

jest.unmock('multiformats/cid')
const asset: ImagePickerAsset = {
  uri: 'file://local-only/input.mp4',
  width: 320,
  height: 240,
  duration: 1234,
  fileSize: 25000,
  mimeType: 'video/mp4',
  type: 'video',
}
const compressed = {
  uri: 'file://local-only/compressed.mp4',
  mimeType: 'video/mp4',
  size: 12345,
}
const blob = {
  $type: 'blob' as const,
  ref: parseCid('bafkreibq3lmclwphfiidatqr3jkvwrrxpcj3k27kb2zyx4gd4wngevqmta'),
  mimeType: 'video/mp4',
  size: 12345,
}
const telemetry: VideoTelemetry = {
  uploadId: 'video-test',
  engine: 'test',
  picked: jest.fn(),
  compressStarted: jest.fn(),
  probed: jest.fn(),
  compressSkipped: jest.fn(),
  compressCompleted: jest.fn(),
  compressFailed: jest.fn(),
  uploadStarted: jest.fn(),
  uploadCompleted: jest.fn(),
  uploadFailed: jest.fn(),
  processingStarted: jest.fn(),
  processingCompleted: jest.fn(),
  processingFailed: jest.fn(),
  published: jest.fn(),
}
const job = (progress?: number): app.bsky.video.defs.JobStatus => ({
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  jobId: 'job-1',
  state: 'JOB_STATE_ENCODING',
  progress,
})
function setup() {
  const controller = new AbortController()
  const state = createVideoState(asset, controller, telemetry)
  return {state, controller, signal: controller.signal}
}
function startUploading(state: VideoState, compressionSkipped = false) {
  return videoReducer(state, {
    type: 'compressing_to_uploading',
    signal: state.abortController.signal,
    video: compressed,
    compressionSkipped,
  })
}
function startProcessing(state: VideoState) {
  return videoReducer(state, {
    type: 'uploading_to_processing',
    signal: state.abortController.signal,
    jobId: 'job-1',
  })
}
beforeEach(() => jest.clearAllMocks())
afterEach(() => jest.restoreAllMocks())

test('frozen idle singleton and compressing constructor preserve raw identity and field presence', () => {
  expect(Object.isFrozen(NO_VIDEO)).toBe(true)
  expect(NO_VIDEO.abortController.signal.aborted).toBe(true)
  expect(Object.keys(NO_VIDEO)).toEqual([
    'status',
    'progress',
    'abortController',
    'asset',
    'video',
    'jobId',
    'pendingPublish',
    'telemetry',
    'altText',
    'captions',
  ])
  expect(NO_VIDEO).toMatchObject({
    status: 'idle',
    progress: 0,
    asset: undefined,
    video: undefined,
    jobId: undefined,
    pendingPublish: undefined,
    telemetry: undefined,
    altText: '',
    captions: [],
  })
  const {state, controller} = setup()
  expect(Object.keys(state)).toEqual([
    'status',
    'progress',
    'abortController',
    'asset',
    'telemetry',
    'altText',
    'captions',
  ])
  expect(state).toMatchObject({
    status: 'compressing',
    progress: 0,
    altText: '',
    captions: [],
  })
  expect(state.abortController).toBe(controller)
  expect(state.asset).toBe(asset)
  expect(state.telemetry).toBe(telemetry)
  expect(setup().state.captions).not.toBe(state.captions)
})

test('aborted and stale signals return precisely the same state and never invoke callbacks', () => {
  const {state, controller, signal} = setup()
  const other = new AbortController()
  const updater = jest.fn((prev: VideoState['captions']) => prev)
  const log = jest.spyOn(console, 'error').mockImplementation(() => {})
  expect(
    videoReducer(state, {
      type: 'update_captions',
      signal: other.signal,
      updater,
    }),
  ).toBe(state)
  expect(
    videoReducer(state, {
      type: 'to_error',
      signal: other.signal,
      error: 'stale',
    }),
  ).toBe(state)
  controller.abort()
  expect(
    videoReducer(state, {type: 'update_progress', signal, progress: 1}),
  ).toBe(state)
  expect(videoReducer(state, {type: 'update_captions', signal, updater})).toBe(
    state,
  )
  expect(updater).not.toHaveBeenCalled()
  expect(log).not.toHaveBeenCalled()
})

test.each([false, true])(
  'compression, upload, processing and completion preserve native objects (skip=%s)',
  compressionSkipped => {
    const {state, controller, signal} = setup()
    let current = videoReducer(state, {
      type: 'update_progress',
      signal,
      progress: 0.5,
    })
    expect(current.progress).toBe(0.15)
    current = startUploading(current, compressionSkipped)
    expect(current).toMatchObject({
      status: 'uploading',
      progress: compressionSkipped ? 0 : 0.3,
      compressionSkipped,
    })
    expect(current.asset).toBe(asset)
    expect(current.video).toBe(compressed)
    expect(current.abortController).toBe(controller)
    expect(current.telemetry).toBe(telemetry)
    expect(current.captions).toBe(state.captions)
    current = videoReducer(current, {
      type: 'update_progress',
      signal,
      progress: 0.75,
    })
    const lastProgress = current.progress
    expect(
      videoReducer(current, {type: 'update_progress', signal, progress: 0})
        .progress,
    ).toBe(lastProgress)
    current = startProcessing(current)
    expect(current).toMatchObject({
      status: 'processing',
      progress: 0.5,
      jobId: 'job-1',
      jobStatus: null,
    })
    const status = job(52)
    current = videoReducer(current, {
      type: 'update_job_status',
      signal,
      jobStatus: status,
    })
    expect(current.progress).toBe(0.76)
    if (current.status !== 'processing') throw new Error('Expected processing')
    expect(current.jobStatus).toBe(status)
    current = videoReducer(current, {
      type: 'update_job_status',
      signal,
      jobStatus: job(),
    })
    expect(current.progress).toBe(0.76)
    current = videoReducer(current, {type: 'to_done', signal, blobRef: blob})
    if (current.status !== 'done') throw new Error('Expected done')
    expect(Object.keys(current)).toEqual([
      'status',
      'progress',
      'abortController',
      'asset',
      'video',
      'pendingPublish',
      'telemetry',
      'altText',
      'captions',
    ])
    expect(current.progress).toBe(1)
    expect(current.pendingPublish.blobRef).toBe(blob)
    expect(current.video).toBe(compressed)
    expect(current.telemetry).toBe(telemetry)
  },
)

test('error transitions preserve original null normalization and other raw references', () => {
  const {state, signal} = setup()
  const uploading = startUploading(state)
  const processing = startProcessing(uploading)
  const done = videoReducer(processing, {
    type: 'to_done',
    signal,
    blobRef: blob,
  })
  for (const current of [state, uploading, processing, done]) {
    const failed = videoReducer(current, {
      type: 'to_error',
      signal,
      error: 'failed',
    })
    if (failed.status !== 'error') throw new Error('Expected error')
    expect(Object.keys(failed)).toEqual([
      'status',
      'progress',
      'abortController',
      'error',
      'asset',
      'video',
      'jobId',
      'telemetry',
      'altText',
      'captions',
    ])
    expect(failed.asset).toBe(current.asset ?? null)
    expect(failed.video).toBe(current.video ?? null)
    expect(failed.jobId).toBe(current.jobId ?? null)
    expect(failed.captions).toBe(current.captions)
    expect(failed.telemetry).toBe(telemetry)
    expect(failed.abortController).toBe(current.abortController)
    expect(failed.progress).toBe(current.progress)
  }
})

test('open spread preserves original native Babel callback order, method receiver and unknown keys', () => {
  const {state, signal} = setup()
  const symbol = Symbol('extra')
  const extra = {raw: true}
  const getter = jest.fn(() => extra)
  Object.defineProperties(state, {
    [symbol]: {enumerable: true, value: extra},
    extra: {enumerable: true, get: getter},
    hidden: {enumerable: false, value: true},
  })
  const captions: VideoState['captions'] = []
  const updater = function (this: unknown, previous: VideoState['captions']) {
    expect(this).toBe(action)
    expect(previous).toBe(state.captions)
    expect(getter).toHaveBeenCalledTimes(0)
    // Native Jest/Babel evaluates the updater before copying the open spread.
    // Both original and emitted source retain the same native spread expression.
    state.altText = 'mutated after spread'
    return captions
  }
  const action: VideoAction = {type: 'update_captions', signal, updater}
  const next = videoReducer(state, action)
  expect(next.altText).toBe('mutated after spread')
  expect(state.altText).toBe('mutated after spread')
  expect(next.captions).toBe(captions)
  expect(Object.getOwnPropertyDescriptor(next, symbol)?.value).toBe(extra)
  expect(Object.getOwnPropertyDescriptor(next, 'extra')?.value).toBe(extra)
  expect(Object.hasOwn(next, 'hidden')).toBe(false)
  expect(getter).toHaveBeenCalledTimes(1)
})

test('unsupported phase and raw unknown action retain original logging and state identity', () => {
  const {state, signal} = setup()
  const log = jest.spyOn(console, 'error').mockImplementation(() => {})
  expect(
    videoReducer(state, {
      type: 'uploading_to_processing',
      signal,
      jobId: 'unexpected',
    }),
  ).toBe(state)
  expect(log).toHaveBeenLastCalledWith(
    'Unexpected video action (uploading_to_processing) while in compressing state',
  )
  const uploading = startUploading(state)
  const previous = log.mock.calls.length
  expect(startUploading(uploading)).toBe(uploading)
  expect(log.mock.calls.length).toBe(previous)
  const unknown = {type: 'unknown-action', signal} as unknown as VideoAction
  expect(videoReducer(state, unknown)).toBe(state)
  expect(log).toHaveBeenLastCalledWith(
    'Unexpected video action (unknown-action) while in compressing state',
  )
})
