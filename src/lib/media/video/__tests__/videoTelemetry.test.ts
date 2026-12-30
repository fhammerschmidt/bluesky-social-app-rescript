import {Platform} from 'react-native'

import {createVideoTelemetry} from '../videoTelemetry'

const mockSpanTrace: unknown[][] = []
let mockSpanIndex = 0
jest.mock('nanoid/non-secure', () => ({nanoid: () => 'upload-test'}))
jest.mock('#/logger/sentry/SentryRuntime', () => ({
  Sentry: {
    startInactiveSpan(options: unknown) {
      const id = mockSpanIndex++
      mockSpanTrace.push(['start', id, options])
      return {
        id,
        end() {
          mockSpanTrace.push(['end', id])
        },
        setAttribute(key: string, value: unknown) {
          mockSpanTrace.push(['attribute', id, key, value])
        },
      }
    },
    withActiveSpan(parent: {id: number}, fn: () => unknown) {
      mockSpanTrace.push(['active', parent.id])
      return fn()
    },
  },
}))

const asset = {
  uri: 'file://local-only/video.mp4',
  mimeType: 'video/mp4',
  fileSize: 25000,
  duration: 1234,
  width: 320,
  height: 240,
}
const engine =
  Platform.OS === 'web'
    ? 'web:mediabunny@1.66.5'
    : 'native:@bsky.app/video-compressor@0.3.3'
let time = 0

beforeEach(() => {
  time = 1000
  mockSpanTrace.length = 0
  mockSpanIndex = 0
  jest.spyOn(Date, 'now').mockImplementation(() => time)
})
afterEach(() => jest.restoreAllMocks())

function setup() {
  const controller = new AbortController()
  const metric = jest.fn()
  const telemetry = createVideoTelemetry({
    asset,
    signal: controller.signal,
    metric,
  })
  return {controller, metric, telemetry}
}

describe('video upload telemetry', () => {
  it('records each phase and ends the parent before the separate publish event', () => {
    const {telemetry, metric, controller} = setup()
    telemetry.picked()
    telemetry.compressStarted()
    time += 100
    telemetry.compressCompleted({size: 4000, mimeType: 'video/webm'})
    telemetry.uploadStarted(4000)
    time += 500
    telemetry.uploadCompleted('job-1')
    telemetry.processingStarted('job-1')
    time += 200
    telemetry.processingCompleted()
    const ended = mockSpanTrace.length
    controller.abort()
    expect(mockSpanTrace).toHaveLength(ended)
    time += 50
    telemetry.published()
    expect(metric.mock.calls.map(([event]) => event)).toEqual([
      'video:upload:picked',
      'video:upload:compressStarted',
      'video:upload:compressCompleted',
      'video:upload:uploadStarted',
      'video:upload:uploadCompleted',
      'video:upload:processingStarted',
      'video:upload:processingCompleted',
      'video:upload:published',
    ])
    expect(metric).toHaveBeenCalledWith('video:upload:uploadCompleted', {
      uploadId: 'upload-test',
      engine,
      jobId: 'job-1',
      bytes: 4000,
      elapsedMs: 500,
      throughputBytesPerSec: 8000,
    })
    expect(metric).toHaveBeenCalledWith('video:upload:published', {
      uploadId: 'upload-test',
      engine,
      jobId: 'job-1',
      totalElapsedMs: 850,
    })
    expect(mockSpanTrace.filter(([event]) => event === 'end')).toEqual([
      ['end', 1],
      ['end', 2],
      ['end', 3],
      ['end', 0],
    ])
    expect(mockSpanTrace).toContainEqual(['attribute', 0, 'outcome', 'ok'])
    expect(JSON.stringify([mockSpanTrace, metric.mock.calls])).not.toContain(
      asset.uri,
    )
  })

  it('records abandonment and ends both spans exactly once on abort', () => {
    const {telemetry, metric, controller} = setup()
    telemetry.compressStarted()
    time += 123
    controller.abort()
    controller.abort()
    expect(metric.mock.calls).toHaveLength(2)
    expect(metric).toHaveBeenCalledWith('video:upload:abandoned', {
      uploadId: 'upload-test',
      engine,
      phase: 'compress',
      jobId: undefined,
      elapsedInPhaseMs: 123,
    })
    expect(mockSpanTrace.filter(([event]) => event === 'end')).toEqual([
      ['end', 1],
      ['end', 0],
    ])
    expect(mockSpanTrace).toContainEqual([
      'attribute',
      0,
      'outcome',
      'cancelled',
    ])
  })

  it('recognizes native Error instances and truncates their message', () => {
    const {telemetry, metric, controller} = setup()
    telemetry.compressStarted()
    time += 42
    telemetry.compressFailed(new TypeError('x'.repeat(300)))
    controller.abort()
    expect(metric).toHaveBeenCalledWith('video:upload:compressFailed', {
      uploadId: 'upload-test',
      engine,
      errorClass: 'TypeError',
      errorMessage: 'x'.repeat(256),
      elapsedMs: 42,
    })
    expect(metric.mock.calls).toHaveLength(2)
    expect(mockSpanTrace).toContainEqual(['attribute', 0, 'outcome', 'error'])
    const unknown = setup()
    unknown.telemetry.uploadFailed(Symbol('not an Error'))
    expect(unknown.metric).toHaveBeenCalledWith('video:upload:uploadFailed', {
      uploadId: 'upload-test',
      engine,
      errorClass: 'Unknown',
      bytes: 0,
      elapsedMs: 0,
    })
  })
})
