import {
  blobToDataUri,
  convertCdnPreset,
  extractDataUriMime,
  getDataUriSize,
  getResizedDimensions,
  type ImgproxyPreset,
  isUriImage,
} from './mediaUtil'

const originalGlobal = Object.getOwnPropertyDescriptor(globalThis, 'FileReader')
let mockReader: MockReader
let reads = 0
let readError: unknown = undefined
const trace: string[] = []
class MockReader {
  value: string | ArrayBuffer | null = null
  loadEnd?: () => void
  error?: (reason: unknown) => void
  constructor() {
    // oxlint-disable-next-line typescript/no-this-alias -- retain the native reader instance to simulate its events
    mockReader = this
    trace.push('new')
  }
  get result() {
    reads++
    return this.value
  }
  set onloadend(value: () => void) {
    trace.push('onloadend')
    this.loadEnd = value
  }
  set onerror(value: (reason: unknown) => void) {
    trace.push('onerror')
    this.error = value
  }
  readAsDataURL(blob: Blob) {
    trace.push('read')
    mockRead(blob)
    if (readError !== undefined) {
      // oxlint-disable-next-line typescript/only-throw-error -- exercise arbitrary native rejection
      throw readError
    }
  }
}
const mockRead = jest.fn<void, [Blob]>()
beforeEach(() => {
  Object.defineProperty(globalThis, 'FileReader', {
    configurable: true,
    writable: true,
    value: MockReader,
  })
  trace.length = 0
  reads = 0
  readError = undefined
  mockRead.mockClear()
})
afterEach(() => {
  if (originalGlobal)
    Object.defineProperty(globalThis, 'FileReader', originalGlobal)
  else Reflect.deleteProperty(globalThis, 'FileReader')
})

test('native substring and data URI sizes preserve malformed inputs, UTF-16 code units and rounding', () => {
  const pieces = [
    '',
    ':',
    ';',
    ':;',
    ';:',
    'data:',
    'image/jpeg',
    '🚀',
    '\r\n',
    'blob:',
    'base64,',
    'Ω',
  ]
  for (const a of pieces)
    for (const b of pieces)
      for (const c of pieces) {
        const uri = a + b + c
        expect(extractDataUriMime(uri)).toEqual(
          uri.substring(uri.indexOf(':') + 1, uri.indexOf(';')),
        )
        expect(getDataUriSize(uri)).toEqual(Math.round((uri.length * 3) / 4))
      }
})

test('CDN replacement retains original case-sensitive first match and image recognition', () => {
  const presets: ImgproxyPreset[] = [
    'default',
    'avatar_thumbnail',
    'avatar',
    'banner',
    'feed_fullsize',
    'feed_thumbnail',
    'download',
  ]
  const paths = [
    'https://cdn.bsky.app/img/avatar/plain/did:foo',
    '/img/feed_thumbnail/a/img/banner/b',
    '/img/unknown/a',
    '/img/AVATAR/a',
    '/img/avatar',
    '?q=/img/default/x',
    'invalid',
    'https://cdn.test/photo.jpg?x=1',
    'https://cdn.test/IMG.JPG',
    'x.webp\nfoo',
    'x.gif',
    'x.jpeg',
    'x.png?a=b',
  ]
  for (const uri of paths)
    for (const preset of presets) {
      expect(convertCdnPreset(uri, preset)).toBe(
        uri.replace(
          /(\/img\/)(default|avatar_thumbnail|avatar|banner|feed_fullsize|feed_thumbnail|download)(\/)/,
          `$1${preset}$3`,
        ),
      )
      expect(isUriImage(uri)).toBe(/\.(jpg|jpeg|png|webp).*$/.test(uri))
    }
})

test('dimensions maintain original object identity and numeric semantics including signed zero and nonfinite values', () => {
  const marker = Symbol('extra')
  const original = {width: 10, height: 20, [marker]: 'kept'}
  expect(getResizedDimensions(original, 20)).toBe(original)
  const values = [
    -20,
    -0,
    0,
    1.3,
    20,
    1920,
    3840,
    2 ** 40,
    NaN,
    Infinity,
    -Infinity,
  ]
  for (const width of values)
    for (const height of values)
      for (const cap of [0, 20, 1000, 1920, NaN, Infinity]) {
        const dims = {width, height, [marker]: 'raw'}
        const resized = getResizedDimensions(dims, cap)
        if (width <= cap && height <= cap) {
          expect(resized).toBe(dims)
        } else {
          const ratio = Math.min(cap / width, cap / height)
          expect(Object.is(resized.width, Math.round(width * ratio))).toBe(true)
          expect(Object.is(resized.height, Math.round(height * ratio))).toBe(
            true,
          )
          expect(Object.keys(resized)).toEqual(['width', 'height'])
        }
      }
})

test('FileReader installs handlers before native read, preserves input and resolves exact string', async () => {
  const input = new Blob(['synthetic'])
  const run = blobToDataUri(input)
  expect(trace).toEqual(['new', 'onloadend', 'onerror', 'read'])
  expect(mockRead).toHaveBeenCalledWith(input)
  mockReader.value = 'data:image/png;base64,abc'
  mockReader.loadEnd?.()
  expect(await run).toBe(mockReader.value)
  expect(reads).toBe(2)
})

test.each([null, new ArrayBuffer(8)])(
  'non-string FileReader result rejects native Error',
  async value => {
    const run = blobToDataUri(new Blob())
    mockReader.value = value
    mockReader.loadEnd?.()
    await expect(run).rejects.toThrow('Failed to read blob')
    expect(reads).toBe(1)
  },
)

test('native FileReader error event and arbitrary synchronous read throw preserve raw identity', async () => {
  const event = {
    get RE_EXN_ID() {
      throw new Error('do not inspect native reason')
    },
  }
  const run = blobToDataUri(new Blob())
  mockReader.error?.(event)
  await expect(run).rejects.toBe(event)
  const raw = Symbol('read error')
  readError = raw
  await expect(blobToDataUri(new Blob())).rejects.toBe(raw)
})
