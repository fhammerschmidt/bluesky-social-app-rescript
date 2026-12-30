import {type ImagePickerAsset} from 'expo-image-picker'
import {
  type AudioCodec,
  type InputAudioTrack,
  type VideoCodec,
} from 'mediabunny'

import {VIDEO_MAX_SIZE} from '#/lib/constants'
import {VideoTooLargeError} from '#/lib/media/video/errors'
import {logger} from '#/logger'
import {compressVideo} from './videoCompress.web'
import {
  calculateDimensions,
  findEncodableAudioCodec,
  findEncodableVideoCodec,
  probeWithMediaBunny,
} from './videoCompressionWebHelpers'

const originalBytes = new ArrayBuffer(16),
  encodedBytes = new ArrayBuffer(8)
const mockFormats = [{format: 'mp4'}, {format: 'webm'}]
let trace: string[] = []
const mockAudioTrack = {
  codec: 'aac',
  numberOfChannels: 2,
  sampleRate: 48_000,
  canDecode: jest.fn<Promise<boolean>, []>(),
}
const mockVideoTrack = {
  displayWidth: 3840,
  displayHeight: 2160,
  getCodec: jest.fn<Promise<string | null>, []>(),
  getCodedWidth: jest.fn<Promise<number>, []>(),
  getCodedHeight: jest.fn<Promise<number>, []>(),
  getRotation: jest.fn<Promise<number>, []>(),
  hasHighDynamicRange: jest.fn<Promise<boolean>, []>(),
  computePacketStats: jest.fn<
    Promise<{averageBitrate: number; averagePacketRate: number}>,
    [number]
  >(),
}
const mockGetVideo = jest.fn<Promise<typeof mockVideoTrack | null>, []>(),
  mockGetAudio = jest.fn<Promise<typeof mockAudioTrack | null>, []>(),
  mockDuration = jest.fn<Promise<number>, []>()
const mockDispose = jest.fn<void, [MockInput]>()
const mockCanEncodeVideo = jest.fn<
  Promise<boolean>,
  [VideoCodec, {width: number; height: number; bitrate: number}]
>()
const mockCanEncodeAudio = jest.fn<
  Promise<boolean>,
  [AudioCodec, {numberOfChannels: number; sampleRate: number}]
>()
const mockInputs: MockInput[] = []
class MockBlobSource {
  constructor(readonly blob: Blob) {
    trace.push('blob source')
  }
}
class MockInput {
  constructor(readonly options: {source: MockBlobSource; formats: unknown[]}) {
    mockInputs.push(this)
    trace.push('input')
  }
  getPrimaryVideoTrack() {
    trace.push('video track')
    return mockGetVideo()
  }
  getPrimaryAudioTrack() {
    trace.push('audio track')
    return mockGetAudio()
  }
  computeDuration() {
    trace.push('duration')
    return mockDuration()
  }
  dispose() {
    trace.push('dispose')
    mockDispose(this)
  }
}
let mockTargetBuffer: ArrayBuffer | null = encodedBytes
class MockBufferTarget {
  buffer = mockTargetBuffer
}
class MockMp4Format {}
class MockWebMFormat {}
class MockOutput {
  constructor(
    readonly options: {
      format: MockMp4Format | MockWebMFormat
      target: MockBufferTarget
    },
  ) {}
}
const mockExecute = jest.fn<Promise<void>, []>(),
  mockCancel = jest.fn<Promise<void>, []>()
const mockConversion = {
  onProgress: undefined as undefined | ((progress: number) => void),
  execute: mockExecute,
  cancel: mockCancel,
}
const mockInit = jest.fn<
  Promise<typeof mockConversion>,
  [
    {
      input: MockInput
      output: MockOutput
      video: {
        codec: VideoCodec
        bitrate: number
        width: number
        height: number
        fit: string
      }
      audio?: {codec: AudioCodec}
    },
  ]
>()
const mockLoad = jest.fn<Promise<unknown>, []>()
const mockWebCodecs = jest.fn<boolean, []>()
jest.mock('./MediaBunnyLoader', () => ({loadMediaBunny: () => mockLoad()}))
jest.mock('#/view/com/composer/videos/ComposerVideoMetadata', () => ({
  hasWebCodecs: () => mockWebCodecs(),
}))

function blob(size = 32_000_000, type = 'video/mp4') {
  return {
    size,
    type,
    arrayBuffer: jest
      .fn<Promise<ArrayBuffer>, []>()
      .mockResolvedValue(originalBytes),
  } as unknown as Blob
}
function asset(file: Blob): ImagePickerAsset {
  return {uri: 'blob:synthetic', width: 3840, height: 2160, file: file as File}
}
const asAudioTrack = () => mockAudioTrack as unknown as InputAudioTrack
beforeEach(() => {
  jest.clearAllMocks()
  trace = []
  mockInputs.length = 0
  mockDispose.mockReset()
  mockWebCodecs.mockReturnValue(true)
  jest
    .spyOn(globalThis, 'fetch')
    .mockRejectedValue(new Error('unexpected live request'))
  jest.spyOn(logger, 'debug').mockImplementation(() => {})
  jest.spyOn(logger, 'warn').mockImplementation(() => {})
  jest.spyOn(logger, 'error').mockImplementation(() => {})
  mockLoad.mockReset().mockResolvedValue({
    INPUT_FORMATS: mockFormats,
    BlobSource: MockBlobSource,
    Input: MockInput,
    canEncodeVideo: mockCanEncodeVideo,
    canEncodeAudio: mockCanEncodeAudio,
    BufferTarget: MockBufferTarget,
    Conversion: {init: mockInit},
    Mp4OutputFormat: MockMp4Format,
    WebMOutputFormat: MockWebMFormat,
    Output: MockOutput,
  })
  mockGetVideo.mockReset().mockResolvedValue(mockVideoTrack)
  mockGetAudio.mockReset().mockResolvedValue(mockAudioTrack)
  mockDuration.mockReset().mockResolvedValue(42.5)
  mockVideoTrack.getCodec.mockReset().mockImplementation(() => {
    trace.push('codec')
    return Promise.resolve('avc')
  })
  mockVideoTrack.getCodedWidth.mockReset().mockImplementation(() => {
    trace.push('width')
    return Promise.resolve(3840)
  })
  mockVideoTrack.getCodedHeight.mockReset().mockImplementation(() => {
    trace.push('height')
    return Promise.resolve(2160)
  })
  mockVideoTrack.getRotation.mockReset().mockImplementation(() => {
    trace.push('rotation')
    return Promise.resolve(90)
  })
  mockVideoTrack.hasHighDynamicRange.mockReset().mockImplementation(() => {
    trace.push('hdr')
    return Promise.resolve(true)
  })
  mockVideoTrack.computePacketStats.mockReset().mockImplementation(() => {
    trace.push('packets')
    return Promise.resolve({averageBitrate: 123.6, averagePacketRate: 29.97})
  })
  mockAudioTrack.canDecode.mockReset().mockResolvedValue(true)
  mockCanEncodeVideo.mockReset().mockResolvedValue(true)
  mockCanEncodeAudio.mockReset().mockResolvedValue(true)
  mockTargetBuffer = encodedBytes
  mockConversion.onProgress = undefined
  mockExecute.mockReset().mockResolvedValue(undefined)
  mockCancel.mockReset().mockResolvedValue(undefined)
  mockInit.mockReset().mockResolvedValue(mockConversion)
})
afterEach(() => {
  jest.restoreAllMocks()
})

test('dimension calculation preserves original scale, rounding and signed-zero boundary', () => {
  for (const [w, h, cap, expected] of [
    [3840, 2160, 1920, {width: 1920, height: 1080}],
    [720, 1280, 1920, {width: 720, height: 1280}],
    [1001, 1999, 1920, {width: 961, height: 1920}],
    [0, -0, 1920, {width: 0, height: -0}],
    [1920, 1920, 1920, {width: 1920, height: 1920}],
  ] as const)
    expect(calculateDimensions(w, h, cap)).toEqual(expected)
  expect(calculateDimensions(NaN, 100, 1920)).toEqual({width: NaN, height: NaN})
})

test.each(['avc', 'hevc', 'vp9', 'vp8', null] as const)(
  'video codec preference stops exactly at %s without binding receiver',
  async selected => {
    mockCanEncodeVideo.mockImplementation(codec =>
      Promise.resolve(codec === selected),
    )
    const result = await findEncodableVideoCodec(1920, 1080)
    const codecs: VideoCodec[] = ['avc', 'hevc', 'vp9', 'vp8']
    const selectedIndex = selected === null ? 3 : codecs.indexOf(selected)
    expect(mockCanEncodeVideo.mock.calls).toEqual(
      codecs
        .slice(0, selectedIndex + 1)
        .map(codec => [codec, {width: 1920, height: 1080, bitrate: 3_000_000}]),
    )
    expect(
      mockCanEncodeVideo.mock.contexts.every(value => value === undefined),
    ).toBe(true)
    expect(result).toEqual(
      selected === null
        ? null
        : {codec: selected, useWebM: selected === 'vp8' || selected === 'vp9'},
    )
  },
)

test('absent audio still loads lazy module, undecodable audio returns null, MP4 only tries AAC', async () => {
  expect(await findEncodableAudioCodec(null, false)).toBeNull()
  expect(mockLoad).toHaveBeenCalledTimes(1)
  expect(mockAudioTrack.canDecode).not.toHaveBeenCalled()
  expect(mockCanEncodeAudio).not.toHaveBeenCalled()
  mockAudioTrack.canDecode.mockResolvedValueOnce(false)
  expect(await findEncodableAudioCodec(asAudioTrack(), false)).toBeNull()
  expect(mockCanEncodeAudio).not.toHaveBeenCalled()
  expect(await findEncodableAudioCodec(asAudioTrack(), false)).toEqual({
    codec: 'aac',
  })
  expect(mockCanEncodeAudio.mock.calls).toEqual([
    ['aac', {numberOfChannels: 2, sampleRate: 48_000}],
  ])
  expect(
    mockCanEncodeAudio.mock.contexts.every(value => value === undefined),
  ).toBe(true)
})

test('WebM audio negotiates opus then vorbis and preserves native getter reads', async () => {
  const reads: string[] = []
  const track = {
    ...mockAudioTrack,
    get codec() {
      reads.push('codec')
      return 'aac'
    },
    get numberOfChannels() {
      reads.push('channels')
      return 2
    },
    get sampleRate() {
      reads.push('rate')
      return 48_000
    },
  } as unknown as InputAudioTrack
  mockCanEncodeAudio.mockImplementation(codec =>
    Promise.resolve(codec === 'vorbis'),
  )
  expect(await findEncodableAudioCodec(track, true)).toEqual({codec: 'vorbis'})
  expect(mockCanEncodeAudio.mock.calls).toEqual([
    ['opus', {numberOfChannels: 2, sampleRate: 48_000}],
    ['vorbis', {numberOfChannels: 2, sampleRate: 48_000}],
  ]) // Actual app Babel memoizes repeated immutable track reads in both versions.
  expect(reads).toEqual(['codec', 'channels', 'rate'])
})

test('probe constructs native class/raw source and reads seven promises in original order before disposing once', async () => {
  const inputBlob = blob(100, '')
  mockVideoTrack.getCodec.mockImplementationOnce(() => {
    trace.push('codec')
    return Promise.resolve(null)
  })
  mockGetAudio.mockResolvedValueOnce(null)
  const run = probeWithMediaBunny(inputBlob)
  expect(mockInputs).toHaveLength(0)
  await Promise.resolve()
  expect(mockInputs).toHaveLength(1)
  expect(mockInputs[0]).toBeInstanceOf(MockInput)
  expect(mockInputs[0]?.options.source).toBeInstanceOf(MockBlobSource)
  expect(mockInputs[0]?.options.source.blob).toBe(inputBlob)
  expect(mockInputs[0]?.options.formats).toBe(mockFormats)
  const result = await run
  expect(trace).toEqual([
    'blob source',
    'input',
    'video track',
    'audio track',
    'codec',
    'width',
    'height',
    'rotation',
    'hdr',
    'packets',
    'duration',
    'dispose',
  ])
  expect(mockVideoTrack.computePacketStats).toHaveBeenCalledWith(100)
  expect(mockDispose).toHaveBeenCalledWith(mockInputs[0])
  expect(result).toEqual({
    mimeType: 'video/mp4',
    codec: 'unknown',
    width: 3840,
    height: 2160,
    duration: 42.5,
    bitrate: 124,
    fileSize: 100,
    hasAudio: false,
    frameRate: 29.97,
    rotation: 90,
    isHDR: true,
  })
  expect(Object.keys(result)).toEqual([
    'mimeType',
    'codec',
    'width',
    'height',
    'duration',
    'bitrate',
    'fileSize',
    'hasAudio',
    'frameRate',
    'rotation',
    'isHDR',
  ])
})

test('missing video track, arbitrary native rejection and Promise.all failure each dispose exactly once', async () => {
  mockGetVideo.mockResolvedValueOnce(null)
  await expect(probeWithMediaBunny(blob())).rejects.toThrow(
    'No video track found',
  )
  expect(mockGetAudio).not.toHaveBeenCalled()
  expect(mockDispose).toHaveBeenCalledTimes(1)
  const raw = {
    get RE_EXN_ID() {
      throw new Error('do not inspect native reason')
    },
  }
  mockGetVideo.mockRejectedValueOnce(raw)
  await expect(probeWithMediaBunny(blob())).rejects.toBe(raw)
  expect(mockDispose).toHaveBeenCalledTimes(2)
  const reason = Symbol('stats')
  mockVideoTrack.getCodec.mockRejectedValueOnce(reason)
  await expect(probeWithMediaBunny(blob())).rejects.toBe(reason)
  expect(mockDispose).toHaveBeenCalledTimes(3)
  expect(mockDuration).toHaveBeenCalledTimes(1)
})

test('native finally disposal failure overrides success without normalizing thrown reason', async () => {
  const raw = Symbol('dispose failure')
  mockDispose.mockImplementationOnce(() => {
    // oxlint-disable-next-line typescript/only-throw-error
    throw raw
  })
  await expect(probeWithMediaBunny(blob())).rejects.toBe(raw)
  expect(mockDispose).toHaveBeenCalledTimes(1)
})

test('actual web compression caller probes small raw File before passthrough and preserves original bytes', async () => {
  const input = blob(100),
    onProbe = jest.fn<void, [unknown]>()
  const result = await compressVideo(asset(input), {onProbe})
  expect(mockInputs).toHaveLength(1)
  expect(onProbe).toHaveBeenCalledWith(
    expect.objectContaining({fileSize: 100, hasAudio: true}),
  )
  expect(result).toEqual({
    uri: 'blob:synthetic',
    size: 100,
    bytes: originalBytes,
    mimeType: 'video/mp4',
    passthroughReason: 'below-byte-threshold',
  })
  expect(result.bytes).toBe(originalBytes)
  expect(mockInit).not.toHaveBeenCalled()
  expect(mockDispose).toHaveBeenCalledWith(mockInputs[0])
})

test('actual web compressor reaches migrated codec helpers and original conversion with exact raw output/abort callback', async () => {
  const input = blob(),
    onProgress = jest.fn<void, [number]>(),
    controller = new AbortController()
  const result = await compressVideo(asset(input), {
    onProgress,
    signal: controller.signal,
  })
  expect(mockLoad).toHaveBeenCalledTimes(3)
  expect(mockInputs).toHaveLength(1)
  expect(mockInit).toHaveBeenCalledTimes(1)
  const call = mockInit.mock.calls[0]?.[0]
  expect(call?.input).toBe(mockInputs[0])
  expect(call?.output.options.format).toBeInstanceOf(MockMp4Format)
  expect(call?.video).toEqual({
    codec: 'avc',
    bitrate: 3_000_000,
    width: 1920,
    height: 1080,
    fit: 'contain',
  })
  expect(call?.audio).toEqual({codec: 'aac'})
  expect(mockConversion.onProgress).toBe(onProgress)
  expect(mockExecute).toHaveBeenCalledTimes(1)
  expect(mockDispose).toHaveBeenCalledWith(mockInputs[0])
  expect(result).toEqual({
    uri: 'blob:synthetic',
    size: 8,
    bytes: encodedBytes,
    mimeType: 'video/mp4',
  })
  expect(result.bytes).toBe(encodedBytes)
  controller.abort()
  expect(mockCancel).toHaveBeenCalledTimes(1)
})

test('original File avoids fetch; absent File awaits fetch then blob in two native turns', async () => {
  const input = blob(100)
  const readBlob = jest.fn<Promise<Blob>, []>().mockResolvedValue(input)
  const fetch = jest.mocked(globalThis.fetch)
  fetch.mockResolvedValueOnce({blob: readBlob} as unknown as Response)
  const noFile = {...asset(input), file: undefined}
  const promise = compressVideo(noFile)
  expect(fetch).toHaveBeenCalledWith(noFile.uri)
  expect(readBlob).not.toHaveBeenCalled()
  await Promise.resolve()
  expect(readBlob).toHaveBeenCalledTimes(1)
  const result = await promise
  expect(result.bytes).toBe(originalBytes)
  expect(result.passthroughReason).toBe('below-byte-threshold')
  fetch.mockClear()
  expect((await compressVideo(asset(input))).bytes).toBe(originalBytes)
  expect(fetch).not.toHaveBeenCalled()
})

test('raw fetch and blob response errors bypass compression fallback and retain identity', async () => {
  const noFile = {...asset(blob()), file: undefined}
  const raw = {
    get RE_EXN_ID() {
      throw new Error('do not inspect native reason')
    },
  }
  jest.mocked(globalThis.fetch).mockRejectedValueOnce(raw)
  await expect(compressVideo(noFile)).rejects.toBe(raw)
  const reason = Symbol('blob read')
  jest.mocked(globalThis.fetch).mockResolvedValueOnce({
    blob: jest.fn().mockRejectedValue(reason),
  } as unknown as Response)
  await expect(compressVideo(noFile)).rejects.toBe(reason)
  expect(logger.warn).not.toHaveBeenCalled()
  expect(mockLoad).not.toHaveBeenCalled()
})

test('GIF wins over missing WebCodecs; both skip probe and lazy module', async () => {
  mockWebCodecs.mockReturnValue(false)
  const onProbe = jest.fn<void, [unknown]>()
  expect(
    (await compressVideo(asset(blob(32_000_000, 'image/gif')), {onProbe}))
      .passthroughReason,
  ).toBe('gif')
  expect(
    (await compressVideo(asset(blob(32_000_000)), {onProbe})).passthroughReason,
  ).toBe('no-webcodecs')
  expect(mockWebCodecs).toHaveBeenCalledTimes(4)
  expect(onProbe).not.toHaveBeenCalled()
  expect(mockLoad).not.toHaveBeenCalled()
})

test('web threshold is exactly 25 million bytes; absent audio emits original undefined option key', async () => {
  expect(
    (await compressVideo(asset(blob(25_000_000 - 1)))).passthroughReason,
  ).toBe('below-byte-threshold')
  expect(mockLoad).not.toHaveBeenCalled()
  mockGetAudio.mockResolvedValueOnce(null)
  const result = await compressVideo(asset(blob(25_000_000)))
  expect(result.bytes).toBe(encodedBytes)
  expect(Object.keys(result)).toEqual(['uri', 'size', 'bytes', 'mimeType'])
  expect(mockInit.mock.calls[0]?.[0].audio).toBeUndefined()
  expect(Object.hasOwn(mockInit.mock.calls[0]?.[0] ?? {}, 'audio')).toBe(true)
  expect(mockCanEncodeAudio).not.toHaveBeenCalled()
})

test('failed metadata probe disposes its own input, logs raw reason and proceeds to a fresh encoder', async () => {
  const reason = Symbol('probe rejection')
  mockGetVideo.mockRejectedValueOnce(reason)
  const onProbe = jest.fn<void, [unknown]>()
  const result = await compressVideo(asset(blob()), {onProbe})
  expect(result.bytes).toBe(encodedBytes)
  expect(onProbe).not.toHaveBeenCalled()
  expect(mockInputs).toHaveLength(2)
  expect(mockDispose.mock.calls).toEqual([[mockInputs[0]], [mockInputs[1]]])
  expect(logger.debug).toHaveBeenCalledWith('video probe failed', {
    safeMessage: reason,
  })
  expect(logger.warn).not.toHaveBeenCalled()
})

test.each(['no video', 'no codec', 'no audio codec'] as const)(
  'encoder capability failure %s disposes once and falls back',
  async kind => {
    if (kind === 'no video') mockGetVideo.mockResolvedValueOnce(null)
    if (kind === 'no codec') mockCanEncodeVideo.mockResolvedValue(false)
    if (kind === 'no audio codec') mockCanEncodeAudio.mockResolvedValue(false)
    const result = await compressVideo(asset(blob()))
    expect(result).toEqual({
      uri: 'blob:synthetic',
      size: 32_000_000,
      bytes: originalBytes,
      mimeType: 'video/mp4',
      passthroughReason: 'compress-error-fallback',
    })
    expect(Object.keys(result)).toEqual([
      'uri',
      'size',
      'bytes',
      'mimeType',
      'passthroughReason',
    ])
    expect(result.bytes).toBe(originalBytes)
    expect(mockDispose.mock.calls).toEqual([[mockInputs[0]]])
    expect(mockInit).not.toHaveBeenCalled()
    const message =
      kind === 'no video'
        ? 'No video track found'
        : kind === 'no codec'
          ? 'No supported video codec available'
          : 'Cannot encode audio codec: aac'
    expect(logger.warn).toHaveBeenCalledWith(
      'compress: MediaBunny compression failed, using original',
      {safeMessage: new Error(message)},
    )
  },
)

test('original init failure does not dispose; native execute rejection disposes before fallback', async () => {
  const raw = Symbol('native init failure')
  mockInit.mockRejectedValueOnce(raw)
  const first = await compressVideo(asset(blob()))
  expect(first.passthroughReason).toBe('compress-error-fallback')
  expect(mockDispose).not.toHaveBeenCalled()
  expect(logger.warn).toHaveBeenLastCalledWith(
    'compress: MediaBunny compression failed, using original',
    {safeMessage: raw},
  )
  const reason = {
    get RE_EXN_ID() {
      throw new Error('do not inspect native reason')
    },
  }
  mockExecute.mockRejectedValueOnce(reason)
  const second = await compressVideo(asset(blob()))
  expect(second.bytes).toBe(originalBytes)
  expect(mockDispose.mock.calls).toEqual([[mockInputs[1]]])
  expect(logger.warn).toHaveBeenLastCalledWith(
    'compress: MediaBunny compression failed, using original',
    {safeMessage: reason},
  )
})

test('finally disposal throw supersedes execute rejection, and empty successful output logs same raw error', async () => {
  const raw = Symbol('dispose failure'),
    executeError = Symbol('execute failure')
  mockExecute.mockRejectedValueOnce(executeError)
  mockDispose.mockImplementationOnce(() => {
    // oxlint-disable-next-line typescript/only-throw-error
    throw raw
  })
  expect((await compressVideo(asset(blob()))).passthroughReason).toBe(
    'compress-error-fallback',
  )
  expect(logger.warn).toHaveBeenLastCalledWith(
    'compress: MediaBunny compression failed, using original',
    {safeMessage: raw},
  )
  mockTargetBuffer = null
  const result = await compressVideo(asset(blob()))
  expect(result.passthroughReason).toBe('compress-error-fallback')
  const err = jest.mocked(logger.error).mock.calls.at(-1)?.[0]
  expect(err).toEqual(new Error('Compression produced empty output'))
  expect(logger.warn).toHaveBeenLastCalledWith(
    'compress: MediaBunny compression failed, using original',
    {safeMessage: err},
  )
})

test('encoded output above cap falls back; oversized original throws exact native VideoTooLargeError before bytes read', async () => {
  const largeBytes = new ArrayBuffer(8)
  Object.defineProperty(largeBytes, 'byteLength', {value: VIDEO_MAX_SIZE + 1})
  mockTargetBuffer = largeBytes
  const result = await compressVideo(asset(blob()))
  expect(result.passthroughReason).toBe('compress-error-fallback')
  expect(logger.warn).toHaveBeenLastCalledWith(
    'compress: MediaBunny compression failed, using original',
    {safeMessage: expect.any(VideoTooLargeError)},
  )
  mockWebCodecs.mockReturnValue(false)
  const original = blob(VIDEO_MAX_SIZE + 1)
  await expect(compressVideo(asset(original))).rejects.toBeInstanceOf(
    VideoTooLargeError,
  )
  expect(original.arrayBuffer).not.toHaveBeenCalled()
})

test('raw passthrough bytes rejection escapes without another compression warning', async () => {
  const reason = Symbol('arrayBuffer failure')
  const input = blob(100)
  jest.mocked(input.arrayBuffer).mockRejectedValueOnce(reason)
  await expect(compressVideo(asset(input))).rejects.toBe(reason)
  expect(logger.warn).not.toHaveBeenCalled()
  expect(mockLoad).not.toHaveBeenCalled()
})

test('VP9 WebM conversion keeps exact original audio/format options and completion telemetry', async () => {
  mockCanEncodeVideo.mockImplementation(codec =>
    Promise.resolve(codec === 'vp9'),
  )
  mockCanEncodeAudio.mockImplementation(codec =>
    Promise.resolve(codec === 'vorbis'),
  )
  jest
    .spyOn(performance, 'now')
    .mockReturnValueOnce(100)
    .mockReturnValueOnce(112.6)
  const result = await compressVideo(asset(blob()))
  const call = mockInit.mock.calls[0]?.[0]
  expect(call?.output.options.format).toBeInstanceOf(MockWebMFormat)
  expect(call?.video).toEqual({
    codec: 'vp9',
    bitrate: 3_000_000,
    width: 1920,
    height: 1080,
    fit: 'contain',
  })
  expect(call?.audio).toEqual({codec: 'vorbis'})
  expect(result).toEqual({
    uri: 'blob:synthetic',
    size: 8,
    bytes: encodedBytes,
    mimeType: 'video/webm',
  })
  expect(logger.debug).toHaveBeenCalledWith('compress: completed', {
    from: 'video/mp4',
    to: 'video/webm',
    originalSize: 32_000_000,
    compressedSize: 8,
    savedBytes: 31_999_992,
    savedPercent: '100.0%',
    elapsedMs: 13,
  })
})

test('already-aborted web signal preserves original conversion invocation; no implicit cancel', async () => {
  const controller = new AbortController()
  controller.abort()
  const add = jest.spyOn(controller.signal, 'addEventListener')
  const result = await compressVideo(asset(blob()), {signal: controller.signal})
  expect(result.bytes).toBe(encodedBytes)
  expect(add).toHaveBeenCalledWith('abort', expect.any(Function), {once: true})
  expect(mockExecute).toHaveBeenCalledTimes(1)
  expect(mockCancel).not.toHaveBeenCalled()
})
