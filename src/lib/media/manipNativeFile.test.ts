import {Image} from 'react-native'
import {Directory} from 'expo-file-system'

import {
  extFromMime,
  getImageDim,
  moveToPermanentPath,
  normalizePath,
  prepareShareDirectory,
  safeDelete,
  withTempFile,
} from './manipNativeFile'

const mockTrace: unknown[][] = []
const mockUuid = jest.fn(() => 'uuid')
const mockInfo = jest.fn<unknown, [string]>()
const mockCopy = jest.fn<Promise<void>, [string, string]>()
const mockWrite = jest.fn<Promise<void>, [string, string, unknown]>()
const mockDirectoryCreate = jest.fn<void, [string, unknown]>()
const mockDirectoryList = jest.fn<Iterable<{uri: string}>, []>()
let mockDirectoryExists = true
class MockDirectory {
  uri: string
  constructor(parent: string | MockDirectory, name?: string) {
    this.uri = typeof parent === 'string' ? parent : parent.uri + '/' + name
    mockTrace.push(['directory', this.uri])
  }
  get exists() {
    mockTrace.push(['directoryExists', this.uri])
    return mockDirectoryExists
  }
  create(options: unknown) {
    mockTrace.push(['create', this.uri, options])
    mockDirectoryCreate(this.uri, options)
  }
  list() {
    mockTrace.push(['list', this.uri])
    return mockDirectoryList()
  }
  delete() {
    mockTrace.push(['deleteDir', this.uri])
  }
}
class MockFile {
  uri: string
  constructor(parent: string | MockDirectory, name?: string) {
    this.uri = typeof parent === 'string' ? parent : parent.uri + '/' + name
    mockTrace.push(['file', this.uri])
  }
  copy(destination: MockFile) {
    mockTrace.push(['copy', this.uri, destination.uri])
    return mockCopy(this.uri, destination.uri)
  }
  write(encoded: string, options: unknown) {
    mockTrace.push(['write', this.uri, encoded, options])
    return mockWrite(this.uri, encoded, options)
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
      return mockInfo(path)
    },
  },
  EncodingType: {Base64: 'base64'},
}))
jest.mock('react-native-uuid', () => ({
  v4: () => {
    mockTrace.push(['uuid'])
    return mockUuid()
  },
}))
jest.mock('expo-image-manipulator', () => ({SaveFormat: {JPEG: 'jpeg'}}))
jest.mock('expo-sharing', () => ({}))
jest.mock('./imageManipulator', () => ({renderImage: jest.fn()}))
jest.mock('./mediaLibrary', () => ({Album: {}, Asset: {}}))
jest.mock('#/env', () => ({IS_ANDROID: true, IS_IOS: false}))
jest.mock('#/logger', () => ({logger: {}}))
jest.mock('#/lib/strings/errors', () => ({isCancelledError: jest.fn()}))
beforeEach(() => {
  mockTrace.length = 0
  mockUuid.mockClear()
  mockInfo.mockReset().mockReturnValue({isDirectory: false, exists: true})
  mockCopy.mockReset().mockResolvedValue(undefined)
  mockWrite.mockReset().mockResolvedValue(undefined)
  mockDirectoryCreate.mockClear()
  mockDirectoryList.mockReset().mockReturnValue([])
  mockDirectoryExists = true
})
afterEach(() => jest.restoreAllMocks())

test('native path normalization and raw old MIME dictionary lookup', () => {
  expect(normalizePath('/cache/image')).toBe('file:///cache/image')
  expect(normalizePath('file:///cache/image')).toBe('file:///cache/image')
  expect(normalizePath('content://image')).toBe('content://image')
  expect(normalizePath('')).toBe('')
  expect(
    ['image/jpeg', 'image/webp', 'image/png', 'image/gif'].map(extFromMime),
  ).toEqual(['jpg', 'webp', 'png', 'gif'])
  expect(extFromMime(null)).toBeUndefined()
  expect(extFromMime('')).toBeUndefined()
  expect(extFromMime('image/unknown')).toBeUndefined()
  // The original plain JS object has inherited properties; preserve its native lookup.
  expect(extFromMime('constructor')).toBe(Object)
})

test('native safeDelete preserves path/Directory/File choice and short-circuit getter order', () => {
  const reads: string[] = []
  mockInfo.mockReturnValueOnce({
    get isDirectory() {
      reads.push('directory')
      return true
    },
    get exists() {
      throw Error('unread')
    },
  })
  safeDelete('/dir')
  mockInfo.mockReturnValueOnce({
    get isDirectory() {
      reads.push('directory')
      return null
    },
    get exists() {
      reads.push('exists')
      return true
    },
  })
  safeDelete('/file')
  mockInfo.mockReturnValueOnce({isDirectory: false, exists: false})
  safeDelete('/absent')
  expect(reads).toEqual(['directory', 'directory', 'exists'])
  expect(mockTrace).toEqual([
    ['info', 'file:///dir'],
    ['directory', 'file:///dir'],
    ['deleteDir', 'file:///dir'],
    ['info', 'file:///file'],
    ['file', 'file:///file'],
    ['deleteFile', 'file:///file'],
    ['info', 'file:///absent'],
  ])
})

test('native raw synchronous deletion failure reaches console unchanged; invalid path fails before catch', () => {
  const reason = {
    get RE_EXN_ID() {
      throw Error('must not inspect')
    },
  }
  const spy = jest.spyOn(console, 'error').mockImplementation(() => {})
  mockInfo.mockImplementationOnce(() => {
    // oxlint-disable-next-line typescript/only-throw-error -- deliberate foreign raw exception
    throw reason
  })
  expect(safeDelete('/file')).toBeUndefined()
  expect(spy).toHaveBeenCalledWith('Failed to delete file', reason)
  expect(() => safeDelete(undefined as unknown as string)).toThrow(TypeError)
  expect(spy).toHaveBeenCalledTimes(1)
})

test('native move evaluates default cache before UUID, copies before deleting, and preserves custom Directory identity', async () => {
  expect(await moveToPermanentPath('/source.jpg', '.jpg')).toBe(
    'file:///cache/uuid.jpg',
  )
  expect(mockTrace).toEqual([
    ['cache'],
    ['uuid'],
    ['file', 'file:///cache/uuid.jpg'],
    ['file', 'file:///source.jpg'],
    ['copy', 'file:///source.jpg', 'file:///cache/uuid.jpg'],
    ['info', 'file:///source.jpg'],
    ['file', 'file:///source.jpg'],
    ['deleteFile', 'file:///source.jpg'],
  ])
  mockTrace.length = 0
  const directory = new Directory('file:///custom')
  Object.defineProperty(directory, 'BS_PRIVATE_NESTED_SOME_NONE', {
    get: () => {
      throw Error('must not inspect native Directory')
    },
  })
  expect(await moveToPermanentPath('/source.jpg', '.png', directory)).toBe(
    'file:///custom/uuid.png',
  )
  expect(mockTrace).not.toContainEqual(['cache'])
  expect(mockTrace).toContainEqual([
    'copy',
    'file:///source.jpg',
    'file:///custom/uuid.png',
  ])
})

test('failed native copy rejects with the raw value and does not delete source', async () => {
  const reason = {kind: 'copy failed'}
  mockCopy.mockRejectedValueOnce(reason)
  await expect(moveToPermanentPath('/source.jpg', '.jpg')).rejects.toBe(reason)
  expect(mockInfo).not.toHaveBeenCalled()
})

test('share directory uses native for-of iterator ordering; nonexistent directory creates exact options', () => {
  const reads: string[] = []
  mockDirectoryList.mockReturnValueOnce({
    *[Symbol.iterator]() {
      reads.push('first')
      yield {
        get uri() {
          reads.push('uri1')
          return '/first'
        },
      }
      reads.push('second')
      yield {
        get uri() {
          reads.push('uri2')
          return '/second'
        },
      }
    },
  })
  const existing = prepareShareDirectory()
  expect(existing.uri).toBe('file:///cache/bsky-share')
  expect(reads).toEqual(['first', 'uri1', 'second', 'uri2'])
  expect(mockInfo.mock.calls).toEqual([['file:///first'], ['file:///second']])
  expect(mockDirectoryCreate).not.toHaveBeenCalled()
  mockDirectoryExists = false
  mockTrace.length = 0
  const created = prepareShareDirectory()
  expect(created.uri).toBe('file:///cache/bsky-share')
  expect(mockDirectoryCreate.mock.calls).toEqual([
    ['file:///cache/bsky-share', {intermediates: true}],
  ])
  expect(mockTrace).toEqual([
    ['cache'],
    ['directory', 'file:///cache/bsky-share'],
    ['directoryExists', 'file:///cache/bsky-share'],
    ['create', 'file:///cache/bsky-share', {intermediates: true}],
  ])
})

test('temporary file write/callback/cleanup preserve original await lifecycle, sync callback return, and raw failure', async () => {
  const callback = jest.fn((url: string) => {
    mockTrace.push(['callback', url])
    return {raw: 9}
  })
  expect(await withTempFile('sample.txt', 'YQ==', callback)).toEqual({raw: 9})
  expect(mockTrace).toEqual([
    ['cache'],
    ['uuid'],
    ['directory', 'file:///cache/uuid'],
    ['create', 'file:///cache/uuid', {intermediates: true}],
    ['file', 'file:///cache/uuid/sample.txt'],
    ['write', 'file:///cache/uuid/sample.txt', 'YQ==', {encoding: 'base64'}],
    ['callback', 'file:///cache/uuid/sample.txt'],
    ['info', 'file:///cache/uuid'],
    ['file', 'file:///cache/uuid'],
    ['deleteFile', 'file:///cache/uuid'],
  ])
  const reason = {
    get RE_EXN_ID() {
      throw Error('must not inspect')
    },
  }
  mockTrace.length = 0
  mockWrite.mockRejectedValueOnce(reason)
  await expect(
    withTempFile('sample.txt', 'YQ==', () => Promise.resolve(0)),
  ).rejects.toBe(reason)
  expect(mockTrace.at(-1)).toEqual(['deleteFile', 'file:///cache/uuid'])
  mockTrace.length = 0
  await expect(
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- deliberate foreign raw rejection control
    withTempFile('sample.txt', 'YQ==', () => Promise.reject(reason)),
  ).rejects.toBe(reason)
  expect(mockTrace.at(-1)).toEqual(['deleteFile', 'file:///cache/uuid'])
})

test('native dimensions preserve actual callback values and exact raw failure event', async () => {
  const spy = jest.spyOn(Image, 'getSize')
  spy.mockImplementationOnce((_path, onSuccess) => {
    onSuccess?.(13, 17)
  })
  const dimensions = await getImageDim('file:///image')
  expect(dimensions).toEqual({width: 13, height: 17})
  expect(Object.keys(dimensions)).toEqual(['width', 'height'])
  const reason = {kind: 'raw dimension failure'}
  spy.mockImplementationOnce((_path, _onSuccess, onFailure) => {
    onFailure?.(reason)
  })
  await expect(getImageDim('file:///image')).rejects.toBe(reason)
})

test('share directory closes a non-self-iterable iterator when the entry accessor throws', () => {
  const reason = Object.defineProperty({}, 'RE_EXN_ID', {
    get() {
      throw new Error('raw reason must not be inspected')
    },
  })
  const trace: string[] = []
  const iterable: Iterable<{uri: string}> = {
    [Symbol.iterator]() {
      expect(this).toBe(iterable)
      trace.push('open')
      return {
        next() {
          trace.push('next')
          return {
            done: false,
            value: {
              get uri(): string {
                // oxlint-disable-next-line typescript/only-throw-error -- deliberate foreign raw exception
                throw reason
              },
            },
          }
        },
        return() {
          trace.push('return')
          return {done: true, value: undefined}
        },
      }
    },
  }
  mockDirectoryList.mockReturnValueOnce(iterable)
  try {
    prepareShareDirectory()
    throw new Error('expected raw exception')
  } catch (error) {
    expect(error).toBe(reason)
  }
  expect(trace).toEqual(['open', 'next', 'return'])
  expect(mockInfo).not.toHaveBeenCalled()
})
