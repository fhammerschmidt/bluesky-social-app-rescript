import {createElement as mockCreateElement, type ReactNode} from 'react'
import {View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {MAX_GALLERY_IMAGES} from '#/view/com/composer/state/composer'
import {ComposerPromptMediaActions} from './ComposerPromptMediaActions'

let mockNative = true
let mockScenario: string
let mockTrace: unknown[][] = []
let mockTheme = {palette: {primary_500: 'primary', contrast_300: 'secondary'}}
function deferred() {
  let resolve!: (value: unknown) => void, reject!: (reason: unknown) => void
  const promise = new Promise<unknown>((a, b) => {
    resolve = a
    reject = b
  })
  return {promise, resolve, reject}
}
let mockPhoto = deferred(),
  mockVideo = deferred(),
  mockCameraAccess = deferred(),
  mockPicker = deferred(),
  mockCamera = deferred()
const mockRaw = {
  marker: Symbol('raw'),
  get RE_EXN_ID() {
    throw Error('must not inspect native exception')
  },
}
const cancellation = new Error('CANCELLED by user')
function mockThrow(reason: unknown): never {
  // oxlint-disable-next-line typescript/only-throw-error -- exact arbitrary native error behavior
  throw reason
}
const mockRequestPhoto = () => {
  mockTrace.push(['request-photo'])
  if (mockScenario === 'photo-sync-throw') mockThrow(mockRaw)
  return mockPhoto.promise
}
const mockRequestVideo = () => {
  mockTrace.push(['request-video'])
  return mockVideo.promise
}
const mockRequestCamera = () => {
  mockTrace.push(['request-camera'])
  if (mockScenario === 'camera-permission-sync-throw') mockThrow(mockRaw)
  return mockCameraAccess.promise
}
const mockOpenPicker = (options: unknown) => {
  mockTrace.push(['picker', options])
  if (mockScenario === 'picker-sync-throw') mockThrow(mockRaw)
  return mockPicker.promise
}
const mockOpenCamera = (options: unknown) => {
  mockTrace.push(['camera', options])
  if (mockScenario === 'camera-sync-throw') mockThrow(mockRaw)
  return mockCamera.promise
}
const mockSheet = (pending: unknown) => {
  mockTrace.push(['sheet', pending === mockPicker.promise])
  if (mockScenario === 'sheet-throw') mockThrow(mockRaw)
  return pending
}
const mockOpenComposer = (options: unknown) => {
  mockTrace.push(['compose', options])
  if (mockScenario.endsWith('composer-throws')) mockThrow(mockRaw)
  return false
}
const mockShortcut = (shortcut: string) => {
  mockTrace.push(['shortcut', shortcut])
  return false
}
const mockLogger = {
  error(message: string, details: {error: unknown}) {
    mockTrace.push([
      'error',
      message,
      details.error === mockRaw
        ? 'raw-token'
        : details.error === cancellation
          ? 'cancel-token'
          : details.error,
      this === mockLogger,
    ])
  },
}
const mockAnalytics = {
  get logger() {
    mockTrace.push(['logger'])
    return mockLogger
  },
}
const mockButtons = new Map<string, ButtonProps>()
const mockIcons = jest.fn(
  (_kind: string, _props: Record<string, unknown>) => {},
)
type Interaction = {hovered: boolean; pressed: boolean; focused: boolean}
type ButtonProps = {
  onPress: (event: {stopPropagation: () => void}) => void
  label: string
  accessibilityHint: string
  variant: string
  shape: string
  children: (state: Interaction) => ReactNode
}

jest.mock('#/view/com/composer/state/composer', () => ({
  MAX_GALLERY_IMAGES: 10,
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/lib/hooks/usePermissions', () => ({
  useCameraPermission: () => ({requestCameraAccessIfNeeded: mockRequestCamera}),
  usePhotoLibraryPermission: () => ({
    requestPhotoAccessIfNeeded: mockRequestPhoto,
  }),
  useVideoLibraryPermission: () => ({
    requestVideoAccessIfNeeded: mockRequestVideo,
  }),
}))
jest.mock('#/lib/media/picker', () => ({
  openCamera: (options: unknown) => mockOpenCamera(options),
  openUnifiedPicker: (options: unknown) => mockOpenPicker(options),
}))
jest.mock('#/components/Dialog/DialogSheetWrapper', () => ({
  useSheetWrapper: () => mockSheet,
}))
jest.mock('#/components/Button', () => ({
  Button: (props: ButtonProps) => {
    mockButtons.set(props.label, props)
    return mockCreateElement(
      MockView,
      {testID: props.label},
      props.children({hovered: false, pressed: false, focused: false}),
    )
  },
}))
jest.mock('#/components/icons/SvgIconCamera', () => ({
  Camera_Stroke2_Corner0_Rounded: (props: Record<string, unknown>) => {
    mockIcons('camera', props)
    return null
  },
}))
jest.mock('#/components/icons/SvgIconImage', () => ({
  Image_Stroke2_Corner2_Rounded: (props: Record<string, unknown>) => {
    mockIcons('image', props)
    return null
  },
}))
jest.mock('react-native', () => {
  const native =
    jest.requireActual<typeof import('react-native')>('react-native')
  return Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(native),
      Keyboard: {
        enumerable: true,
        value: {
          isVisible: () => {
            mockTrace.push(['keyboard-visible'])
            return mockScenario !== 'gallery-keyboard-hidden'
          },
          dismiss: () => {
            mockTrace.push(['keyboard-dismiss'])
            if (mockScenario === 'keyboard-throw') mockThrow(mockRaw)
          },
        },
      },
    },
  )
})
const i18n = setupI18n({
  locale: 'de',
  messages: {
    de: {
      K9sUMv: 'Camera DE',
      '1dluSl': 'Camera hint DE',
      P5MuiB: 'Image DE',
      '73xhdw': 'Image hint DE',
    },
  },
})
const wrapper = ({children}: {children: ReactNode}) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
const reset = (scenario: string) => {
  mockScenario = scenario
  mockTheme = {palette: {primary_500: 'primary', contrast_300: 'secondary'}}
  mockNative = !scenario.startsWith('web')
  mockTrace = []
  mockButtons.clear()
  mockIcons.mockClear()
  mockPhoto = deferred()
  mockVideo = deferred()
  mockCameraAccess = deferred()
  mockPicker = deferred()
  mockCamera = deferred()
}
const observedAsset = (index: number, mimeType: string | null | undefined) => ({
  get mimeType() {
    mockTrace.push(['asset-mime', index])
    return mimeType
  },
  get uri() {
    mockTrace.push(['asset-uri', index])
    return 'image-' + index
  },
  get width() {
    mockTrace.push(['asset-width', index])
    return index + 10
  },
  get height() {
    mockTrace.push(['asset-height', index])
    return index + 20
  },
})
const result = (assets: unknown[], canceled: boolean) => ({
  get assets() {
    mockTrace.push(['picker-assets'])
    return assets
  },
  get canceled() {
    mockTrace.push(['picker-canceled'])
    return canceled
  },
})
const cases = [
  'web-gallery',
  'web-no-shortcut',
  'gallery-photos',
  'gallery-video-access',
  'gallery-denied',
  'gallery-canceled',
  'gallery-empty',
  'gallery-video-only',
  'gallery-keyboard-hidden',
  'photo-sync-throw',
  'photo-reject',
  'gallery-cancel-reject',
  'picker-sync-throw',
  'sheet-throw',
  'keyboard-throw',
  'gallery-composer-throws',
  'camera-success',
  'camera-denied',
  'camera-undefined-access',
  'camera-canceled',
  'camera-permission-sync-throw',
  'camera-permission-reject',
  'camera-sync-throw',
  'camera-reject',
  'camera-composer-throws',
] as const

test.each(cases)(
  'shortcut permissions, native Promise turns and raw error behavior: %s',
  async scenario => {
    const capture = async (Component: typeof ComposerPromptMediaActions) => {
      reset(scenario)
      const screen = render(
        mockCreateElement(Component, {
          onOpenComposer: mockOpenComposer,
          ...(scenario === 'web-no-shortcut'
            ? {}
            : {onShortcutPress: mockShortcut}),
        }),
        {wrapper},
      )
      expect([...mockButtons.keys()]).toEqual(
        mockNative ? ['Camera DE', 'Image DE'] : ['Image DE'],
      )
      const button = mockButtons.get(
        scenario.startsWith('camera') ? 'Camera DE' : 'Image DE',
      )
      if (!button) throw Error('missing shortcut')
      expect(button.variant).toBe('ghost')
      expect(button.shape).toBe('round')
      expect(button.accessibilityHint).toBe(
        scenario.startsWith('camera') ? 'Camera hint DE' : 'Image hint DE',
      )
      const selected = button.children({
        hovered: true,
        pressed: false,
        focused: false,
      })
      const iconReceipt = mockIcons.mock.calls.slice()
      for (const [, props] of iconReceipt)
        expect(props).toEqual({size: 'lg', style: {color: 'secondary'}})
      expect(
        typeof selected === 'object' && selected !== null && 'props' in selected
          ? (selected as {props: unknown}).props
          : selected,
      ).toEqual({size: 'lg', style: {color: 'primary'}})
      const pressed = button.onPress({
        stopPropagation: () => mockTrace.push(['stop']),
      })
      expect(pressed).toBeUndefined()
      const ticks: number[] = [mockTrace.length]
      const step = async (count: number) => {
        for (let i = 0; i < count; i++) {
          await Promise.resolve()
          ticks.push(mockTrace.length)
        }
      }
      if (scenario.startsWith('camera')) {
        if (scenario === 'camera-permission-reject')
          mockCameraAccess.reject(mockRaw)
        else if (scenario !== 'camera-permission-sync-throw')
          mockCameraAccess.resolve(
            scenario === 'camera-denied'
              ? false
              : scenario === 'camera-undefined-access'
                ? undefined
                : true,
          )
        await step(4)
        if (scenario === 'camera-reject') mockCamera.reject(mockRaw)
        else if (
          mockTrace.some(event => event[0] === 'camera') &&
          scenario !== 'camera-sync-throw'
        )
          mockCamera.resolve(
            scenario === 'camera-canceled'
              ? undefined
              : {
                  path: 'camera-path',
                  width: 101,
                  height: 202,
                  mime: 'image/jpeg',
                  size: 10,
                },
          )
      } else if (!scenario.startsWith('web')) {
        if (scenario === 'photo-reject') mockPhoto.reject(mockRaw)
        else if (scenario !== 'photo-sync-throw')
          mockPhoto.resolve(
            scenario !== 'gallery-denied' &&
              scenario !== 'gallery-video-access',
          )
        mockVideo.resolve(scenario === 'gallery-video-access')
        await step(5)
        if (scenario === 'gallery-cancel-reject')
          mockPicker.reject(cancellation)
        else if (
          mockTrace.some(event => event[0] === 'sheet') &&
          scenario !== 'sheet-throw'
        )
          mockPicker.resolve(
            result(
              scenario === 'gallery-empty'
                ? []
                : scenario === 'gallery-video-only'
                  ? [observedAsset(0, 'video/mp4')]
                  : [
                      observedAsset(0, undefined),
                      observedAsset(1, 'video/mp4'),
                      observedAsset(2, null),
                      ...Array.from({length: MAX_GALLERY_IMAGES + 2}, (_, i) =>
                        observedAsset(i + 3, 'image/jpeg'),
                      ),
                    ],
              scenario === 'gallery-canceled',
            ),
          )
      }
      await step(8)
      const trace = mockTrace.slice()
      expect(trace[0]).toEqual(['stop'])
      if (scenario !== 'web-no-shortcut')
        expect(trace[1]).toEqual([
          'shortcut',
          scenario.startsWith('camera') ? 'camera' : 'gallery',
        ])
      if (scenario === 'web-gallery' || scenario === 'web-no-shortcut')
        expect(trace.at(-1)).toEqual(['compose', {openGallery: true}])
      if (
        scenario === 'gallery-photos' ||
        scenario === 'gallery-video-access'
      ) {
        const call = trace.find(event => event[0] === 'compose')
        expect(call?.[1]).toEqual({
          imageUris: Array.from({length: MAX_GALLERY_IMAGES}, (_, i) => ({
            uri: 'image-' + (i + 3),
            width: i + 13,
            height: i + 23,
          })),
        })
        expect(trace.filter(event => event[0] === 'asset-uri')).toHaveLength(
          MAX_GALLERY_IMAGES,
        )
      }
      if (scenario === 'camera-success')
        expect(trace.at(-1)).toEqual([
          'compose',
          {imageUris: [{uri: 'camera-path', width: 101, height: 202}]},
        ])
      if (
        scenario.endsWith('throws') ||
        scenario.endsWith('sync-throw') ||
        [
          'photo-reject',
          'sheet-throw',
          'keyboard-throw',
          'camera-permission-reject',
          'camera-reject',
        ].includes(scenario)
      )
        expect(trace.at(-1)).toMatchObject([
          'error',
          expect.any(String),
          'raw-token',
          true,
        ])
      if (scenario === 'gallery-cancel-reject')
        expect(trace.some(event => event[0] === 'error')).toBe(false)
      if (
        scenario.includes('denied') ||
        scenario === 'gallery-canceled' ||
        scenario === 'gallery-empty' ||
        scenario === 'gallery-video-only' ||
        scenario === 'camera-canceled' ||
        scenario === 'camera-undefined-access'
      )
        expect(trace.some(event => event[0] === 'compose')).toBe(false)
      if (scenario === 'gallery-denied')
        expect(trace.some(event => event[0] === 'picker')).toBe(false)
      if (
        scenario === 'camera-denied' ||
        scenario === 'camera-undefined-access'
      )
        expect(trace.some(event => event[0] === 'camera')).toBe(false)
      if (scenario === 'gallery-keyboard-hidden')
        expect(trace.some(event => event[0] === 'keyboard-dismiss')).toBe(false)
      if (scenario === 'photo-sync-throw')
        expect(trace.some(event => event[0] === 'request-video')).toBe(false)
      if (scenario === 'gallery-canceled')
        expect(trace.some(event => event[0] === 'asset-mime')).toBe(false)
      expect(ticks.at(-1)).toBe(trace.length)
      screen.unmount()
    }
    await capture(ComposerPromptMediaActions)
  },
)

test('gallery handler identity stays stable across a theme-only rerender', () => {
  const capture = (Component: typeof ComposerPromptMediaActions) => {
    reset('gallery-photos')
    mockTheme = {palette: {primary_500: 'primary', contrast_300: 'secondary'}}
    const props = {
      onOpenComposer: mockOpenComposer,
      onShortcutPress: mockShortcut,
    }
    const screen = render(mockCreateElement(Component, props), {wrapper})
    const old = [
      mockButtons.get('Image DE')?.onPress,
      mockButtons.get('Camera DE')?.onPress,
    ]
    mockTheme = {
      palette: {primary_500: 'new-primary', contrast_300: 'new-secondary'},
    }
    screen.rerender(mockCreateElement(Component, props))
    const result = [
      mockButtons.get('Image DE')?.onPress === old[0],
      mockButtons.get('Camera DE')?.onPress === old[1],
    ]
    screen.unmount()
    return result
  }
  expect(capture(ComposerPromptMediaActions)).toEqual([true, false])
})
