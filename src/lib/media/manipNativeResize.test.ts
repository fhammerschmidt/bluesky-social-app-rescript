import {
  compressIfNeeded,
  downloadAndResize,
  downloadImage,
} from './manipNativeResize'

const mockTrace: unknown[][] = []
const mockSizes = new Map<string, number>()
const mockMissing = new Set<string>()
const mockRender = jest.fn<
  Promise<unknown>,
  [
    string,
    ((context: {resize: (value: unknown) => unknown}) => unknown)?,
    {format?: string; compress?: number}?,
  ]
>()
const mockDownload = jest.fn<
  Promise<MockFile>,
  [string, MockDirectory, {idempotent: boolean; signal: AbortSignal}]
>()
const mockMove = jest.fn<Promise<void>, [string, string]>()
const mockCopy = jest.fn<Promise<void>, [string, string]>()
const mockInfo = jest.fn(() => ({exists: true, isDirectory: false}))
let mockCreateError: unknown
let mockDownloadMime = 'image/jpeg'
let mockResizeCount = 0
class MockDirectory {
  uri: string
  constructor(parent: string | MockDirectory, name?: string) {
    this.uri = typeof parent === 'string' ? parent : parent.uri + '/' + name
    mockTrace.push(['directory', this.uri])
  }
  create(options: unknown) {
    mockTrace.push(['create', this.uri, options])
    if (mockCreateError !== undefined) {
      // oxlint-disable-next-line typescript/only-throw-error -- deliberate foreign raw exception
      throw mockCreateError
    }
  }
  delete() {
    mockTrace.push(['deleteDir', this.uri])
  }
}
class MockFile {
  uri: string
  static downloadFileAsync(
    uri: string,
    directory: MockDirectory,
    options: {idempotent: boolean; signal: AbortSignal},
  ) {
    mockTrace.push(['download', uri, directory.uri, options])
    return mockDownload(uri, directory, options)
  }
  constructor(parent: string | MockDirectory, name?: string) {
    this.uri = typeof parent === 'string' ? parent : parent.uri + '/' + name
    mockTrace.push(['file', this.uri])
  }
  get exists() {
    mockTrace.push(['exists', this.uri])
    return !mockMissing.has(this.uri)
  }
  get size() {
    mockTrace.push(['size', this.uri])
    return mockSizes.get(this.uri) ?? 0
  }
  get type() {
    mockTrace.push(['mime', this.uri])
    return mockDownloadMime
  }
  move(destination: MockFile) {
    mockTrace.push(['move', this.uri, destination.uri])
    return mockMove(this.uri, destination.uri)
  }
  copy(destination: MockFile) {
    mockTrace.push(['copy', this.uri, destination.uri])
    return mockCopy(this.uri, destination.uri)
  }
  delete() {
    mockTrace.push(['deleteFile', this.uri])
  }
}
jest.mock('expo-file-system', () => ({
  get Directory() {
    return MockDirectory
  },
  get File() {
    return MockFile
  },
  Paths: {
    get cache() {
      mockTrace.push(['cache'])
      return {uri: 'file:///cache'}
    },
    info: (path: string) => {
      mockTrace.push(['info', path])
      return mockInfo()
    },
  },
}))
jest.mock('react-native-uuid', () => ({
  v4: () => {
    mockTrace.push(['uuid'])
    return 'uuid'
  },
}))
jest.mock('expo-image-manipulator', () => ({SaveFormat: {JPEG: 'jpeg'}}))
jest.mock('./imageManipulator', () => ({
  renderImage: (
    ...args: [
      string,
      ((context: {resize: (value: unknown) => unknown}) => unknown)?,
      {format?: string; compress?: number}?,
    ]
  ) => mockRender(...args),
}))
jest.mock('expo-sharing', () => ({}))
jest.mock('./mediaLibrary', () => ({Album: {}, Asset: {}}))
jest.mock('#/env', () => ({IS_ANDROID: true, IS_IOS: false}))
jest.mock('#/logger', () => ({logger: {}}))
jest.mock('#/lib/strings/errors', () => ({isCancelledError: jest.fn()}))
const image = {
  path: 'file:///image',
  mime: 'image/png',
  size: 1000,
  width: 400,
  height: 200,
}
const options = {maxDimension: 100, maxSize: 60}
const sourceUri = 'file:///source-render'
const downloadUri = 'https://example.test/never-contacted.png'
const deleted = () => mockTrace.filter(x => x[0] === 'info').map(x => x[1])
let renderFailureAt = -1
let renderFailure: unknown
beforeEach(() => {
  mockTrace.length = 0
  mockSizes.clear()
  mockMissing.clear()
  mockCreateError = undefined
  mockDownloadMime = 'image/jpeg'
  mockResizeCount = 0
  renderFailureAt = -1
  renderFailure = undefined
  mockInfo.mockClear()
  mockMove.mockReset().mockResolvedValue(undefined)
  mockCopy.mockReset().mockResolvedValue(undefined)
  mockDownload
    .mockReset()
    .mockImplementation((_uri, dir) =>
      Promise.resolve(new MockFile(dir, 'downloaded.jpg')),
    )
  mockRender.mockReset().mockImplementation((uri, resize, opts) => {
    mockTrace.push(['render', uri, opts])
    if (!resize)
      return Promise.resolve({uri: sourceUri, width: 400, height: 200})
    const index = ++mockResizeCount
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- deliberate foreign raw rejection control
    if (index === renderFailureAt) return Promise.reject(renderFailure)
    resize({
      resize: value => {
        mockTrace.push(['resize', value])
        return {}
      },
    })
    const out = `file:///resized-${index}.jpg`
    mockSizes.set(out, Math.round((opts?.compress ?? 0) * 100))
    return Promise.resolve({uri: out, width: 100, height: 50})
  })
})
afterEach(() => {
  jest.useRealTimers()
  jest.restoreAllMocks()
})

test('native fast path preserves original image identity and option getter order', async () => {
  const small = {...image, size: 5, [Symbol('raw')]: true}
  const reads: string[] = []
  const opts = {
    get maxDimension() {
      reads.push('dimension')
      return 100
    },
    get maxSize() {
      reads.push('size')
      return 60
    },
  }
  expect(await compressIfNeeded(small, opts)).toBe(small)
  expect(reads).toEqual(['dimension', 'size'])
  expect(mockRender).not.toHaveBeenCalled()
})

test('native binary quality search, original SDK argument counts and retained selected-file cleanup before permanent copy', async () => {
  const result = await compressIfNeeded(image, options)
  expect(mockRender.mock.calls[0]).toEqual([image.path])
  expect(mockRender.mock.calls.slice(1).map(call => call[2]?.compress)).toEqual(
    [0.51, 0.76, 0.64, 0.58, 0.61, 0.6, 0.59],
  )
  for (const call of mockRender.mock.calls.slice(1))
    expect(Object.keys(call[2]!)).toEqual(['format', 'compress'])
  expect(result).toEqual({
    path: 'file:///cache/uuid.jpg',
    mime: 'image/jpeg',
    size: 59,
    width: 100,
    height: 50,
  })
  expect(Object.keys(result)).toEqual([
    'path',
    'mime',
    'size',
    'width',
    'height',
  ])
  expect(mockTrace.filter(x => x[0] === 'resize')).toEqual(
    Array.from({length: 7}, () => ['resize', {width: 100, height: 50}]),
  )
  expect(deleted()).toEqual([
    sourceUri,
    ...Array.from({length: 6}, (_, i) => `file:///resized-${i + 1}.jpg`),
    'file:///resized-7.jpg',
  ])
  const copied = mockTrace.findIndex(x => x[0] === 'copy')
  expect(mockTrace[copied]).toEqual([
    'copy',
    'file:///resized-7.jpg',
    'file:///cache/uuid.jpg',
  ])
  expect(
    mockTrace.findIndex(
      x => x[0] === 'info' && x[1] === 'file:///resized-7.jpg',
    ),
  ).toBeGreaterThan(copied)
})

test('native resizing raw failure deletes every intermediate including prior best, without inspecting exception tag', async () => {
  const reason = {
    get RE_EXN_ID() {
      throw Error('must not inspect')
    },
  }
  renderFailureAt = 3
  renderFailure = reason
  await expect(compressIfNeeded(image, options)).rejects.toBe(reason)
  expect(deleted()).toEqual([
    sourceUri,
    'file:///resized-1.jpg',
    'file:///resized-2.jpg',
  ])
  expect(mockCopy).not.toHaveBeenCalled()
})

test('native absent intermediate and no-fit errors retain original texts and complete cleanup', async () => {
  mockMissing.add('file:///resized-1.jpg')
  await expect(compressIfNeeded(image, options)).rejects.toThrow(
    'The image manipulation library failed to create a new image.',
  )
  expect(deleted()).toEqual([sourceUri, 'file:///resized-1.jpg'])
  mockMissing.clear()
  mockTrace.length = 0
  mockResizeCount = 0
  await expect(
    compressIfNeeded(image, {maxDimension: 100, maxSize: 1}),
  ).rejects.toThrow(
    "This image is too big! We couldn't compress it down to 1 bytes",
  )
  expect(deleted()).toEqual([
    sourceUri,
    ...Array.from(
      {length: mockResizeCount},
      (_, i) => `file:///resized-${i + 1}.jpg`,
    ),
  ])
})

test('native download creates the original named directory, MIME-derived file, actual signal, and cleanup order', async () => {
  mockDownloadMime = 'image/png'
  expect(await downloadImage(downloadUri, 'name', 99)).toBe(
    'file:///cache/name.png',
  )
  const [uri, directory, opts] = mockDownload.mock.calls[0]
  expect(uri).toBe(downloadUri)
  expect(directory.uri).toBe('file:///cache/name-download')
  expect(Object.keys(opts)).toEqual(['idempotent', 'signal'])
  expect(opts.idempotent).toBe(true)
  expect(opts.signal.aborted).toBe(false)
  expect(mockMove.mock.calls).toEqual([
    ['file:///cache/name-download/downloaded.jpg', 'file:///cache/name.png'],
  ])
  expect(deleted()).toEqual(['file:///cache/name-download'])
  mockDownloadMime = 'unknown'
  mockTrace.length = 0
  expect(await downloadImage(downloadUri, 'other', 99)).toBe(
    'file:///cache/other.bin',
  )
})

test('untimed download and move rejections retain raw reason identity and clear timer/temporary files', async () => {
  jest.useFakeTimers()
  const reason = {
    get RE_EXN_ID() {
      throw Error('must not inspect')
    },
  }
  mockDownload.mockRejectedValueOnce(reason)
  await expect(downloadImage(downloadUri, 'failed', 17)).rejects.toBe(reason)
  expect(jest.getTimerCount()).toBe(0)
  expect(deleted()).toEqual(['file:///cache/failed-download'])
  mockTrace.length = 0
  mockMove.mockRejectedValueOnce(reason)
  await expect(downloadImage(downloadUri, 'moveFailed', 17)).rejects.toBe(
    reason,
  )
  expect(jest.getTimerCount()).toBe(0)
  expect(deleted()).toEqual(['file:///cache/moveFailed-download'])
})

test('native actual timeout abort converts the rejected reason and always clears the timer/files', async () => {
  jest.useFakeTimers()
  const reason = {kind: 'raw abort'}
  mockDownload.mockImplementationOnce(
    (_uri, _directory, opts) =>
      new Promise((_resolve, reject) => {
        // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- deliberate foreign abort reason
        opts.signal.addEventListener('abort', () => reject(reason), {
          once: true,
        })
      }),
  )
  const pending = downloadImage(downloadUri, 'timeout', 17)
  const expectation = expect(pending).rejects.toThrow(
    'Failed to download image - timed out',
  )
  jest.advanceTimersByTime(17)
  await expectation
  expect(mockDownload.mock.calls[0]?.[2].signal.aborted).toBe(true)
  expect(jest.getTimerCount()).toBe(0)
  expect(deleted()).toEqual(['file:///cache/timeout-download'])
})

test('native downloadAndResize invalid URL is logged without SDK access, successful download later deleted', async () => {
  const errorSpy = jest.spyOn(console, 'error').mockImplementation(() => {})
  expect(
    await downloadAndResize({uri: 'invalid-uri', ...options, timeout: 1000}),
  ).toBeUndefined()
  expect(errorSpy).toHaveBeenCalledWith(
    'Invalid URI',
    'invalid-uri',
    expect.any(TypeError),
  )
  expect(mockDownload).not.toHaveBeenCalled()
  const result = await downloadAndResize({
    uri: downloadUri,
    ...options,
    timeout: 1000,
  })
  expect(result?.path).toBe('file:///resized-7.jpg')
  expect(deleted()).toEqual([
    'file:///cache/uuid-download',
    sourceUri,
    ...Array.from({length: 6}, (_, i) => `file:///resized-${i + 1}.jpg`),
    'file:///cache/uuid.jpg',
  ])
})

test('native two-await download and cleanup retains exact Promise reaction-turn sequence', async () => {
  const events: string[] = []
  mockDownload.mockImplementationOnce((_uri, dir) => {
    events.push('download')
    return Promise.resolve(new MockFile(dir, 'source.jpg'))
  })
  mockMove.mockImplementationOnce(() => {
    events.push('move')
    return Promise.resolve()
  })
  mockInfo.mockImplementationOnce(() => {
    events.push('cleanup')
    return {exists: true, isDirectory: false}
  })
  const pending = downloadImage(downloadUri, 'turns', 1000)
  events.push('returned')
  void pending.then(() => events.push('settled'))
  let n = 0
  const allMarkers = new Promise<void>(resolve => {
    const marker = () => {
      events.push(`marker${++n}`)
      if (n < 5) queueMicrotask(marker)
      else resolve()
    }
    queueMicrotask(marker)
  })
  await pending
  await allMarkers
  expect(events).toEqual([
    'download',
    'returned',
    'move',
    'marker1',
    'cleanup',
    'marker2',
    'settled',
    'marker3',
    'marker4',
    'marker5',
  ])
})

test('native preparation and initial render failures remain outside their original cleanup scopes', async () => {
  jest.useFakeTimers()
  const reason = {kind: 'preflight failed'}
  mockCreateError = reason
  await expect(downloadImage(downloadUri, 'prepareFailed', 17)).rejects.toBe(
    reason,
  )
  expect(jest.getTimerCount()).toBe(0)
  expect(mockDownload).not.toHaveBeenCalled()
  expect(deleted()).toEqual([])
  mockCreateError = undefined
  mockRender.mockRejectedValueOnce(reason)
  await expect(compressIfNeeded(image, options)).rejects.toBe(reason)
  expect(deleted()).toEqual([])
})
