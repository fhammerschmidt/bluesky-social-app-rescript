import {
  type ImageManipulatorContext,
  type ImageResult,
} from 'expo-image-manipulator'

import {type ComposerImage} from '#/state/ComposerImageState'
import {getImageCacheDirectory, moveIfNecessary} from './image/cache'
import {compressImage} from './image/compress'
import {renderImage} from './imageManipulator'
import {getUriSize} from './uriSize'
import {createChunkReader} from './video/multipart/readChunk'
import {type CompressedVideo} from './video/types'

let mockNative = true
let mockExists = true
let mockSize = 17
const mockOps: unknown[][] = []
const mockData = Uint8Array.from([1, 2, 3, 4, 5, 6])
const mockMove = jest.fn(async (_source: string, _destination: string) => {})
const mockRead = jest.fn((offset: number, size: number) =>
  mockData.slice(offset, offset + size),
)
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('nanoid/non-secure', () => ({
  nanoid: (size: number) => 'x'.repeat(size),
}))
jest.mock('expo-file-system', () => ({
  Paths: {
    get cache() {
      mockOps.push(['cache'])
      return {uri: 'file://cache'}
    },
  },
  Directory: class {
    uri: string
    constructor(parent: {uri: string}, name: string) {
      this.uri = parent.uri + '/' + name
      mockOps.push(['directory', this.uri])
    }
    create(options: unknown) {
      mockOps.push(['create', this.uri, options])
    }
  },
  File: class {
    uri: string
    constructor(path: string | {uri: string}, name?: string) {
      this.uri = typeof path === 'string' ? path : path.uri + '/' + name
      mockOps.push(['file', this.uri])
    }
    get exists() {
      return mockExists
    }
    get size() {
      return mockSize
    }
    async move(destination: {uri: string}) {
      await mockMove(this.uri, destination.uri)
    }
    open() {
      mockOps.push(['open', this.uri])
      return {
        offset: 0,
        readBytesSync(size: number) {
          return mockRead(this.offset, size)
        },
        close() {
          mockOps.push(['close'])
        },
      }
    }
  },
}))
const mockManipulate = jest.fn<unknown, [string]>()
const mockRender = jest.fn<Promise<unknown>, []>()
const mockSave = jest.fn<Promise<ImageResult>, [unknown]>()
const mockReleaseContext = jest.fn()
const mockReleaseImage = jest.fn()
const mockContext = {renderAsync: mockRender, release: mockReleaseContext}
const mockImage = {saveAsync: mockSave, release: mockReleaseImage}
jest.mock('expo-image-manipulator', () => ({
  ImageManipulator: {manipulate: (source: string) => mockManipulate(source)},
}))
const mockCompress = jest.fn<Promise<unknown>, [unknown, unknown]>()
jest.mock('./image/compressToFit', () => ({
  compressToFit: (source: unknown, opts: unknown) => mockCompress(source, opts),
}))

const webSize = jest.requireActual<typeof import('./uriSize')>(
  './uriSize.web.res.js',
).getUriSize
const webChunk = jest.requireActual<
  typeof import('./video/multipart/readChunk')
>('./video/multipart/readChunk.web.res.js').createChunkReader
const video: CompressedVideo = {
  uri: 'file://video.mp4',
  mimeType: 'video/mp4',
  size: 6,
}

beforeEach(() => {
  mockNative = true
  mockExists = true
  mockSize = 17
  mockOps.length = 0
  jest.clearAllMocks()
  mockRead.mockImplementation((offset, size) =>
    mockData.slice(offset, offset + size),
  )
  mockMove.mockResolvedValue(undefined)
  mockManipulate.mockReturnValue(mockContext)
  mockRender.mockResolvedValue(mockImage)
  mockSave.mockResolvedValue({uri: 'file://out.jpg', width: 10, height: 20})
})
afterEach(() => jest.restoreAllMocks())

test('native size throws synchronously on absent file and keeps full JS numeric range', async () => {
  mockSize = 2 ** 40
  await expect(getUriSize('file://source')).resolves.toBe(2 ** 40)
  expect(mockOps).toEqual([['file', 'file://source']])
  mockExists = false
  expect(() => getUriSize('file://missing')).toThrow(
    'Failed to read image size',
  )
})

test('native chunk read seeks synchronously before returning a promise and closes the same handle', async () => {
  const reader = createChunkReader(video)
  const first = reader.read(1, 2),
    second = reader.read(4, 2)
  expect(mockRead.mock.calls).toEqual([
    [1, 2],
    [4, 2],
  ])
  expect(await first).toEqual(Uint8Array.from([2, 3]))
  expect(await second).toEqual(Uint8Array.from([5, 6]))
  const failure = {reason: 'raw'}
  mockRead.mockImplementationOnce(() => {
    // oxlint-disable-next-line typescript/only-throw-error -- exercise arbitrary JS thrown values
    throw failure
  })
  try {
    void reader.read(0, 1)
    throw new Error('Expected synchronous failure')
  } catch (error) {
    expect(error).toBe(failure)
  }
  reader.close()
  expect(mockOps).toEqual([['file', video.uri], ['open', video.uri], ['close']])
})

test('web byte ranges share the original ArrayBuffer and fetch once for concurrent reads', async () => {
  const bytes = new ArrayBuffer(6)
  new Uint8Array(bytes).set(mockData)
  const arrayBuffer = jest.fn(() => Promise.resolve(bytes))
  const fetchMock = jest
    .spyOn(globalThis, 'fetch')
    .mockResolvedValue({arrayBuffer} as unknown as Response)
  const reader = webChunk(video)
  const [a, b] = await Promise.all([reader.read(1, 2), reader.read(4, 2)])
  expect(fetchMock).toHaveBeenCalledTimes(1)
  expect(arrayBuffer).toHaveBeenCalledTimes(1)
  expect(a.buffer).toBe(bytes)
  expect(b.buffer).toBe(bytes)
  a[0] = 99
  expect(new Uint8Array(bytes)[1]).toBe(99)
  await expect(reader.read(6, 1)).rejects.toMatchObject({name: 'RangeError'})
  reader.close()
  const provided = webChunk({...video, bytes})
  expect((await provided.read(0, 1)).buffer).toBe(bytes)
  expect(fetchMock).toHaveBeenCalledTimes(1)
})

test('web chunk reader retains rejected fetch promise and raw rejection identity', async () => {
  const failure = {error: 'network'}
  const fetchMock = jest.spyOn(globalThis, 'fetch').mockRejectedValue(failure)
  const reader = webChunk(video)
  await expect(reader.read(0, 1)).rejects.toBe(failure)
  await expect(reader.read(0, 1)).rejects.toBe(failure)
  expect(fetchMock).toHaveBeenCalledTimes(1)
  const blob = {size: 2 ** 40}
  fetchMock.mockResolvedValue({
    blob: () => Promise.resolve(blob),
  } as unknown as Response)
  await expect(webSize('file://anything')).resolves.toBe(blob.size)
})

test('cache directory shared, native move normalizes path, creates directory and awaits move, web is no-op', async () => {
  const first = getImageCacheDirectory()
  expect(first).toBe(getImageCacheDirectory())
  expect(first?.uri).toBe('file://cache/bsky-composer')
  const destination = 'file://cache/bsky-composer/' + 'x'.repeat(36)
  const already = first?.uri + '/existing.jpg'
  await expect(moveIfNecessary(already)).resolves.toBe(already)
  await expect(moveIfNecessary('/tmp/photo.jpg')).resolves.toBe(destination)
  expect(mockMove).toHaveBeenCalledWith('file:///tmp/photo.jpg', destination)
  expect(mockOps).toEqual([
    ['cache'],
    ['directory', first?.uri],
    ['file', 'file:///tmp/photo.jpg'],
    ['file', destination],
    ['create', first?.uri, {idempotent: true, intermediates: true}],
  ])
  mockNative = false
  expect(getImageCacheDirectory()).toBeNull()
  await expect(moveIfNecessary('/tmp/photo.jpg')).resolves.toBe(
    '/tmp/photo.jpg',
  )
  expect(mockMove).toHaveBeenCalledTimes(1)
})

test('image manipulation awaits save and releases image then context, preserving exact options/result', async () => {
  const order: string[] = []
  const result: ImageResult = {uri: 'file://out.jpg', width: 10, height: 20}
  const options = {compress: 0.6}
  mockRender.mockImplementationOnce(() => {
    order.push('render')
    return Promise.resolve(mockImage)
  })
  mockSave.mockImplementationOnce(() => {
    order.push('save')
    return Promise.resolve(result)
  })
  mockReleaseImage.mockImplementationOnce(() => order.push('image.release'))
  mockReleaseContext.mockImplementationOnce(() => order.push('context.release'))
  const manipulate = jest.fn((context: ImageManipulatorContext) => {
    expect(context).toBe(mockContext)
    order.push('manipulate')
  })
  await expect(renderImage('file://source', manipulate, options)).resolves.toBe(
    result,
  )
  expect(mockManipulate).toHaveBeenCalledWith('file://source')
  expect(mockSave.mock.calls[0][0]).toBe(options)
  expect(order).toEqual([
    'manipulate',
    'render',
    'save',
    'image.release',
    'context.release',
  ])
})
test.each(['manipulate', 'render', 'save'] as const)(
  'cleanup and raw rejection identity on %s failure',
  async phase => {
    const fail = {phase}
    const manipulate = () => {
      // oxlint-disable-next-line typescript/only-throw-error -- exercise arbitrary JS thrown values
      if (phase === 'manipulate') throw fail
    }
    if (phase === 'render') mockRender.mockRejectedValueOnce(fail)
    if (phase === 'save') mockSave.mockRejectedValueOnce(fail)
    await expect(renderImage('file://source', manipulate)).rejects.toBe(fail)
    expect(mockReleaseContext).toHaveBeenCalledTimes(1)
    expect(mockReleaseImage).toHaveBeenCalledTimes(phase === 'save' ? 1 : 0)
  },
)

test('compression scheduler caps concurrency and retains source/transform/options references', async () => {
  const completions: (() => void)[] = []
  mockCompress.mockImplementation(
    () =>
      new Promise<void>(resolve => {
        completions.push(resolve)
      }),
  )
  const source = {
    path: 'file://source.jpg',
    width: 1,
    height: 1,
    mime: 'image/jpeg',
    id: '1',
  }
  const transformed = {
    path: 'file://edit.jpg',
    width: 1,
    height: 1,
    mime: 'image/jpeg',
  }
  const opts = {maxDimension: 123, maxSize: 456}
  const a: ComposerImage = {alt: '', source},
    b: ComposerImage = {alt: '', source, transformed}
  const pending = [
    compressImage(a, opts),
    compressImage(b, opts),
    compressImage(a, opts),
  ]
  expect(mockCompress).toHaveBeenCalledTimes(2)
  expect(mockCompress.mock.calls[0][0]).toBe(source)
  expect(mockCompress.mock.calls[1][0]).toBe(transformed)
  expect(mockCompress.mock.calls[0][1]).toBe(opts)
  completions.shift()?.()
  await pending[0]
  expect(mockCompress).toHaveBeenCalledTimes(3)
  completions.shift()?.()
  completions.shift()?.()
  await Promise.all(pending)
})
