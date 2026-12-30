import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {EditableUserAvatar, PreviewableUserAvatar} from './UserAvatar'

type P = Record<string, unknown>
type ItemProps = PropsWithChildren<{
  testID: string
  label: string
  onPress: () => unknown
}>
let mockNative = true
let mockWebTouch = false
let mockStatus: {isActive: boolean; embed?: unknown} = {isActive: false}
const mockImage = jest.fn((_p: P) => {})
const mockTrigger = jest.fn((_p: P) => {})
const mockEdit = jest.fn((_p: P) => {})
const mockItem = jest.fn((_p: ItemProps) => {})
const mockPressable = jest.fn((_p: P) => {})
const mockHover = jest.fn((_p: P) => {})
const mockLink = jest.fn((_p: P) => {})
const mockButton = jest.fn((_p: P) => {})
const mockDialog = jest.fn((_p: P) => {})
const mockTrace: unknown[][] = []
const mockControl = {open: jest.fn(() => mockTrace.push(['open']))}
const mockTheme = {
  atoms: {
    bg_contrast_25: {backgroundColor: 'gray'},
    border_contrast_low: {borderColor: 'low'},
    text: {color: 'text'},
  },
  palette: {
    contrast_25: 'gray',
    negative_500: 'red',
    pink: 'pink',
    white: 'white',
  },
}
const mockSource = {
  path: 'file://source',
  mime: 'image/jpeg',
  width: 100,
  height: 100,
  size: 45,
}
const mockCropImage = {...mockSource, path: 'file://crop'}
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
  return Promise.resolve<P>(mockCropImage)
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
const mockProfile = {
  did: 'did:plc:a',
  handle: 'alice.test',
  displayName: 'Alice',
  avatar: 'https://example.invalid/avatar',
  associated: {labeler: true},
}
const mockQuery = {}
const mockMetric = jest.fn((name: string, p: unknown) =>
  mockTrace.push(['metric', name, p]),
)
const mockAx = {metric: mockMetric}
const mockCache = jest.fn((q: unknown, p: unknown) =>
  mockTrace.push(['cache', q, p]),
)
const mockLinkTo = jest.fn((_p: unknown) => '/profile/alice.test')
const mockStatusHook = jest.fn((_p: unknown) => mockStatus)
const mockTap = jest.fn(() => mockTrace.push(['tap']))

jest.mock('react-native', () => {
  const actual = jest.requireActual<Record<string, unknown>>('react-native')
  const d = Object.getOwnPropertyDescriptors(actual)
  delete d.Pressable
  return Object.defineProperties(
    {},
    {
      ...d,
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
jest.mock('react-native-svg', () => ({
  __esModule: true,
  default: () => {
    'use no memo'
    return <MockText>fallback svg</MockText>
  },
  Circle: () => null,
  Path: () => null,
  Rect: () => null,
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_WEB() {
    return !mockNative
  },
  get IS_WEB_TOUCH_DEVICE() {
    return mockWebTouch
  },
  IS_ANDROID: false,
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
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
jest.mock('expo-image', () => ({
  Image: (p: P) => {
    'use no memo'
    mockImage(p)
    return <MockText>photo</MockText>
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
  Divider: () => null,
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
jest.mock('#/components/MediaInsetBorder', () => ({
  MediaInsetBorder: () => null,
}))
jest.mock('#/lib/media/mediaUtil', () => ({
  convertCdnPreset: (uri: string) => uri,
}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => ({tap: mockTap})}))
jest.mock('#/lib/routes/links', () => ({
  makeProfileLink: (p: unknown) => mockLinkTo(p),
}))
jest.mock('#/lib/strings/displayNames', () => ({
  sanitizeDisplayName: (name: string) => name,
}))
jest.mock('#/lib/strings/handles', () => ({
  sanitizeHandle: (handle: string) => handle,
}))
jest.mock('#/state/queries/unstableProfileCache', () => ({
  unstableCacheProfileView: (q: unknown, p: unknown) => mockCache(q, p),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockQuery}))
jest.mock('#/features/liveNow', () => ({
  useActorStatus: (p: unknown) => mockStatusHook(p),
}))
jest.mock('#/features/liveNow/liveNowState', () => ({
  useActorStatus: (p: unknown) => mockStatusHook(p),
}))
jest.mock('#/features/liveNow/components/LiveStatusDialog', () => {
  const C = (p: P) => {
    'use no memo'
    mockDialog(p)
    return null
  }
  return {LiveStatusDialog: C, make: C}
})
jest.mock('#/features/liveNow/components/LiveIndicator', () => {
  const C = () => {
    'use no memo'
    return <MockText>live</MockText>
  }
  return {LiveIndicator: C, make: C}
})
jest.mock('#/components/ProfileHoverCard', () => ({
  ProfileHoverCard: (p: PropsWithChildren<P>) => {
    'use no memo'
    mockHover(p)
    return <MockView>{p.children}</MockView>
  },
}))
jest.mock('#/components/Link', () => ({
  Link: (p: PropsWithChildren<P>) => {
    'use no memo'
    mockLink(p)
    return <MockView>{p.children}</MockView>
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (p: PropsWithChildren<P>) => {
    'use no memo'
    mockButton(p)
    return <MockView>{p.children}</MockView>
  },
}))

const latest = (f: jest.Mock<void, [P]>) => f.mock.calls.at(-1)![0]
const item = (id: string) =>
  mockItem.mock.calls.map(x => x[0]).findLast(x => x.testID === id)!
const wrap = (children: React.ReactElement) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
function reset() {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockNative = true
  mockWebTouch = false
  mockStatus = {isActive: false}
  mockCameraPermission.mockResolvedValue(true)
  mockPhotoPermission.mockResolvedValue(true)
  mockCamera.mockResolvedValue(mockSource)
  mockPicker.mockResolvedValue([mockSource])
  mockCrop.mockImplementation(() => {
    mockTrace.push(['crop'])
    return Promise.resolve(mockCropImage)
  })
  i18n.loadAndActivate({locale: 'en', messages: en})
}

describe.each([['port', EditableUserAvatar, PreviewableUserAvatar]] as const)(
  'avatar interactive %s',
  (_name, Editable, Preview) => {
    beforeEach(reset)
    test('editable native preserves crop shape, raw trigger props, ignored thenable and cancellation', async () => {
      let resolveSelection!: () => void
      const callbackResult = new Promise<void>(resolve => {
        resolveSelection = resolve
      })
      const select = jest.fn((_p: unknown) => callbackResult)
      // oxlint-disable-next-line typescript/no-misused-promises -- Deliberate ignored callback thenable control.
      const callback: (img: unknown) => void = select
      const tree = await renderAsync(
        wrap(
          <Editable
            type="user"
            size={48}
            avatar={mockProfile.avatar}
            onSelectNewAvatar={callback}
          />,
        ),
      )
      expect(latest(mockPressable)).toMatchObject({
        testID: 'changeAvatarBtn',
        custom: 'forwarded',
      })
      expect(latest(mockPressable).onPress === mockTriggerPress).toBe(true)
      expect(Array.isArray(latest(mockPressable).children)).toBe(true)
      expect(latest(mockImage)).toMatchObject({
        testID: 'userAvatarImage',
        style: {width: 48, height: 48, borderRadius: 24},
        source: {uri: mockProfile.avatar},
        accessibilityRole: 'image',
      })
      expect(await item('changeAvatarCameraBtn').onPress()).toBeUndefined()
      expect(mockCamera).toHaveBeenCalledWith({aspect: [1, 1]})
      expect(mockCompress).toHaveBeenCalledWith(mockSource, mockSizeConfig)
      expect(await item('changeAvatarLibraryBtn').onPress()).toBeUndefined()
      expect(mockPicker).toHaveBeenCalledWith({aspect: [1, 1]})
      expect(mockCrop).toHaveBeenCalledWith({
        imageUri: mockSource.path,
        shape: 'circle',
        aspectRatio: 1,
      })
      expect(select.mock.lastCall![0] === mockCompressed).toBe(true)
      expect(latest(mockEdit)).toMatchObject({
        image: undefined,
        aspectRatio: 1,
        circularCrop: true,
      })
      expect(item('changeAvatarRemoveBtn').onPress()).toBeUndefined()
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
      const rejection = {reason: 'crop failed'}
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Deliberate raw native rejection control.
      mockCrop.mockRejectedValueOnce(rejection)
      await item('changeAvatarLibraryBtn').onPress()
      expect(mockLog).toHaveBeenCalledWith('Failed to crop avatar', {
        error: rejection,
      })
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Native cancellation identity control.
      mockCrop.mockRejectedValueOnce(mockCancelled)
      await item('changeAvatarLibraryBtn').onPress()
      expect(mockLog).toHaveBeenCalledTimes(1)
      await tree.unmountAsync()
      const square = await renderAsync(
        wrap(
          <Editable
            type="algo"
            size={24}
            avatar={mockProfile.avatar}
            onSelectNewAvatar={() => {}}
          />,
        ),
      )
      expect(latest(mockImage).style).toEqual({
        width: 24,
        height: 24,
        borderRadius: 3,
      })
      await item('changeAvatarLibraryBtn').onPress()
      expect(mockCrop).toHaveBeenLastCalledWith({
        imageUri: mockSource.path,
        shape: 'rectangle',
        aspectRatio: 1,
      })
      expect(latest(mockEdit).circularCrop).toBe(false)
      await square.unmountAsync()
    })
    test('editable web uses files/editor, no absent avatar remove or camera menu', async () => {
      mockNative = false
      const select = jest.fn()
      const tree = await renderAsync(
        wrap(<Editable type="list" size={48} onSelectNewAvatar={select} />),
      )
      expect(tree.getByText('fallback svg')).toBeTruthy()
      expect(tree.queryByTestId('changeAvatarCameraBtn')).toBeNull()
      expect(tree.queryByTestId('changeAvatarRemoveBtn')).toBeNull()
      expect(tree.getByText('Upload from Files')).toBeTruthy()
      await act(async () => {
        await item('changeAvatarLibraryBtn').onPress()
      })
      expect(mockTrace).toEqual([['sheet'], ['create'], ['open']])
      expect(latest(mockEdit).image === mockComposerImage).toBe(true)
      expect(latest(mockEdit).circularCrop).toBe(false)
      expect(mockCrop).not.toHaveBeenCalled()
      expect(select).not.toHaveBeenCalled()
      await act(async () => {
        i18n.loadAndActivate({locale: 'de', messages: de})
        await Promise.resolve()
      })
      expect(tree.queryByText('Upload from Files')).toBeNull()
      await tree.unmountAsync()
    })
    test('preview forwards override props and exact profile/cache/press ordering', async () => {
      const before = jest.fn(() => mockTrace.push(['before']))
      const symbol = Symbol('native style'),
        sentinel = {value: 1}
      const props = {
        profile: mockProfile,
        size: 48,
        type: 'algo',
        avatar: 'https://override.invalid',
        disableHoverCard: true,
        onBeforePress: before,
        extraAviStyle: {[symbol]: sentinel},
      } as unknown as React.ComponentProps<typeof Preview>
      const tree = await renderAsync(wrap(<Preview {...props} />))
      expect(latest(mockHover)).toMatchObject({
        did: mockProfile.did,
        disable: true,
      })
      expect(mockStatusHook).toHaveBeenCalledWith(mockProfile)
      expect(latest(mockImage)).toMatchObject({
        source: {uri: 'https://override.invalid'},
        style: {width: 48, height: 48, borderRadius: 8},
      })
      expect(
        (latest(mockImage).style as Record<PropertyKey, unknown>)[symbol] ===
          sentinel,
      ).toBe(true)
      expect(latest(mockLink)).toMatchObject({
        label: "Alice's avatar",
        accessibilityHint: 'Opens this profile',
        to: '/profile/alice.test',
        style: {borderRadius: 8},
      })
      expect(mockLinkTo).toHaveBeenCalledWith({
        did: mockProfile.did,
        handle: mockProfile.handle,
      })
      expect((latest(mockLink).onPress as () => unknown)()).toBeUndefined()
      expect(mockTrace).toEqual([['before'], ['cache', mockQuery, mockProfile]])
      expect(mockButton).not.toHaveBeenCalled()
      expect(mockDialog).not.toHaveBeenCalled()
      await tree.unmountAsync()
    })
    test('preview live routing precedes disableLink but not disableNavigation, native and web touch', async () => {
      const embed = {external: {uri: 'https://live.invalid', title: 'Live'}}
      mockStatus = {isActive: true, embed}
      const p = {
        profile: mockProfile,
        size: 48,
        disableLink: true,
      } as unknown as React.ComponentProps<typeof Preview>
      const tree = await renderAsync(wrap(<Preview {...p} />))
      expect(mockLink).not.toHaveBeenCalled()
      expect(latest(mockButton)).toMatchObject({
        label: "Alice's avatar",
        accessibilityHint: 'Opens live status dialog',
      })
      expect(latest(mockDialog).profile === mockProfile).toBe(true)
      expect(latest(mockDialog).status === mockStatus).toBe(true)
      expect(latest(mockDialog).embed === embed).toBe(true)
      expect((latest(mockButton).onPress as () => unknown)()).toBeUndefined()
      expect(mockTrace).toEqual([
        ['tap'],
        ['metric', 'live:card:open', {subject: mockProfile.did, from: 'post'}],
        ['open'],
      ])
      await tree.unmountAsync()
      mockButton.mockClear()
      mockDialog.mockClear()
      const disabled = await renderAsync(
        wrap(<Preview {...p} disableNavigation />),
      )
      expect(mockButton).not.toHaveBeenCalled()
      expect(mockDialog).not.toHaveBeenCalled()
      await disabled.unmountAsync()
      mockNative = false
      mockWebTouch = false
      const desktop = await renderAsync(
        wrap(<Preview {...p} disableLink={false} />),
      )
      expect(mockButton).not.toHaveBeenCalled()
      expect(mockLink).toHaveBeenCalled()
      await desktop.unmountAsync()
      mockWebTouch = true
      mockLink.mockClear()
      const touch = await renderAsync(wrap(<Preview {...p} />))
      expect(mockButton).toHaveBeenCalled()
      expect(mockLink).not.toHaveBeenCalled()
      await touch.unmountAsync()
    })
  },
)
