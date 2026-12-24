import {type ImagePickerAsset} from 'expo-image-picker'
import {type compress, type probe} from '@bsky.app/video-compressor'

import {VIDEO_MAX_SIZE} from '#/lib/constants'
import {logger} from '#/logger'
import {compressVideo} from './videoCompress'
import {
  COMPRESSION_MAX_DIMENSION,
  COMPRESSION_MIN_SIZE_BYTES,
  COMPRESSION_TARGET_BITRATE,
} from './videoCompressionConstants'

test('original shared constant values are preserved', () => {
  expect([
    COMPRESSION_TARGET_BITRATE,
    COMPRESSION_MAX_DIMENSION,
    COMPRESSION_MIN_SIZE_BYTES,
  ]).toEqual([3_000_000, 1920, 25_000_000])
})

const asset: ImagePickerAsset = {
  uri: 'file:///synthetic.mov',
  width: 320,
  height: 240,
  mimeType: 'video/mp4',
  fileSize: 2_000_000,
}
const threshold = 25 * 1024 * 1024
const metadata = {
  mimeType: 'video/mp4',
  codec: 'h264',
  width: 320,
  height: 240,
  duration: 1,
  bitrate: 23,
  fileSize: 123,
  hasAudio: true,
  frameRate: 30,
  rotation: 0,
  isHDR: false,
}
const rawResult = {
  uri: 'file:///compressed.mp4',
  size: 123,
  mimeType: 'video/mp4',
  codec: 'h264' as const,
  audioDropped: false,
  [Symbol('extra')]: {native: true},
}
const mockProbe = jest.fn<ReturnType<typeof probe>, Parameters<typeof probe>>()
const mockCompress = jest.fn<
  ReturnType<typeof compress>,
  Parameters<typeof compress>
>()
jest.mock('@bsky.app/video-compressor', () => ({
  probe: (...args: Parameters<typeof probe>) => mockProbe(...args),
  compress: (...args: Parameters<typeof compress>) => mockCompress(...args),
}))
beforeEach(() => {
  jest.clearAllMocks()
  mockProbe.mockReset().mockResolvedValue(metadata)
  mockCompress.mockReset().mockResolvedValue(rawResult)
  jest.spyOn(logger, 'debug').mockImplementation(() => {})
  jest.spyOn(logger, 'error').mockImplementation(() => {})
  jest
    .spyOn(globalThis, 'fetch')
    .mockRejectedValue(new Error('unexpected live request'))
})
afterEach(() => jest.restoreAllMocks())

test('GIF bypasses probe and encoder and preserves absent bytes and raw fallback size', async () => {
  const onProbe = jest.fn<void, [typeof metadata]>(),
    input = {...asset, mimeType: 'image/gif', fileSize: undefined}
  const result = await compressVideo(input, {onProbe})
  expect(result).toEqual({
    uri: input.uri,
    size: -1,
    mimeType: 'image/gif',
    passthroughReason: 'gif',
  })
  expect(Object.keys(result)).toEqual([
    'uri',
    'size',
    'mimeType',
    'passthroughReason',
  ])
  expect(mockProbe).not.toHaveBeenCalled()
  expect(mockCompress).not.toHaveBeenCalled()
  expect(onProbe).not.toHaveBeenCalled()
})

test('accepted input below 25 MiB returns original with exact raw probe callback identity and order', async () => {
  const onProbe = jest.fn<void, [typeof metadata]>()
  const input = {...asset, fileSize: threshold - 1}
  const promise = compressVideo(input, {onProbe})
  expect(mockProbe).toHaveBeenCalledWith(input.uri)
  expect(onProbe).not.toHaveBeenCalled()
  expect(mockCompress).not.toHaveBeenCalled()
  await Promise.resolve()
  expect(onProbe.mock.calls[0]?.[0]).toBe(metadata)
  const result = await promise
  expect(result).toEqual({
    uri: input.uri,
    size: threshold - 1,
    mimeType: 'video/mp4',
    passthroughReason: 'below-byte-threshold',
  })
  expect(Object.keys(result)).toEqual([
    'uri',
    'size',
    'mimeType',
    'passthroughReason',
  ])
})

test('exact threshold invokes encoder after probe in original await turn and returns entire native result', async () => {
  const onProbe = jest.fn<void, [typeof metadata]>(),
    onProgress = jest.fn<void, [number]>(),
    signal = new AbortController().signal
  const input = {...asset, fileSize: threshold}
  const promise = compressVideo(input, {onProbe, onProgress, signal})
  expect(mockCompress).not.toHaveBeenCalled()
  await Promise.resolve()
  expect(onProbe.mock.calls[0]?.[0]).toBe(metadata)
  expect(mockCompress).toHaveBeenCalledWith(
    input.uri,
    {
      targetBitrate: 3_000_000,
      maxSize: 1920,
      codec: 'auto',
      frameRateCap: 30,
      mimeType: 'video/mp4',
      fileSize: threshold,
      passthroughBelowBytes: 0,
      passthroughGif: false,
    },
    {onProgress, signal},
  )
  expect(Object.keys(mockCompress.mock.calls[0]?.[1] ?? {})).toEqual([
    'targetBitrate',
    'maxSize',
    'codec',
    'frameRateCap',
    'mimeType',
    'fileSize',
    'passthroughBelowBytes',
    'passthroughGif',
  ])
  expect(Object.keys(mockCompress.mock.calls[0]?.[2] ?? {})).toEqual([
    'onProgress',
    'signal',
  ])
  expect(await promise).toBe(rawResult)
})

test('unacceptable format or absent MIME forces transcode regardless of size, with original undefined keys', async () => {
  for (const mimeType of ['video/x-unsupported', undefined]) {
    const input = {...asset, mimeType, fileSize: undefined}
    expect(await compressVideo(input)).toBe(rawResult)
    const call = mockCompress.mock.calls.at(-1)
    expect(call?.[1]).toEqual({
      targetBitrate: 3_000_000,
      maxSize: 1920,
      codec: 'auto',
      frameRateCap: 30,
      mimeType,
      fileSize: undefined,
      passthroughBelowBytes: 0,
      passthroughGif: false,
    })
    expect(call?.[2]).toEqual({onProgress: undefined, signal: undefined})
    expect(Object.hasOwn(call?.[1] ?? {}, 'fileSize')).toBe(true)
    expect(Object.hasOwn(call?.[2] ?? {}, 'signal')).toBe(true)
  }
  expect(mockProbe).not.toHaveBeenCalled()
})

test('probe rejections and a throwing user probe callback are informational only, preserving raw identity', async () => {
  const raw = {
    get RE_EXN_ID() {
      throw new Error('do not inspect native reason')
    },
  }
  mockProbe.mockRejectedValueOnce(raw)
  const first = await compressVideo(asset, {onProbe: jest.fn()})
  expect(first.passthroughReason).toBe('below-byte-threshold')
  expect(logger.debug).toHaveBeenCalledWith('video probe failed', {
    safeMessage: raw,
  })
  const callbackReason = Symbol('probe callback')
  const onProbe = () => {
    // oxlint-disable-next-line typescript/only-throw-error
    throw callbackReason
  }
  const second = await compressVideo(asset, {onProbe})
  expect(second.passthroughReason).toBe('below-byte-threshold')
  expect(logger.debug).toHaveBeenLastCalledWith('video probe failed', {
    safeMessage: callbackReason,
  })
  expect(mockCompress).not.toHaveBeenCalled()
})

test('accepted file at limit falls back on raw native encoding rejection with exact log/shape', async () => {
  const raw = {
    get RE_EXN_ID() {
      throw new Error('do not inspect native reason')
    },
  }
  mockCompress.mockRejectedValue(raw)
  const input = {...asset, fileSize: VIDEO_MAX_SIZE}
  const result = await compressVideo(input)
  expect(result).toEqual({
    uri: input.uri,
    size: VIDEO_MAX_SIZE,
    mimeType: 'video/mp4',
    passthroughReason: 'compress-error-fallback',
  })
  expect(Object.keys(result)).toEqual([
    'uri',
    'size',
    'mimeType',
    'passthroughReason',
  ])
  expect(logger.error).toHaveBeenCalledWith(
    'Error compressing video, uploading original',
    {safeMessage: raw},
  )
  expect(mockCompress).toHaveBeenCalledTimes(1)
})

test.each([
  'aborted',
  'unsupported',
  'missing size',
  'larger than limit',
] as const)(
  'encoder rejection %s escapes with original identity, no fallback log',
  async condition => {
    const raw = Symbol('raw native rejection'),
      controller = new AbortController()
    let input: ImagePickerAsset = {...asset, fileSize: threshold}
    if (condition === 'aborted') controller.abort()
    if (condition === 'unsupported')
      input = {...input, mimeType: 'video/x-unsupported'}
    if (condition === 'missing size') input = {...input, fileSize: undefined}
    if (condition === 'larger than limit')
      input = {...input, fileSize: VIDEO_MAX_SIZE + 1}
    mockCompress.mockRejectedValue(raw)
    await expect(
      compressVideo(input, {signal: controller.signal}),
    ).rejects.toBe(raw)
    expect(mockCompress).toHaveBeenCalledTimes(1)
    expect(logger.error).not.toHaveBeenCalled()
  },
)

test('nullish file metadata and callback values remain forwarded raw where present', async () => {
  const input = {
    ...asset,
    mimeType: null,
    fileSize: null,
  } as unknown as ImagePickerAsset
  const opts = {
    onProgress: null,
    signal: null,
    onProbe: null,
  } as unknown as Parameters<typeof compressVideo>[1]
  expect(await compressVideo(input, opts)).toBe(rawResult)
  expect(mockCompress.mock.calls[0]?.[1]).toMatchObject({
    mimeType: null,
    fileSize: null,
  })
  expect(mockCompress.mock.calls[0]?.[2]).toEqual({
    onProgress: null,
    signal: null,
  })
  expect(mockProbe).not.toHaveBeenCalled()
})
