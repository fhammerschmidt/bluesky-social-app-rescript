import {
  saveBytesToDisk,
  saveImageToMediaLibrary,
  shareImageModal,
} from './manip'
import {saveToDevice} from './manipNativeSave'

const mockTrace: unknown[][] = []
let mockAndroid = false
let mockIos = true
const mockDownload = jest.fn<Promise<string>, [string, string, number]>()
const mockMove = jest.fn<Promise<string>, [string, string, unknown?]>()
const mockDelete = jest.fn<void, [string]>()
const mockAvailable = jest.fn<Promise<boolean>, []>()
const mockShare = jest.fn<Promise<void>, [string, unknown]>()
const mockRender = jest.fn<Promise<{uri: string}>, [string, unknown, unknown]>()
const mockGet = jest.fn<Promise<unknown>, [string]>()
const mockCreateAlbum = jest.fn<Promise<unknown>, [string, string[]]>()
const mockCreateAsset = jest.fn<Promise<unknown>, [string, unknown?]>()
const mockPick = jest.fn<Promise<unknown>, []>()
const mockWrite = jest.fn<Promise<void>, [string, unknown]>()
const mockInfo = jest.fn<void, [string, unknown]>()
const mockError = jest.fn<void, [unknown, unknown]>()
const mockAlbum = {id: 'album'}
const mockDirectory = {
  createFile(filename: string, type: string) {
    mockTrace.push(['createFile', filename, type])
    return {write: mockWrite}
  },
}
const mockShareDirectory = {uri: 'share-directory'}

jest.mock('#/env', () => ({
  get IS_ANDROID() {
    return mockAndroid
  },
  get IS_IOS() {
    return mockIos
  },
}))
jest.mock('#/logger', () => ({
  logger: {
    get info() {
      return mockInfo
    },
    get error() {
      return mockError
    },
  },
}))
jest.mock('#/lib/strings/errors', () => ({
  isCancelledError: (reason: unknown) =>
    String(reason).toLowerCase().includes('cancel'),
}))
jest.mock('react-native-uuid', () => ({v4: () => 'uuid'}))
jest.mock('expo-file-system', () => ({
  Directory: {
    get pickDirectoryAsync() {
      return mockPick
    },
  },
  EncodingType: {Base64: 'base64'},
}))
jest.mock('expo-image-manipulator', () => ({SaveFormat: {JPEG: 'jpeg'}}))
jest.mock('expo-sharing', () => ({
  get isAvailableAsync() {
    return mockAvailable
  },
  get shareAsync() {
    return mockShare
  },
}))
jest.mock('./imageManipulator', () => ({
  get renderImage() {
    return mockRender
  },
}))
jest.mock('./manipNativeResize', () => ({
  get downloadImage() {
    return mockDownload
  },
}))
jest.mock('./manipNativeFile', () => ({
  get moveToPermanentPath() {
    return mockMove
  },
  safeDelete: (path: string) => mockDelete(path),
  prepareShareDirectory: () => {
    mockTrace.push(['prepare'])
    return mockShareDirectory
  },
  withTempFile: async (
    filename: string,
    encoded: string,
    callback: (uri: string) => Promise<void>,
  ) => {
    mockTrace.push(['temp', filename, encoded])
    await callback('tmp')
  },
}))
jest.mock('./mediaLibrary', () => ({
  Album: {
    get get() {
      return mockGet
    },
    get create() {
      return mockCreateAlbum
    },
  },
  Asset: {
    get create() {
      return mockCreateAsset
    },
  },
}))

beforeEach(() => {
  jest.resetAllMocks()
  mockTrace.length = 0
  mockAndroid = false
  mockIos = true
  mockDownload.mockImplementation((...args) => {
    mockTrace.push(['download', ...args])
    return Promise.resolve('downloaded')
  })
  mockMove.mockImplementation((path, ext, directory) => {
    mockTrace.push(['move', path, ext, directory])
    return Promise.resolve('moved')
  })
  mockDelete.mockImplementation(path => {
    mockTrace.push(['delete', path])
  })
  mockAvailable.mockResolvedValue(true)
  mockShare.mockImplementation((...args) => {
    mockTrace.push(['share', ...args])
    return Promise.resolve()
  })
  mockRender.mockImplementation((...args) => {
    mockTrace.push(['render', ...args])
    return Promise.resolve({uri: 'jpeg'})
  })
  mockGet.mockResolvedValue(mockAlbum)
  mockCreateAlbum.mockResolvedValue(mockAlbum)
  mockCreateAsset.mockResolvedValue({})
  mockPick.mockResolvedValue(mockDirectory)
  mockWrite.mockResolvedValue(undefined)
  mockInfo.mockImplementation((...args) => {
    mockTrace.push(['info', ...args])
  })
})

const uri = 'https://cdn.bsky.app/img/feed_thumbnail/plain/did:plc:a/hash@jpeg'

test('share checks availability after reading the URI and avoids preparation', async () => {
  mockAvailable.mockResolvedValue(false)
  const options = {
    get uri() {
      mockTrace.push(['uri'])
      return uri
    },
  }
  await shareImageModal(options)
  expect(mockTrace).toEqual([['uri']])
  expect(mockAvailable).toHaveBeenCalledTimes(1)
})

test('share preserves exact render, move, share arguments and leaves the shared path', async () => {
  await shareImageModal({uri})
  expect(mockTrace).toEqual([
    ['prepare'],
    ['download', uri, 'uuid', 15000],
    ['render', 'downloaded', undefined, {format: 'jpeg', compress: 1}],
    ['move', 'jpeg', '.jpg', mockShareDirectory],
    ['share', 'moved', {mimeType: 'image/jpeg', UTI: 'image/jpeg'}],
    ['delete', 'downloaded'],
    ['delete', 'jpeg'],
  ])
})

test('share raw rejection identity and conditional cleanup', async () => {
  const reason = Object.defineProperty({}, 'RE_EXN_ID', {
    get() {
      throw new Error('raw reason must not be inspected')
    },
  })
  mockShare.mockRejectedValueOnce(reason)
  await expect(shareImageModal({uri})).rejects.toBe(reason)
  expect(mockDelete.mock.calls).toEqual([['downloaded'], ['jpeg'], ['moved']])
  mockDelete.mockClear()
  mockRender.mockRejectedValueOnce(reason)
  await expect(shareImageModal({uri})).rejects.toBe(reason)
  expect(mockDelete.mock.calls).toEqual([['downloaded']])
})

test('non-Android save uses exact one-argument SDK create and cleans destination', async () => {
  await saveImageToMediaLibrary({uri})
  expect(mockDownload.mock.calls).toEqual([
    [uri.replace('feed_thumbnail', 'download'), 'uuid', 20000],
  ])
  expect(mockCreateAsset.mock.calls).toEqual([['moved']])
  expect(mockGet).not.toHaveBeenCalled()
  expect(mockDelete.mock.calls).toEqual([['moved']])
})

test('Android saves into the album and retains raw album identity', async () => {
  mockAndroid = true
  await saveImageToMediaLibrary({uri})
  expect(mockGet.mock.calls).toEqual([['Bluesky']])
  expect(mockCreateAsset.mock.calls).toEqual([['moved', mockAlbum]])
  expect(mockCreateAsset.mock.calls[0][1]).toBe(mockAlbum)
  expect(mockCreateAlbum).not.toHaveBeenCalled()
  mockCreateAsset.mockClear()
  mockGet.mockResolvedValueOnce(null)
  await saveImageToMediaLibrary({uri})
  expect(mockCreateAsset).not.toHaveBeenCalled()
  expect(mockCreateAlbum.mock.calls).toEqual([['Bluesky', ['moved']]])
})

test('Android falls back to fresh album then DCIM with exact raw logs', async () => {
  mockAndroid = true
  const reason = Object.defineProperty({}, 'RE_EXN_ID', {
    get() {
      throw new Error('raw reason must not be inspected')
    },
  })
  const other = Symbol('album failure')
  mockCreateAsset.mockRejectedValueOnce(reason)
  mockCreateAlbum.mockRejectedValueOnce(other)
  await saveImageToMediaLibrary({uri})
  expect(mockCreateAsset.mock.calls).toEqual([['moved', mockAlbum], ['moved']])
  expect(mockCreateAlbum.mock.calls).toEqual([['Bluesky', ['moved']]])
  expect(mockInfo.mock.calls).toEqual([
    ['Failed to create asset', {safeMessage: reason}],
    ['Failed to create asset in a fresh album', {safeMessage: other}],
  ])
  expect(mockError).not.toHaveBeenCalled()
  expect(mockDelete.mock.calls).toEqual([['moved']])
})

test('outer save catch logs native Error by identity, stringifies raw and rethrows original', async () => {
  const error = new Error('asset failure')
  mockCreateAsset.mockRejectedValueOnce(error)
  await expect(saveImageToMediaLibrary({uri})).rejects.toBe(error)
  expect(mockError.mock.calls).toEqual([
    [error, {message: 'Failed to save image to media library'}],
  ])
  const reason = {toString: () => 'foreign failure'}
  mockCreateAsset.mockRejectedValueOnce(reason)
  await expect(saveImageToMediaLibrary({uri})).rejects.toBe(reason)
  expect(mockError.mock.calls[1]).toEqual([
    'foreign failure',
    {message: 'Failed to save image to media library'},
  ])
  expect(mockDelete.mock.calls).toEqual([['moved'], ['moved']])
})

test('failed download never reaches save catch or deletes a destination', async () => {
  const reason = new Error('download failure')
  mockDownload.mockRejectedValueOnce(reason)
  await expect(saveImageToMediaLibrary({uri})).rejects.toBe(reason)
  expect(mockMove).not.toHaveBeenCalled()
  expect(mockError).not.toHaveBeenCalled()
  expect(mockDelete).not.toHaveBeenCalled()
})

test('native byte iteration and iOS share preserve encoding, UTI and custom iterator', async () => {
  const bytes = new Uint8Array([0, 1, 254, 255])
  expect(
    await saveBytesToDisk('a.bin', bytes, 'application/octet-stream'),
  ).toBe(true)
  expect(mockTrace).toEqual([
    ['temp', 'a.bin', 'AAH+/w=='],
    ['share', 'tmp', {UTI: 'application/octet-stream'}],
  ])
  mockTrace.length = 0
  bytes[Symbol.iterator] = () => new Uint8Array([65, 66]).values()
  expect(await saveBytesToDisk('a.bin', bytes, 'text/plain')).toBe(true)
  expect(mockTrace).toEqual([
    ['temp', 'a.bin', 'QUI='],
    ['share', 'tmp', {UTI: 'text/plain'}],
  ])
})

test('native byte iterator closes on an arbitrary raw coercion throw and keeps iterator receiver', async () => {
  const bytes = new Uint8Array([0])
  const raw = {
    get RE_EXN_ID() {
      throw Error('must not inspect native exception')
    },
  }
  const close = jest.fn(() => ({done: true}))
  const byte = {
    valueOf() {
      // oxlint-disable-next-line typescript/only-throw-error -- exercise native arbitrary throw identity
      throw raw
    },
  }
  Object.defineProperty(bytes, Symbol.iterator, {
    value: function (this: Uint8Array) {
      expect(this).toBe(bytes)
      return {next: () => ({done: false, value: byte}), return: close}
    },
  })
  await expect(
    saveBytesToDisk('a.bin', bytes, 'application/octet-stream'),
  ).rejects.toBe(raw)
  expect(close).toHaveBeenCalledTimes(1)
  expect(mockTrace).toEqual([])
})

test('Android writes exact base64 and treats cancellation differently from error', async () => {
  mockIos = false
  expect(await saveToDevice('a.txt', 'YQ==', 'text/plain')).toBe(true)
  expect(mockTrace).toEqual([['createFile', 'a.txt', 'text/plain']])
  expect(mockWrite.mock.calls).toEqual([['YQ==', {encoding: 'base64'}]])
  mockPick.mockRejectedValueOnce(new Error('Cancelled'))
  expect(await saveToDevice('a.txt', 'YQ==', 'text/plain')).toBe(false)
  expect(mockError).not.toHaveBeenCalled()
  const reason = {toString: () => 'foreign write failure'}
  mockWrite.mockRejectedValueOnce(reason)
  expect(await saveToDevice('a.txt', 'YQ==', 'text/plain')).toBe(false)
  expect(mockError.mock.calls).toEqual([
    ['Error occurred while saving file', {message: reason}],
  ])
  expect(mockError.mock.calls[0][1]).toEqual({message: reason})
})
