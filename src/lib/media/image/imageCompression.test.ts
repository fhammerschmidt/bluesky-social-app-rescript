import {compressToFit} from './compressToFit'

const web = jest.requireActual<typeof import('./compressToFit')>(
  './compressToFit.web.res.js',
).compressToFit
const mockNativeCompress = jest.fn<Promise<unknown>, [string, unknown]>()
const mockMove = jest.fn<Promise<string>, [string]>()
const mockDebug = jest.fn()
jest.mock('@bsky.app/expo-bluesky-image-compressor', () => ({
  compressImage: (uri: string, options: unknown) =>
    mockNativeCompress(uri, options),
}))
jest.mock('#/lib/media/image/cache', () => ({
  moveIfNecessary: (uri: string) => mockMove(uri),
}))
jest.mock('#/logger', () => ({
  logger: {
    debug: (message: string, metrics: unknown) => mockDebug(message, metrics),
  },
}))

const source = {
  path: 'file://photo.jpg',
  width: 80,
  height: 40,
  mime: 'image/jpeg',
}
type Mode =
  | 'normal'
  | 'svg'
  | 'fallback'
  | 'shrink'
  | 'exhaust'
  | 'encodeError'
  | 'decodeError'
  | 'contextError'
type TraceEvent = {tick: number; event: string; args: unknown[]}
type HostBlob = {type: string; size: number}
const rawFailure = {reason: 'decode failed'}
const rejectRaw = () => {
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- exercise exact arbitrary JS rejection identity
  return Promise.reject(rawFailure)
}

async function runWeb(implementation: typeof web, mode: Mode) {
  let tick = 0
  let running = true
  let id = 0
  const trace: TraceEvent[] = []
  const canvases: Canvas[] = []
  const log = (event: string, ...args: unknown[]) => {
    trace.push({tick, event, args})
  }
  const pump = () => {
    tick++
    if (running && tick < 1000) queueMicrotask(pump)
  }
  class Bitmap {
    constructor(
      public width: number,
      public height: number,
    ) {
      log('bitmap', width, height)
    }
    close() {
      log('bitmap.close', this.width, this.height)
    }
  }
  class Img {
    naturalWidth = 0
    naturalHeight = 0
    set src(value: string) {
      log('image.src', value)
    }
    decode() {
      log('image.decode')
      return mode === 'decodeError' ? rejectRaw() : Promise.resolve()
    }
  }
  class Canvas {
    private w = 0
    private h = 0
    readonly id = ++id
    constructor() {
      canvases.push(this)
      log('canvas', this.id)
    }
    get width() {
      return this.w
    }
    set width(value: number) {
      this.w = value
      log('width', this.id, value)
    }
    get height() {
      return this.h
    }
    set height(value: number) {
      this.h = value
      log('height', this.id, value)
    }
    getContext(kind: string) {
      log('context', this.id, kind)
      if (mode === 'contextError') return null
      return {
        set imageSmoothingQuality(value: string) {
          log('smoothing', value)
        },
        set fillStyle(value: string) {
          log('fillStyle', value)
        },
        fillRect: (...args: number[]) => log('fillRect', this.id, ...args),
        drawImage: (src: Canvas | Bitmap | Img, ...args: number[]) =>
          log(
            'drawImage',
            this.id,
            src instanceof Canvas
              ? 'canvas'
              : src instanceof Bitmap
                ? 'bitmap'
                : 'image',
            ...args,
          ),
      }
    }
    toBlob(
      callback: (blob: HostBlob | null) => void,
      mime: string,
      quality: number,
    ) {
      log('encode', this.id, mime, quality)
      const size = Math.round(this.width * this.height * quality)
      queueMicrotask(() => {
        log('encoded', this.id, size)
        callback(mode === 'encodeError' ? null : {type: mime, size})
      })
    }
  }
  const descriptors: Array<
    [object, PropertyKey, PropertyDescriptor | undefined]
  > = []
  const override = (object: object, key: PropertyKey, value: unknown) => {
    descriptors.push([
      object,
      key,
      Object.getOwnPropertyDescriptor(object, key),
    ])
    Object.defineProperty(object, key, {
      configurable: true,
      writable: true,
      value,
    })
  }
  override(globalThis, 'HTMLCanvasElement', Canvas)
  override(globalThis, 'HTMLImageElement', Img)
  override(globalThis, 'ImageBitmap', Bitmap)
  override(globalThis, 'Image', Img)
  override(globalThis, 'document', {
    createElement: (name: string) => {
      log('createElement', name)
      return new Canvas()
    },
  })
  override(globalThis, 'fetch', (path: string) => {
    log('fetch', path)
    return Promise.resolve({
      blob: () => {
        log('blob')
        return Promise.resolve({
          type:
            mode === 'svg' || mode === 'decodeError'
              ? 'image/svg+xml'
              : 'image/jpeg',
          size: 3200,
        })
      },
    })
  })
  override(
    globalThis,
    'createImageBitmap',
    (value: Canvas | HostBlob, options?: unknown) => {
      log('decodeBitmap', value instanceof Canvas ? 'canvas' : 'blob', options)
      if (mode === 'fallback' && !(value instanceof Canvas)) return rejectRaw()
      return Promise.resolve(
        value instanceof Canvas
          ? new Bitmap(value.width, value.height)
          : new Bitmap(80, 40),
      )
    },
  )
  let urlId = 0
  override(URL, 'createObjectURL', (blob: HostBlob) => {
    const url = 'blob:mock-' + ++urlId
    log('url.create', blob.type, blob.size, url)
    return url
  })
  override(URL, 'revokeObjectURL', (url: string) => log('url.revoke', url))
  const options = {
    get maxDimension() {
      log('maxDimension')
      return mode === 'shrink' || mode === 'exhaust' ? 80 : 20
    },
    get maxSize() {
      log('maxSize')
      return mode === 'exhaust' ? 1 : mode === 'shrink' ? 260 : 200
    },
  }
  const input = Object.defineProperties(
    {...source},
    {
      path: {
        get() {
          log('source.path')
          return source.path
        },
      },
      width: {
        get() {
          log('source.width')
          return source.width
        },
      },
      height: {
        get() {
          log('source.height')
          return source.height
        },
      },
    },
  )
  queueMicrotask(pump)
  try {
    try {
      const result = await implementation(input, options)
      log('settled', result)
      return {
        trace,
        result,
        error: undefined,
        dimensions: canvases.map(c => [c.width, c.height]),
        raw: false,
      }
    } catch (error) {
      const raw = error === rawFailure
      const value =
        error instanceof Error
          ? {name: error.name, message: error.message}
          : error
      log('rejected', value)
      return {
        trace,
        result: undefined,
        error: value,
        dimensions: canvases.map(c => [c.width, c.height]),
        raw,
      }
    }
  } finally {
    running = false
    for (const [object, key, descriptor] of descriptors.reverse()) {
      if (descriptor) Object.defineProperty(object, key, descriptor)
      else Reflect.deleteProperty(object, key)
    }
  }
}

beforeEach(() => {
  jest.clearAllMocks()
  mockNativeCompress.mockResolvedValue({
    uri: 'file://compressed.jpg',
    width: 10,
    height: 20,
    size: 99,
    quality: 80,
  })
  mockMove.mockResolvedValue('file://cached.jpg')
})
test('native compression preserves eager options, logs and move order, and does not copy result before await', async () => {
  const order: string[] = []
  const input = Object.defineProperty({...source}, 'path', {
    get() {
      order.push('source.path')
      return source.path
    },
  })
  const options = {
    get maxDimension() {
      order.push('maxDimension')
      return 80
    },
    get maxSize() {
      order.push('maxSize')
      return 100
    },
  }
  mockNativeCompress.mockImplementationOnce((uri, opts) => {
    order.push('compress')
    expect(uri).toBe(source.path)
    expect(opts).toEqual({maxDimension: 80, maxBytes: 100})
    return Promise.resolve({
      uri: 'file://compressed.jpg',
      width: 10,
      height: 20,
      size: 99,
      quality: 80,
    })
  })
  mockDebug.mockImplementationOnce(() => order.push('debug'))
  mockMove.mockImplementationOnce(uri => {
    order.push('move')
    expect(uri).toBe('file://compressed.jpg')
    return Promise.resolve('file://cached.jpg')
  })
  await expect(compressToFit(input, options)).resolves.toEqual({
    path: 'file://cached.jpg',
    width: 10,
    height: 20,
    mime: 'image/jpeg',
    size: 99,
  })
  expect(order).toEqual([
    'maxDimension',
    'maxSize',
    'source.path',
    'compress',
    'debug',
    'move',
  ])
  expect(mockDebug).toHaveBeenCalledWith('Compressed image', {
    width: 10,
    height: 20,
    size: 99,
    quality: 80,
  })
})
test('native rejection identity is unchanged and no file move occurs', async () => {
  mockNativeCompress.mockRejectedValueOnce(rawFailure)
  await expect(
    compressToFit(source, {maxDimension: 80, maxSize: 100}),
  ).rejects.toBe(rawFailure)
  expect(mockDebug).not.toHaveBeenCalled()
  expect(mockMove).not.toHaveBeenCalled()
})
test.each(['normal', 'svg', 'fallback', 'shrink'] as const)(
  'web %s path returns a fitted JPEG and releases temporary resources',
  async mode => {
    const result = await runWeb(web, mode)
    expect(result.error).toBeUndefined()
    expect(result.result?.mime).toBe('image/jpeg')
    expect(result.result?.size).toBeLessThanOrEqual(
      mode === 'shrink' ? 260 : 200,
    )
    expect(result.dimensions.every(([w, h]) => w === 0 && h === 0)).toBe(true)
    expect(result.trace.filter(x => x.event === 'bitmap.close')).toHaveLength(1)
    expect(result.trace.slice(0, 3).map(x => x.event)).toEqual([
      'maxDimension',
      'maxSize',
      'source.path',
    ])
    if (mode === 'svg' || mode === 'fallback')
      expect(result.trace.filter(x => x.event === 'url.revoke')).toHaveLength(1)
    if (mode === 'shrink')
      expect(result.trace.filter(x => x.event === 'fillRect')).toHaveLength(4)
  },
)
test.each(['exhaust', 'encodeError', 'decodeError', 'contextError'] as const)(
  'web %s failure preserves cleanup and rejection',
  async mode => {
    const result = await runWeb(web, mode)
    expect(result.result).toBeUndefined()
    expect(result.error).toBeDefined()
    if (mode === 'decodeError') {
      expect(result.raw).toBe(true)
      expect(result.trace.filter(x => x.event === 'url.revoke')).toHaveLength(1)
    } else {
      expect(result.trace.filter(x => x.event === 'bitmap.close')).toHaveLength(
        1,
      )
      if (mode !== 'contextError')
        expect(result.dimensions.every(([w, h]) => w === 0 && h === 0)).toBe(
          true,
        )
    }
  },
)
