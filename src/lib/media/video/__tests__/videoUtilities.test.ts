import {VIDEO_SERVICE} from '#/lib/constants'
import {createPlaybackTelemetry} from '../playbackTelemetry'
import {isLegacyCompressedVideo, purgeCompressedVideos} from '../videoCleanup'
import {
  createTokenlessVideoServiceClient,
  createVideoEndpointUrl,
  createVideoServiceClient,
  extToMime,
  mimeToExt,
} from '../videoUtil'

const legacy = '3f2504e0-4f89-11d3-9a0c-0305e82c3301.mp4'
const nativeReason = {
  get RE_EXN_ID() {
    throw new Error('must not inspect native reason')
  },
}
const mockWarn = jest.fn<void, [string, {safeMessage: unknown}]>()
const mockExists = jest.fn<boolean, []>()
const mockList = jest.fn<unknown[], []>()
const mockDirectoryCalls: unknown[][] = []
let mockNative = true
let mockIOS = false
class MockFile {
  constructor(public name: string) {}
  delete = jest.fn<void, []>()
}
class MockDirectory {
  constructor(...parts: unknown[]) {
    mockDirectoryCalls.push(parts)
  }
  get exists() {
    return mockExists()
  }
  list() {
    return mockList()
  }
  name = legacy
}
const mockFileClass = MockFile
const mockDirectoryClass = MockDirectory
let mockCache: MockDirectory
let mockDocument: MockDirectory
const mockLexClient = jest.fn<unknown, [unknown]>()
const mockSpan = {
  end: jest.fn<void, []>(),
  setAttribute: jest.fn<void, [string, unknown]>(),
}
const mockStartSpan = jest.fn<typeof mockSpan, [unknown]>()

jest.mock('expo-file-system', () => ({
  get File() {
    return mockFileClass
  },
  get Directory() {
    return mockDirectoryClass
  },
  Paths: {
    get cache() {
      return mockCache
    },
    get document() {
      return mockDocument
    },
  },
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_IOS() {
    return mockIOS
  },
}))
jest.mock('#/logger', () => ({
  logger: {
    warn: (...args: [string, {safeMessage: unknown}]) => mockWarn(...args),
  },
}))
jest.mock('#/lib/lexClient', () => ({
  createLexClient: (options: unknown) => mockLexClient(options),
}))
jest.mock('#/logger/sentry/SentryRuntime', () => ({
  Sentry: {startInactiveSpan: (options: unknown) => mockStartSpan(options)},
}))

beforeEach(() => {
  jest.resetAllMocks()
  mockNative = true
  mockIOS = false
  mockCache = new MockDirectory()
  mockDocument = new MockDirectory()
  mockDirectoryCalls.length = 0
  mockExists.mockReturnValue(true)
  mockList.mockReturnValue([])
  mockStartSpan.mockReturnValue(mockSpan)
})
afterEach(() => {
  jest.restoreAllMocks()
})

test('video URL keeps native for-in ordering, inherited keys and getter deletion', () => {
  const proto = {inherited: 'on prototype', shadow: 'not visited'}
  const params = Object.create(proto) as Record<string, string>
  params['10'] = 'ten'
  params['2'] = 'two'
  let reads = 0
  Object.defineProperty(params, 'trigger', {
    enumerable: true,
    get() {
      reads++
      delete params.deleted
      return 'a & b'
    },
  })
  params.deleted = 'skip after getter'
  Object.defineProperty(params, 'shadow', {
    value: 'non-enumerable',
    enumerable: false,
  })
  Object.defineProperty(params, Symbol('ignored'), {
    value: 'ignored',
    enumerable: true,
  })
  const result = new URL(createVideoEndpointUrl('/xrpc/test', params))
  expect(result.origin).toBe(new URL(VIDEO_SERVICE).origin)
  expect(result.pathname).toBe('/xrpc/test')
  expect([...result.searchParams.entries()]).toEqual([
    ['2', 'two'],
    ['10', 'ten'],
    ['trigger', 'a & b'],
    ['inherited', 'on prototype'],
  ])
  expect(reads).toBe(1)
})

test('service clients return raw SDK objects with scoped auth or no auth', () => {
  const raw = {identity: Symbol('raw')}
  mockLexClient.mockReturnValue(raw)
  expect(createVideoServiceClient('synthetic-token')).toBe(raw)
  expect(createTokenlessVideoServiceClient()).toBe(raw)
  expect(mockLexClient.mock.calls).toEqual([
    [
      {
        service: VIDEO_SERVICE,
        headers: {authorization: 'Bearer synthetic-token'},
      },
    ],
    [{service: VIDEO_SERVICE}],
  ])
  const expected = new URL(VIDEO_SERVICE)
  expected.pathname = '/xrpc/status'
  expect(createVideoEndpointUrl('/xrpc/status')).toBe(expected.href)
})

test.each([
  ['video/mp4', 'mp4'],
  ['video/webm', 'webm'],
  ['video/mpeg', 'mpeg'],
  ['video/quicktime', 'mov'],
  ['image/gif', 'gif'],
] as const)('MIME and extension roundtrip %s', (mime, ext) => {
  expect(mimeToExt(mime)).toBe(ext)
  expect(extToMime(ext.toUpperCase())).toBe(mime)
})

test('unsupported MIME and extension throw original native errors', () => {
  expect(() => mimeToExt('video/unknown')).toThrow(
    'Unsupported mime type: video/unknown',
  )
  expect(() => extToMime('BAD')).toThrow('Unsupported file extension: BAD')
})

test.each([false, true])(
  'native legacy cleanup only deletes matching files (iOS %s)',
  ios => {
    mockIOS = ios
    const first = new MockFile(legacy)
    const second = new MockFile(legacy.toUpperCase())
    const wrong = new MockFile('keep.mov')
    const directory = new MockDirectory()
    mockDirectoryCalls.length = 0
    first.delete.mockImplementation(() => {
      // oxlint-disable-next-line typescript/only-throw-error -- deliberately arbitrary native filesystem failure
      throw nativeReason
    })
    mockList.mockReturnValue([directory, first, undefined, wrong, second])
    expect(isLegacyCompressedVideo(legacy)).toBe(true)
    purgeCompressedVideos()
    expect(mockDirectoryCalls).toEqual(ios ? [[mockDocument, '..', 'tmp']] : [])
    expect(first.delete).toHaveBeenCalledTimes(1)
    expect(second.delete).toHaveBeenCalledTimes(1)
    expect(wrong.delete).not.toHaveBeenCalled()
    expect(mockWarn.mock.calls[0]?.[0]).toBe(
      'Failed to delete compressed video',
    )
    expect(mockWarn.mock.calls[0]?.[1].safeMessage).toBe(nativeReason)
  },
)

test('web and missing directory never list; native list rejection identity preserved', () => {
  mockNative = false
  purgeCompressedVideos()
  expect(mockExists).not.toHaveBeenCalled()
  expect(mockList).not.toHaveBeenCalled()
  mockNative = true
  mockExists.mockReturnValueOnce(false)
  purgeCompressedVideos()
  expect(mockList).not.toHaveBeenCalled()
  mockList.mockImplementationOnce(() => {
    // oxlint-disable-next-line typescript/only-throw-error -- deliberately arbitrary native filesystem failure
    throw nativeReason
  })
  purgeCompressedVideos()
  expect(mockWarn.mock.calls[0]?.[0]).toBe('Failed to list compressed videos')
  expect(mockWarn.mock.calls[0]?.[1].safeMessage).toBe(nativeReason)
})

test('native iterator order and iterator closing on throwing file-name read', () => {
  const first = new MockFile(legacy)
  const bad = new MockFile(legacy)
  const ignored = new MockFile(legacy)
  const error = new Error('name getter')
  Object.defineProperty(bad, 'name', {
    get() {
      throw error
    },
  })
  let closed = false
  const items = [ignored]
  items[Symbol.iterator] = function* (): Generator<
    MockFile,
    undefined,
    unknown
  > {
    try {
      yield first
      yield bad
      yield ignored
      return undefined
    } finally {
      closed = true
    }
  }
  mockList.mockReturnValue(items)
  expect(() => purgeCompressedVideos()).toThrow(error)
  expect(closed).toBe(true)
  expect(first.delete).toHaveBeenCalledTimes(1)
  expect(ignored.delete).not.toHaveBeenCalled()
  expect(mockWarn).not.toHaveBeenCalled()
})

test('playback span attributes omit absent key and evaluate preloaded getter twice', () => {
  const order: string[] = []
  const telemetry = createPlaybackTelemetry({
    get surface() {
      order.push('surface')
      return 'feed' as const
    },
    get presentation() {
      order.push('presentation')
      return 'video' as const
    },
  })
  expect(order).toEqual(['surface', 'presentation'])
  telemetry.activated()
  const first = mockStartSpan.mock.calls[0]?.[0] as {
    attributes: Record<string, unknown>
  }
  expect(Object.keys(first.attributes)).toEqual(['surface', 'presentation'])
  telemetry.deactivated()
  let reads = 0
  telemetry.activated({
    get preloaded() {
      reads++
      return reads > 1
    },
  })
  const second = mockStartSpan.mock.calls[1]?.[0] as {
    attributes: Record<string, unknown>
  }
  expect(reads).toBe(2)
  expect(second.attributes).toStrictEqual({
    surface: 'feed',
    presentation: 'video',
    preloaded: true,
  })
  telemetry.deactivated()
})

test('playback timestamps, duplicate readiness, truncation and deactivation stay exact', () => {
  const now = jest.spyOn(Date, 'now').mockReturnValue(100)
  const telemetry = createPlaybackTelemetry({
    surface: 'immersiveFeed',
    presentation: 'gif',
  })
  telemetry.activated({preloaded: false})
  now.mockReturnValue(112)
  telemetry.ready()
  telemetry.ready()
  now.mockReturnValue(147)
  telemetry.playing()
  telemetry.playing()
  telemetry.error({toString: () => 'x'.repeat(300)})
  telemetry.deactivated()
  expect(mockSpan.setAttribute.mock.calls).toEqual([
    ['timeToReadyMs', 12],
    ['timeToFirstPlayMs', 47],
    ['errorMessage', 'x'.repeat(256)],
    ['outcome', 'error'],
  ])
  expect(mockSpan.end).toHaveBeenCalledTimes(1)
})
