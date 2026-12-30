import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {UserBanner} from './UserBanner'

type P = Record<string, unknown>
type ItemProps = PropsWithChildren<{
  testID: string
  label: string
  onPress: () => unknown
}>
let mockNative = true
let mockAndroid = false
const mockImage = jest.fn((_p: P) => {})
const mockTrigger = jest.fn((_p: P) => {})
const mockStopper = jest.fn((_p: P) => {})
const mockEdit = jest.fn((_p: P) => {})
const mockItem = jest.fn((_p: ItemProps) => {})
const mockPressable = jest.fn((_p: P) => {})
const mockTrace: unknown[][] = []
const mockControl = {open: jest.fn(() => mockTrace.push(['openEditor']))}
const mockTheme = {
  atoms: {
    bg_contrast_25: {backgroundColor: 'gray'},
    border_contrast_low: {borderColor: 'low'},
    text: {color: 'text'},
  },
}
const mockSource = {
  path: 'file://source',
  mime: 'image/jpeg',
  width: 300,
  height: 100,
  size: 45,
}
const mockCropped = {...mockSource, path: 'file://crop'}
const mockCompressed = {...mockSource, path: 'file://compressed'}
const mockComposerImage = {alt: '', source: {...mockSource, id: 'image'}}
const mockCameraPermission = jest.fn(() => Promise.resolve(true))
const mockPhotoPermission = jest.fn(() => Promise.resolve(true))
const mockCamera = jest.fn((_opts: unknown) =>
  Promise.resolve<P | null>(mockSource),
)
const mockPicker = jest.fn((..._args: unknown[]) =>
  Promise.resolve<P[]>([mockSource]),
)
const mockCrop = jest.fn((_opts: unknown) => {
  mockTrace.push(['crop'])
  return Promise.resolve<P>(mockCropped)
})
const mockCompress = jest.fn((_img: unknown, _size: unknown) => {
  mockTrace.push(['compress'])
  return Promise.resolve(mockCompressed)
})
const mockCompressImage = jest.fn((_img: unknown, _size: unknown) => {
  mockTrace.push(['compressImage'])
  return Promise.resolve(mockCompressed)
})
const mockCreateComposer = jest.fn((_img: unknown) => {
  mockTrace.push(['create'])
  return Promise.resolve(mockComposerImage)
})
const mockSheet = jest.fn((p: Promise<unknown>) => {
  mockTrace.push(['sheet'])
  return p
})
const mockLog = jest.fn((_m: string, _p: unknown) => {})
const mockCancelled = {cancelled: true}
const mockSizeConfig = {maxDimension: 2048, maxSize: 1000000}
const mockTriggerPress = jest.fn()
const mockTriggerProps = {
  testID: 'shadow',
  onPress: mockTriggerPress,
  custom: 'forwarded',
}

jest.mock('react-native', () => {
  const actual = jest.requireActual<Record<string, unknown>>('react-native')
  const descriptors = Object.getOwnPropertyDescriptors(actual)
  delete descriptors.Pressable
  return Object.defineProperties(
    {},
    {
      ...descriptors,
      Pressable: {
        enumerable: true,
        value: (p: PropsWithChildren<P>) => {
          'use no memo'
          mockPressable(p)
          return (
            <MockView
              testID={typeof p.testID === 'string' ? p.testID : undefined}>
              {p.children}
            </MockView>
          )
        },
      },
    },
  )
})
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_ANDROID() {
    return mockAndroid
  },
}))
jest.mock('#/alf', () => ({
  atoms: {border: {borderWidth: 1}},
  tokens: {color: {temp_purple: 'purple'}},
  useTheme: () => mockTheme,
}))
jest.mock('#/lib/constants', () => ({
  get IMAGE_SIZE_CONFIG_2K_1MB() {
    return mockSizeConfig
  },
}))
jest.mock('#/lib/hooks/usePermissions', () => ({
  useCameraPermission: () => ({
    requestCameraAccessIfNeeded: mockCameraPermission,
  }),
  usePhotoLibraryPermission: () => ({
    requestPhotoAccessIfNeeded: mockPhotoPermission,
  }),
}))
jest.mock('#/lib/media/picker', () => ({
  openCamera: (p: unknown) => mockCamera(p),
  openPicker: (...args: unknown[]) => mockPicker(...args),
  openCropper: (p: unknown) => mockCrop(p),
}))
jest.mock('#/lib/media/manip', () => ({
  compressIfNeeded: (p: unknown, c: unknown) => mockCompress(p, c),
}))
jest.mock('#/state/ComposerImageState', () => ({
  createComposerImage: (p: unknown) => mockCreateComposer(p),
  compressImage: (p: unknown, c: unknown) => mockCompressImage(p, c),
}))
jest.mock('#/lib/media/image/compress', () => ({
  compressImage: (p: unknown, c: unknown) => mockCompressImage(p, c),
}))
jest.mock('#/lib/strings/errors', () => ({
  isCancelledError: (p: unknown) => p === mockCancelled,
}))
jest.mock('#/logger', () => ({
  logger: {error: (m: string, p: unknown) => mockLog(m, p)},
}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/components/Dialog/DialogSheetWrapper', () => ({
  useSheetWrapper: () => mockSheet,
}))
jest.mock('#/view/com/composer/photos/EditImageDialog', () => ({
  EditImageDialog: (p: P) => {
    'use no memo'
    mockEdit(p)
    return null
  },
}))
jest.mock('#/view/com/util/EventStopper', () => ({
  EventStopper: (p: PropsWithChildren<P>) => {
    'use no memo'
    mockStopper(p)
    return <MockView>{p.children}</MockView>
  },
}))
jest.mock('expo-image', () => ({
  Image: (p: P) => {
    'use no memo'
    mockImage(p)
    return (
      <MockText>{typeof p.testID === 'string' ? p.testID : 'photo'}</MockText>
    )
  },
}))
jest.mock('#/components/Menu', () => ({
  Root: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Trigger: (p: {label: string; children: (p: P) => React.ReactNode}) => {
    'use no memo'
    mockTrigger(p)
    return <MockView>{p.children({props: mockTriggerProps})}</MockView>
  },
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Group: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Divider: () => <MockText>divider</MockText>,
  Item: (p: ItemProps) => {
    'use no memo'
    mockItem(p)
    return <MockView testID={p.testID}>{p.children}</MockView>
  },
  ItemText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  ItemIcon: () => null,
}))
jest.mock('#/components/icons/SvgIconCamera', () => ({
  Camera_Filled_Stroke2_Corner0_Rounded: () => null,
  Camera_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconStreamingLive', () => ({
  StreamingLive_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTrash', () => ({
  Trash_Stroke2_Corner0_Rounded: () => null,
}))

const latest = (f: jest.Mock<void, [P]>) => f.mock.calls.at(-1)![0]
const item = (id: string) =>
  mockItem.mock.calls.map(x => x[0]).findLast(x => x.testID === id)!
const wrap = (children: React.ReactElement) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
const banner = 'https://banner.invalid'
function reset() {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockNative = true
  mockAndroid = false
  mockCameraPermission.mockResolvedValue(true)
  mockPhotoPermission.mockResolvedValue(true)
  mockCamera.mockResolvedValue(mockSource)
  mockPicker.mockResolvedValue([mockSource])
  mockCrop.mockImplementation(() => {
    mockTrace.push(['crop'])
    return Promise.resolve(mockCropped)
  })
  i18n.loadAndActivate({locale: 'en', messages: en})
}

describe.each([['port', UserBanner]] as const)(
  'profile banner %s',
  (_name, Component) => {
    beforeEach(reset)
    test('read-only moderation and Android fallback, no picker menu', async () => {
      const moderation = {blur: true} as React.ComponentProps<
        typeof Component
      >['moderation']
      const tree = await renderAsync(
        wrap(<Component banner={banner} moderation={moderation} />),
      )
      expect(latest(mockImage)).toMatchObject({
        source: {uri: banner},
        contentFit: 'cover',
        blurRadius: 100,
        accessible: true,
        accessibilityIgnoresInvertColors: true,
        useAppleWebpCodec: true,
      })
      expect(mockTrigger).not.toHaveBeenCalled()
      expect(mockEdit).not.toHaveBeenCalled()
      await tree.unmountAsync()
      mockAndroid = true
      mockImage.mockClear()
      const android = await renderAsync(
        wrap(
          <Component banner={banner} moderation={moderation} type="labeler" />,
        ),
      )
      expect(mockImage).not.toHaveBeenCalled()
      expect(JSON.stringify(android.toJSON())).toContain('purple')
      await android.unmountAsync()
      const normal = await renderAsync(
        wrap(
          <Component
            banner={banner}
            moderation={{blur: false} as typeof moderation}
          />,
        ),
      )
      expect(latest(mockImage).blurRadius).toBe(0)
      await normal.unmountAsync()
    })
    test('native editing: raw trigger spread, camera, crop, cancellation and callback return', async () => {
      let resolveSelection!: () => void
      const callbackResult = new Promise<void>(resolve => {
        resolveSelection = resolve
      })
      const select = jest.fn((_p: unknown) => callbackResult)
      const tree = await renderAsync(
        // oxlint-disable-next-line typescript/no-misused-promises -- Deliberate thenable return: original does not assimilate the callback result.
        wrap(<Component banner={banner} onSelectNewBanner={select} />),
      )
      expect(latest(mockPressable)).toMatchObject({
        testID: 'changeBannerBtn',
        custom: 'forwarded',
      })
      expect(latest(mockPressable).onPress === mockTriggerPress).toBe(true)
      expect(Array.isArray(latest(mockPressable).children)).toBe(true)
      expect(latest(mockStopper).onKeyDown).toBe(true)
      expect(latest(mockTrigger).label).toBe('Edit avatar')
      expect(latest(mockImage)).toMatchObject({
        testID: 'userBannerImage',
        source: {uri: banner},
      })
      expect(item('changeBannerCameraBtn').label).toBe('Upload from Camera')
      expect(await item('changeBannerCameraBtn').onPress()).toBeUndefined()
      expect(mockCamera).toHaveBeenCalledWith({aspect: [3, 1]})
      expect(mockCompress).toHaveBeenCalledWith(mockSource, mockSizeConfig)
      expect(select.mock.lastCall![0] === mockCompressed).toBe(true)
      expect(await item('changeBannerLibraryBtn').onPress()).toBeUndefined()
      expect(mockPicker).toHaveBeenCalledWith()
      expect(mockCrop).toHaveBeenCalledWith({
        imageUri: mockSource.path,
        aspectRatio: 3,
      })
      expect(mockCompress).toHaveBeenLastCalledWith(mockCropped, mockSizeConfig)
      expect(select.mock.lastCall![0] === mockCompressed).toBe(true)
      expect(latest(mockEdit)).toMatchObject({image: undefined, aspectRatio: 3})
      expect(item('changeBannerRemoveBtn').onPress()).toBeUndefined()
      expect(select).toHaveBeenLastCalledWith(null)
      expect(
        await (latest(mockEdit).onChange as (x: unknown) => Promise<unknown>)(
          mockComposerImage,
        ),
      ).toBeUndefined()
      expect(mockCompressImage).toHaveBeenCalledWith(
        mockComposerImage,
        mockSizeConfig,
      )
      resolveSelection()
      const selections = select.mock.calls.length
      mockCamera.mockResolvedValueOnce(null)
      await item('changeBannerCameraBtn').onPress()
      mockPicker.mockResolvedValueOnce([])
      await item('changeBannerLibraryBtn').onPress()
      expect(select).toHaveBeenCalledTimes(selections)
      const rejection = {reason: 'crop failed'}
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Deliberate raw native rejection control.
      mockCrop.mockRejectedValueOnce(rejection)
      await item('changeBannerLibraryBtn').onPress()
      expect(mockLog).toHaveBeenCalledWith('Failed to crop banner', {
        error: rejection,
      })
      expect(mockLog.mock.lastCall![1]).toMatchObject({error: rejection})
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Deliberate native cancellation identity control.
      mockCrop.mockRejectedValueOnce(mockCancelled)
      await item('changeBannerLibraryBtn').onPress()
      expect(mockLog).toHaveBeenCalledTimes(1)
      const outside = {reason: 'permission/picker rejected'}
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Picker rejection is outside the crop catch.
      mockPicker.mockRejectedValueOnce(outside)
      await expect(item('changeBannerLibraryBtn').onPress()).rejects.toBe(
        outside,
      )
      expect(mockLog).toHaveBeenCalledTimes(1)
      mockCameraPermission.mockResolvedValueOnce(false)
      mockCamera.mockClear()
      await item('changeBannerCameraBtn').onPress()
      expect(mockCamera).not.toHaveBeenCalled()
      mockPhotoPermission.mockResolvedValueOnce(false)
      mockPicker.mockClear()
      await item('changeBannerLibraryBtn').onPress()
      expect(mockPicker).not.toHaveBeenCalled()
      await tree.unmountAsync()
    })
    test('web editing: absent banner, files label, exact selected editor object, locale', async () => {
      mockNative = false
      const select = jest.fn()
      const tree = await renderAsync(
        wrap(<Component onSelectNewBanner={select} />),
      )
      expect(tree.getByTestId('userBannerFallback')).toBeTruthy()
      expect(tree.queryByTestId('changeBannerCameraBtn')).toBeNull()
      expect(tree.queryByTestId('changeBannerRemoveBtn')).toBeNull()
      expect(tree.getByText('Upload from Files')).toBeTruthy()
      expect(item('changeBannerLibraryBtn').label).toBe('Upload from Library')
      await act(async () => {
        await item('changeBannerLibraryBtn').onPress()
      })
      expect(mockTrace).toEqual([['sheet'], ['create'], ['openEditor']])
      expect(mockCreateComposer).toHaveBeenCalledWith(mockSource)
      expect(latest(mockEdit).image === mockComposerImage).toBe(true)
      expect(mockCrop).not.toHaveBeenCalled()
      expect(select).not.toHaveBeenCalled()
      await act(async () => {
        i18n.loadAndActivate({locale: 'de', messages: de})
        await Promise.resolve()
      })
      expect(tree.queryByText('Upload from Files')).toBeNull()
      await tree.unmountAsync()
    })
  },
)
