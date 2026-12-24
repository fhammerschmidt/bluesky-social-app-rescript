import * as Web from './manip.web'

const dataUri = 'data:image/png;base64,abc'
const trace: unknown[][] = []
const qualities: number[] = []
const imageError = {error: {kind: 'raw image error'}}
let imageFailureAt = -1
let imageCount = 0
let noContext = false
let sourceWidth = 400
let sourceHeight = 200
class ImageElement {
  readonly index = imageCount++
  onload?: (value: unknown) => void
  onerror?: (value: unknown) => void
  private load?: () => void
  private error?: (value: typeof imageError) => void
  get width() {
    return sourceWidth
  }
  get height() {
    return sourceHeight
  }
  addEventListener(event: 'load' | 'error', callback: () => void) {
    trace.push(['listener', event, this.index])
    if (event === 'load') this.load = callback
    else this.error = callback
  }
  set src(uri: string) {
    trace.push(['src', this.index, uri])
    void Promise.resolve().then(() => {
      if (this.index === imageFailureAt) {
        this.onerror?.(imageError)
        this.error?.(imageError)
      } else {
        this.onload?.({kind: 'load'})
        this.load?.()
      }
    })
  }
}
class CanvasElement {
  private context = {
    drawImage: (
      img: ImageElement,
      x: number,
      y: number,
      width: number,
      height: number,
    ) => {
      trace.push(['draw', img.index, x, y, width, height])
    },
  }
  set width(value: number) {
    trace.push(['width', value])
  }
  set height(value: number) {
    trace.push(['height', value])
  }
  getContext(kind: string) {
    trace.push(['context', kind])
    return noContext ? null : this.context
  }
  toDataURL(mime: string, quality: number) {
    qualities.push(quality)
    trace.push(['encode', mime, quality])
    return 'data:image/jpeg;base64,' + 'a'.repeat(Math.round(quality * 100))
  }
}
class AnchorElement {
  href = ''
  download = ''
  style = {display: ''}
  click() {
    trace.push(['click', this.href, this.download, this.style.display])
  }
}
const body = {
  appendChild(anchor: AnchorElement) {
    trace.push(['append', anchor.href, anchor.download])
    return anchor
  },
  removeChild(anchor: AnchorElement) {
    trace.push(['remove', anchor.href, anchor.download])
    return anchor
  },
}
const mockFetch = jest.fn<Promise<unknown>, [string]>()
const mockAbort = jest.fn()
const mockRevoke = jest.fn<void, [string]>()
const mockBlob = jest.fn<void, [Uint8Array[], unknown]>()
const rawBlob = {kind: 'raw blob'}
class Reader {
  result = dataUri
  onloadend?: () => void
  readAsDataURL(blob: unknown) {
    trace.push(['read', blob])
    void Promise.resolve().then(() => this.onloadend?.())
  }
}
const originalGlobals = new Map<string, PropertyDescriptor | undefined>()
function installGlobal(name: string, value: unknown) {
  originalGlobals.set(name, Object.getOwnPropertyDescriptor(globalThis, name))
  Object.defineProperty(globalThis, name, {
    value,
    configurable: true,
    writable: true,
  })
}
beforeEach(() => {
  trace.length = 0
  qualities.length = 0
  imageFailureAt = -1
  imageCount = 0
  noContext = false
  sourceWidth = 400
  sourceHeight = 200
  mockFetch
    .mockReset()
    .mockResolvedValue({blob: () => Promise.resolve(rawBlob)})
  mockAbort.mockClear()
  mockRevoke.mockClear()
  mockBlob.mockClear()
  installGlobal('document', {
    createElement(kind: string) {
      trace.push(['create', kind])
      if (kind === 'img') return new ImageElement()
      if (kind === 'canvas') return new CanvasElement()
      if (kind === 'a') return new AnchorElement()
      throw Error('Unexpected element: ' + kind)
    },
    get body() {
      trace.push(['body'])
      return body
    },
  })
  installGlobal('FileReader', Reader)
  installGlobal(
    'AbortController',
    class {
      abort() {
        mockAbort()
      }
    },
  )
  installGlobal('fetch', mockFetch)
  installGlobal(
    'Blob',
    class {
      constructor(parts: Uint8Array[], options: unknown) {
        mockBlob(parts, options)
      }
    },
  )
  installGlobal('URL', {
    createObjectURL: (blob: unknown) => {
      trace.push(['objectURL', blob])
      return 'blob:mock'
    },
    revokeObjectURL: mockRevoke,
  })
})
afterEach(() => {
  jest.useRealTimers()
  for (const [name, descriptor] of originalGlobals) {
    if (descriptor) Object.defineProperty(globalThis, name, descriptor)
    else Reflect.deleteProperty(globalThis, name)
  }
  originalGlobals.clear()
})
const original = {
  path: dataUri,
  mime: 'image/png',
  size: 1000,
  width: 400,
  height: 200,
}

test('original below-limit result and option getter ordering preserve the caller object and unknown keys', async () => {
  const symbol = Symbol('raw')
  const image = {...original, size: 5, [symbol]: 1}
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
  expect(await Web.compressIfNeeded(image, opts)).toBe(image)
  expect(reads).toEqual(['dimension', 'size'])
  expect(trace).toEqual([])
})

test('browser resize performs the original bounded binary search, exact canvas scale and returned key order', async () => {
  const result = await Web.compressIfNeeded(original, {
    maxDimension: 100,
    maxSize: 60,
  })
  expect(qualities).toEqual([0.51, 0.76, 0.64, 0.58, 0.55, 0.57, 0.56])
  expect(result).toEqual({
    path: 'data:image/jpeg;base64,' + 'a'.repeat(56),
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
  expect(trace.filter(x => x[0] === 'draw')).toEqual(
    qualities.map((_, i) => ['draw', i + 1, 0, 0, 100, 50]),
  )
  expect(trace.filter(x => x[0] === 'width')).toEqual(
    qualities.map(() => ['width', 100]),
  )
  expect(trace.filter(x => x[0] === 'height')).toEqual(
    qualities.map(() => ['height', 50]),
  )
})

test('portrait contain scaling and original no-fit / null-context failures', async () => {
  sourceWidth = 200
  sourceHeight = 400
  const result = await Web.compressIfNeeded(original, {
    maxDimension: 100,
    maxSize: 1000 - 1,
  })
  expect(result.width).toBe(50)
  expect(result.height).toBe(100)
  expect(
    trace.filter(x => x[0] === 'draw').every(x => x[4] === 50 && x[5] === 100),
  ).toBe(true)
  await expect(
    Web.compressIfNeeded(original, {maxDimension: 100, maxSize: 1}),
  ).rejects.toThrow('Failed to compress image')
  noContext = true
  await expect(
    Web.compressIfNeeded(original, {maxDimension: 100, maxSize: 60}),
  ).rejects.toThrow('Failed to resize image')
})

test('image dimension event rejection preserves the whole event; resize listener rejects the raw error member', async () => {
  imageFailureAt = 0
  await expect(Web.getImageDim(dataUri)).rejects.toBe(imageError)
  imageCount = 0
  imageFailureAt = 1
  await expect(
    Web.compressIfNeeded(original, {maxDimension: 100, maxSize: 60}),
  ).rejects.toBe(imageError.error)
})

test('downloadAndResize fetches with exactly one argument, reads the blob, clears the default timeout before resize', async () => {
  jest.useFakeTimers()
  const result = await Web.downloadAndResize({
    uri: 'https://example.test/never-contacted.png',
    maxDimension: 100,
    maxSize: 60,
    timeout: 0,
  })
  expect(mockFetch.mock.calls).toEqual([
    ['https://example.test/never-contacted.png'],
  ])
  expect(trace[0]).toEqual(['read', rawBlob])
  expect(result.width).toBe(100)
  expect(jest.getTimerCount()).toBe(0)
  expect(mockAbort).not.toHaveBeenCalled()
})

test('failed download retains original raw rejection and pending timeout, including actual abort callback', async () => {
  jest.useFakeTimers()
  const reason = {kind: 'fetch rejected'}
  mockFetch.mockRejectedValueOnce(reason)
  await expect(
    Web.downloadAndResize({
      uri: 'https://example.test/never-contacted.png',
      maxDimension: 100,
      maxSize: 60,
      timeout: 17,
    }),
  ).rejects.toBe(reason)
  expect(jest.getTimerCount()).toBe(1)
  jest.advanceTimersByTime(16)
  expect(mockAbort).not.toHaveBeenCalled()
  jest.advanceTimersByTime(1)
  expect(mockAbort).toHaveBeenCalledTimes(1)
})

test('web save uses original CDN preset, filename and anchor append/click/remove order', async () => {
  const uri = 'https://example.test/img/feed_thumbnail/plain/image@jpeg'
  await Web.saveImageToMediaLibrary({uri})
  const download = 'https://example.test/img/download/plain/image@jpeg'
  expect(trace).toEqual([
    ['create', 'a'],
    ['body'],
    ['append', download, 'bluesky-image@jpeg.jpg'],
    ['click', download, 'bluesky-image@jpeg.jpg', 'none'],
    ['body'],
    ['remove', download, 'bluesky-image@jpeg.jpg'],
  ])
})

test('byte download passes original typed-array identity to Blob and revokes its exact URL after Firefox delay', async () => {
  jest.useFakeTimers()
  const bytes = Uint8Array.from([1, 2, 255])
  expect(
    await Web.saveBytesToDisk('a.bin', bytes, 'application/octet-stream'),
  ).toBe(true)
  expect(mockBlob.mock.calls[0]?.[0][0]).toBe(bytes)
  expect(mockBlob.mock.calls[0]?.[1]).toEqual({
    type: 'application/octet-stream',
  })
  expect(trace.filter(x => x[0] === 'click')).toEqual([
    ['click', 'blob:mock', 'a.bin', 'none'],
  ])
  jest.advanceTimersByTime(99)
  expect(mockRevoke).not.toHaveBeenCalled()
  jest.advanceTimersByTime(1)
  expect(mockRevoke).toHaveBeenCalledWith('blob:mock')
})

test('unsupported share rejects a native Error, and browser deletion remains a no-op', async () => {
  await expect(Web.shareImageModal({uri: dataUri})).rejects.toThrow('TODO')
  expect(Web.safeDelete()).toBeUndefined()
  expect(trace).toEqual([])
})
