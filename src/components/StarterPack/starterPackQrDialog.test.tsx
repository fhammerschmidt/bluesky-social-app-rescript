jest.unmock('multiformats/cid')
import {type PropsWithChildren, type ReactNode, type Ref} from 'react'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {messages} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'
import {QrCodeDialog} from './QrCodeDialog'

const owner = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'owner.test',
} satisfies app.bsky.actor.defs.ProfileViewBasic
const link = 'https://bsky.app/starter-pack/owner.test/current'
const pack: app.bsky.graph.defs.StarterPackView = {
  cid: 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
  uri: `at://${owner.did}/app.bsky.graph.starterpack/current`,
  creator: owner,
  indexedAt: '2026-01-02T03:04:05.000Z',
  record: {
    $type: 'app.bsky.graph.starterpack',
    name: 'Example Pack',
    list: `at://${owner.did}/app.bsky.graph.list/list`,
    createdAt: '2026-01-02T03:04:05.000Z',
  },
}
function deferred<T>() {
  let resolve!: (value: T) => void
  let reject!: (reason: unknown) => void
  const promise = new Promise<T>((res, rej) => {
    resolve = res
    reject = rej
  })
  return {promise, resolve, reject}
}
let mockEvents: string[]
let mockWeb = false
let mockWide = false
let mockRefPresent = true
let mockCaptureAvailable: true | false | null = true
let mockCaptureDeferred: ReturnType<typeof deferred<string>>
let mockPermissionDeferred: ReturnType<typeof deferred<{granted: boolean}>>
let mockAssetDeferred: ReturnType<typeof deferred<object>>
let mockShareDeferred: ReturnType<typeof deferred<undefined>>
let mockCaptureThrow: unknown
let mockAssetThrow: unknown
let mockDeferredClose: (() => void) | undefined
let mockGetCaptureCount = 0
let mockImageOnLoad: (() => void) | undefined
let mockBlobCallback: ((blob: object) => void) | undefined
const mockImageCreated = jest.fn((_image: object) => {})

const mockCapture = jest.fn(function (this: object) {
  mockEvents.push('capture')
  // oxlint-disable-next-line typescript/only-throw-error -- test raw JS throws by identity
  if (mockCaptureThrow !== undefined) throw mockCaptureThrow
  return mockCaptureDeferred.promise
})
const mockNode = {
  get capture() {
    mockGetCaptureCount++
    return mockCaptureAvailable === true
      ? mockCapture
      : mockCaptureAvailable === null
        ? null
        : undefined
  },
}
const mockPermission = jest.fn((_writeOnly: boolean) => {
  mockEvents.push('permission')
  return mockPermissionDeferred.promise
})
const mockAsset = jest.fn((_uri: string) => {
  mockEvents.push('asset')
  // oxlint-disable-next-line typescript/only-throw-error -- retain arbitrary native JS throws by identity
  if (mockAssetThrow !== undefined) throw mockAssetThrow
  return mockAssetDeferred.promise
})
const mockShare = jest.fn((_uri: string, _options: object) => {
  mockEvents.push('share')
  return mockShareDeferred.promise
})
const mockMetric = jest.fn((_name: string, _data: object) => {
  mockEvents.push('metric')
})
const mockToast = jest.fn((_message: string, _options?: object) => {
  mockEvents.push('toast')
})
const mockLog = jest.fn((_message: string, _details: object) => {
  mockEvents.push('log')
})
const mockClose = jest.fn((callback?: () => void) => {
  mockEvents.push('close')
  mockDeferredClose = callback
})
const control = {
  close: mockClose,
  open: jest.fn(),
} as unknown as DialogControlProps
const mockLoading = jest.fn((_props: object) => {})
const mockLoaderIcon = (props: object) => {
  'use no memo'
  mockLoading(props)
  return null
}
const mockIcon = jest.fn((_props: {icon: unknown}) => {})
type ButtonProps = {
  label: string
  color: string
  size: string
  onPress: () => Promise<void>
}
const mockButton = jest.fn((_props: ButtonProps) => {})
const mockDrawImage = jest.fn((_image: object, _x: number, _y: number) => {
  mockEvents.push('draw')
})
const mockToDataURL = jest.fn((_type: string) => {
  mockEvents.push('dataURL')
  return 'data:image/png;base64,test'
})
const mockToBlob = jest.fn((cb: (blob: object) => void) => {
  mockEvents.push('toBlob')
  mockBlobCallback = cb
})
const mockSetAttribute = jest.fn((_key: string, _value: string) => {
  mockEvents.push('attribute')
})
const mockClick = jest.fn(() => {
  mockEvents.push('click')
})
const mockClipboardItem = jest.fn((_payload: object) => {
  mockEvents.push('clipboardItem')
})
const mockWrite = jest.fn((_items: object[]) => {
  mockEvents.push('write')
  return new Promise<void>(() => {})
})
const mockCanvas = {
  width: 0,
  height: 0,
  getContext: jest.fn((_type: string) => ({drawImage: mockDrawImage})),
  toDataURL: mockToDataURL,
  toBlob: mockToBlob,
}
const mockAnchor = {setAttribute: mockSetAttribute, click: mockClick}
const mockCreateElement = jest.fn((kind: string) => {
  mockEvents.push('create:' + kind)
  return kind === 'canvas' ? mockCanvas : mockAnchor
})

jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_NATIVE() {
    return !mockWeb
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({atom: String(key)})}),
  useBreakpoints: () => ({gtMobile: mockWide}),
}))
jest.mock('#/lib/media/mediaLibrary', () => ({
  requestPermissionsAsync: (writeOnly: boolean) => mockPermission(writeOnly),
  Asset: {create: (uri: string) => mockAsset(uri)},
}))
jest.mock('expo-sharing', () => ({
  shareAsync: (uri: string, options: object) => mockShare(uri, options),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/components/Toast', () => ({
  show: (message: string, options?: object) => mockToast(message, options),
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (message: string, details: object) => mockLog(message, details),
  },
}))
jest.mock('#/components/StarterPack/QrCode', () => {
  const React = jest.requireActual<typeof import('react')>('react')
  const QrCode = ({ref}: {ref: Ref<typeof mockNode | null>}) => {
    'use no memo'
    React.useImperativeHandle(mockRefPresent ? ref : null, () => mockNode)
    return null
  }
  return {QrCode, make: QrCode}
})
jest.mock('#/components/Dialog/DialogContent', () => {
  const dialog = jest.requireMock<typeof import('#/components/Dialog')>(
    '#/components/Dialog',
  )
  return {HandleView$make: dialog.Handle, CloseView$make: dialog.Close}
})
jest.mock('#/components/Dialog', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Outer = ({children}: PropsWithChildren) => {
    'use no memo'
    return <View>{children}</View>
  }
  return {Outer, ScrollableInner: Outer, Handle: () => null, Close: () => null}
})
jest.mock('#/components/Button', () => {
  const {Pressable, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: ({children, ...props}: PropsWithChildren<ButtonProps>) => {
      'use no memo'
      mockButton(props)
      return (
        <Pressable
          accessibilityRole="button"
          accessibilityLabel={props.label}
          accessibilityHint=""
          onPress={() => {
            void props.onPress()
          }}>
          {children}
        </Pressable>
      )
    },
    ButtonText: ({children}: PropsWithChildren) => {
      'use no memo'
      return <Text>{children}</Text>
    },
    ButtonIcon: (props: {icon: unknown}) => {
      'use no memo'
      mockIcon(props)
      return null
    },
  }
})
jest.mock('#/components/Loader', () => ({
  get Loader() {
    return mockLoaderIcon
  },
}))
jest.mock('#/components/icons/SvgIconArrowOutOfBox', () => ({
  ArrowOutOfBoxModified_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconChainLink', () => ({
  ChainLink_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconFloppyDisk', () => ({
  FloppyDisk_Stroke2_Corner0_Rounded: () => null,
}))

const globalKeys = ['Image', 'document', 'ClipboardItem', 'navigator'] as const
const originalDescriptors = globalKeys.map(key =>
  Object.getOwnPropertyDescriptor(globalThis, key),
)
function installBrowserGlobals() {
  class ImageMock {
    constructor() {
      mockImageCreated(this)
    }
    width = 20
    height = 30
    set onload(callback: () => void) {
      mockImageOnLoad = callback
    }
    set src(_value: string) {
      mockEvents.push('src')
    }
  }
  class ClipboardItemMock {
    constructor(payload: object) {
      mockClipboardItem(payload)
    }
  }
  Object.defineProperties(globalThis, {
    Image: {configurable: true, value: ImageMock},
    document: {configurable: true, value: {createElement: mockCreateElement}},
    ClipboardItem: {configurable: true, value: ClipboardItemMock},
    navigator: {configurable: true, value: {clipboard: {write: mockWrite}}},
  })
}
function restoreBrowserGlobals() {
  globalKeys.forEach((key, i) => {
    const descriptor = originalDescriptors[i]
    if (descriptor) Object.defineProperty(globalThis, key, descriptor)
    else Reflect.deleteProperty(globalThis, key)
  })
}
function wrap(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
function show(starterPack = pack, linkValue: string | undefined = link) {
  return render(
    wrap(
      <QrCodeDialog
        starterPack={starterPack}
        link={linkValue}
        control={control}
      />,
    ),
  )
}
function button(label: string) {
  const found = mockButton.mock.calls.findLast(([p]) => p.label === label)?.[0]
  if (!found) throw new Error('Missing button ' + label)
  return found.onPress
}
async function settle(run: () => void) {
  await act(async () => {
    run()
    await Promise.resolve()
  })
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents = []
  mockWeb = false
  mockWide = false
  mockRefPresent = true
  mockCaptureAvailable = true
  mockCaptureDeferred = deferred<string>()
  mockPermissionDeferred = deferred<{granted: boolean}>()
  mockAssetDeferred = deferred<object>()
  mockShareDeferred = deferred<undefined>()
  mockCaptureThrow = undefined
  mockAssetThrow = undefined
  mockDeferredClose = undefined
  mockGetCaptureCount = 0
  mockImageOnLoad = undefined
  mockBlobCallback = undefined
  mockCanvas.width = 0
  mockCanvas.height = 0
  i18n.loadAndActivate({locale: 'en', messages})
})
afterEach(() => restoreBrowserGlobals())

test('native save press settles before capture and permission, one raw receiver read and exact operation order', async () => {
  show()
  await expect(button('Save QR code')()).resolves.toBeUndefined()
  expect(mockEvents).toEqual(['capture'])
  expect(mockGetCaptureCount).toBe(1)
  expect(mockCapture.mock.contexts.at(-1)).toBe(mockNode)
  await settle(() => mockCaptureDeferred.resolve('/tmp/qr.png'))
  expect(mockEvents).toEqual(['capture', 'permission'])
  expect(mockPermission).toHaveBeenCalledWith(true)
  await settle(() => mockPermissionDeferred.resolve({granted: true}))
  expect(mockEvents).toEqual(['capture', 'permission', 'asset'])
  expect(mockAsset).toHaveBeenCalledWith('file:///tmp/qr.png')
  await settle(() => mockAssetDeferred.resolve({}))
  expect(mockEvents).toEqual([
    'capture',
    'permission',
    'asset',
    'metric',
    'toast',
    'close',
  ])
  expect(mockMetric).toHaveBeenCalledWith('starterPack:share', {
    starterPack: pack.uri,
    shareType: 'qrcode',
    qrShareType: 'save',
  })
  expect(mockToast).toHaveBeenLastCalledWith(
    'QR code saved to your camera roll!',
    undefined,
  )
})

test('denied permission returns without capture save, and native raw thrown/rejected values reach logger unchanged', async () => {
  let ui = show()
  void button('Save QR code')()
  await settle(() => mockCaptureDeferred.resolve('/tmp/qr.png'))
  await settle(() => mockPermissionDeferred.resolve({granted: false}))
  expect(mockEvents).toEqual(['capture', 'permission', 'toast'])
  expect(mockToast).toHaveBeenLastCalledWith(
    'You must grant access to your photo library to save a QR code',
    undefined,
  )
  expect(mockAsset).not.toHaveBeenCalled()
  ui.unmount()

  mockEvents = []
  mockCaptureDeferred = deferred<string>()
  mockPermissionDeferred = deferred<{granted: boolean}>()
  mockAssetDeferred = deferred<object>()
  const raw = {reason: 'native filesystem'}
  mockAssetThrow = raw
  ui = show()
  void button('Save QR code')()
  await settle(() => mockCaptureDeferred.resolve('/tmp/qr.png'))
  await settle(() => mockPermissionDeferred.resolve({granted: true}))
  expect(mockEvents).toEqual(['capture', 'permission', 'asset', 'toast', 'log'])
  expect(mockLog.mock.lastCall?.[1]).toEqual({error: raw})
  expect((mockLog.mock.lastCall?.[1] as {error: unknown}).error === raw).toBe(
    true,
  )
  ui.unmount()

  mockEvents = []
  mockCaptureDeferred = deferred<string>()
  mockPermissionDeferred = deferred<{granted: boolean}>()
  mockAssetDeferred = deferred<object>()
  mockAssetThrow = undefined
  ui = show()
  void button('Save QR code')()
  await settle(() => mockCaptureDeferred.resolve('/tmp/qr.png'))
  await settle(() => mockPermissionDeferred.resolve({granted: true}))
  const reason = Symbol('native rejected')
  await settle(() => mockAssetDeferred.reject(reason))
  expect(mockEvents).toEqual(['capture', 'permission', 'asset', 'toast', 'log'])
  expect(
    (mockLog.mock.lastCall?.[1] as {error: unknown}).error === reason,
  ).toBe(true)
  expect(mockToast).toHaveBeenLastCalledWith(
    'An error occurred while saving the QR code!',
    {type: 'error'},
  )
})

test('missing/null capture is skipped and actual capture synchronous failure rejects raw', async () => {
  let ui = show()
  mockCaptureAvailable = false
  await expect(button('Save QR code')()).resolves.toBeUndefined()
  expect(mockGetCaptureCount).toBe(1)
  mockCaptureAvailable = null
  await expect(button('Save QR code')()).resolves.toBeUndefined()
  expect(mockGetCaptureCount).toBe(2)
  expect(mockCapture).not.toHaveBeenCalled()
  mockCaptureAvailable = true
  const raw = {reason: 'capture threw'}
  mockCaptureThrow = raw
  await expect(button('Save QR code')()).rejects.toBe(raw)
  ui.unmount()
  mockRefPresent = false
  mockGetCaptureCount = 0
  ui = show()
  await expect(button('Save QR code')()).resolves.toBeUndefined()
  expect(mockGetCaptureCount).toBe(0)
})

test('native sharing closes first and records metric only after actual sharing settles', async () => {
  show()
  await expect(button('Copy QR code')()).resolves.toBeUndefined()
  await settle(() => mockCaptureDeferred.resolve('/tmp/qr.png'))
  expect(mockEvents).toEqual(['capture', 'close'])
  expect(mockShare).not.toHaveBeenCalled()
  mockDeferredClose?.()
  expect(mockEvents).toEqual(['capture', 'close', 'share'])
  expect(mockShare).toHaveBeenCalledWith('/tmp/qr.png', {
    mimeType: 'image/png',
    UTI: 'image/png',
  })
  await settle(() => mockShareDeferred.resolve(undefined))
  expect(mockEvents).toEqual(['capture', 'close', 'share', 'metric'])
  expect(mockMetric).toHaveBeenCalledWith('starterPack:share', {
    starterPack: pack.uri,
    shareType: 'qrcode',
    qrShareType: 'share',
  })
})

test('web save waits for image, downloads exact PNG and keeps the existing invalid-record pending behavior', async () => {
  mockWeb = true
  installBrowserGlobals()
  let ui = show()
  await expect(button('Save QR code')()).resolves.toBeUndefined()
  await settle(() => mockCaptureDeferred.resolve('data:image/png;base64,abc'))
  expect(mockEvents).toEqual(['capture', 'src'])
  // The actual handler remains busy until the canvas image load event.
  expect(mockIcon.mock.lastCall?.[0].icon === mockLoaderIcon).toBe(true)
  await settle(() => mockImageOnLoad?.())
  expect(mockCanvas.width).toBe(20)
  expect(mockCanvas.height).toBe(30)
  expect(mockDrawImage).toHaveBeenCalledWith(
    mockImageCreated.mock.lastCall?.[0],
    0,
    0,
  )
  expect(mockSetAttribute.mock.calls).toEqual([
    ['download', 'Example_Pack_Share_Card.png'],
    ['href', 'data:image/octet-stream;base64,test'],
  ])
  expect(mockEvents).toEqual([
    'capture',
    'src',
    'create:canvas',
    'draw',
    'dataURL',
    'create:a',
    'attribute',
    'attribute',
    'click',
    'metric',
    'toast',
    'close',
  ])
  expect(mockToast).toHaveBeenLastCalledWith(
    'QR code has been downloaded!',
    undefined,
  )
  expect(mockIcon.mock.lastCall?.[0].icon === mockLoaderIcon).toBe(false)
  ui.unmount()

  mockEvents = []
  mockCaptureDeferred = deferred<string>()
  ui = show({
    ...pack,
    record: {$type: 'app.bsky.graph.starterpack', name: 'Missing fields'},
  })
  void button('Save QR code')()
  await settle(() => mockCaptureDeferred.resolve('data:image/png;base64,abc'))
  expect(mockEvents).toEqual(['capture'])
  expect(mockIcon.mock.lastCall?.[0].icon === mockLoaderIcon).toBe(true)
  expect(mockClose).toHaveBeenCalledTimes(1)
})

test('web copy reports and closes before delayed blob/clipboard callback, no real clipboard write', async () => {
  mockWeb = true
  installBrowserGlobals()
  show()
  await act(async () => {
    await button('Copy QR code')()
  })
  expect(mockEvents).toEqual(['capture'])
  await settle(() => mockCaptureDeferred.resolve('data:image/png;base64,abc'))
  await settle(() => mockImageOnLoad?.())
  expect(mockEvents).toEqual([
    'capture',
    'src',
    'create:canvas',
    'draw',
    'toBlob',
    'metric',
    'toast',
    'close',
  ])
  expect(mockWrite).not.toHaveBeenCalled()
  const blob = {opaque: 'blob'}
  mockBlobCallback?.(blob)
  expect(mockEvents).toEqual([
    'capture',
    'src',
    'create:canvas',
    'draw',
    'toBlob',
    'metric',
    'toast',
    'close',
    'clipboardItem',
    'write',
  ])
  expect(mockClipboardItem).toHaveBeenCalledWith({'image/png': blob})
  expect(mockToast).toHaveBeenLastCalledWith(
    'QR code copied to your clipboard!',
    undefined,
  )
  expect(mockMetric).toHaveBeenCalledWith('starterPack:share', {
    starterPack: pack.uri,
    shareType: 'qrcode',
    qrShareType: 'copy',
  })
})

test('no share link keeps the original loading state', () => {
  show(pack, '')
  expect(mockLoading).toHaveBeenLastCalledWith({size: 'xl'})
  expect(mockButton).not.toHaveBeenCalled()
})
