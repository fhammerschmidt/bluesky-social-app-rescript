import {
  createRef,
  type PropsWithChildren,
  type ReactNode,
  Suspense,
} from 'react'
import {type ViewShotRef} from 'react-native-view-shot'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  act,
  fireEvent,
  render,
  renderAsync,
} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'
import {QrCode, QrCodeInner} from './QrCode'
import {ShareDialog} from './ShareDialog'

const owner = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'owner.test',
} satisfies app.bsky.actor.defs.ProfileViewBasic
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
const link = 'https://bsky.app/starter-pack/owner.test/current'
const imageUrl = 'https://ogcard.cdn.bsky.app/start/' + owner.did + '/current'
let mockWeb = false
let mockWide = false
let mockGate: Promise<void> | undefined
const mockImportEvents: string[] = []
let mockOrder: string[]
let mockDeferred: (() => void) | undefined
const mockClose = jest.fn((callback?: () => void) => {
  mockOrder.push('close')
  mockDeferred = callback
})
const mockOpenQr = jest.fn(() => {
  mockOrder.push('qr')
})
const control = {
  close: mockClose,
  open: jest.fn(),
} as unknown as DialogControlProps
const qrDialogControl = {
  open: mockOpenQr,
  close: jest.fn(),
} as unknown as DialogControlProps
const mockMetric = jest.fn((_name: string, _data: object) => {
  mockOrder.push('metric')
})
const mockSave = jest.fn((_uri: string) => {
  mockOrder.push('save')
  return Promise.resolve('ignored')
})
const mockSaveHook = jest.fn(() => mockSave)
const mockShare = jest.fn((_link: string) => {
  mockOrder.push('share')
  return Promise.resolve(undefined)
})
const mockImage = jest.fn((_props: object) => {})
const mockLogo = jest.fn((_props: object) => {})
const mockLogotype = jest.fn((_props: object) => {})
const mockOuter = jest.fn((_props: object) => {})
const mockInner = jest.fn((_props: object) => {})
const mockGradient = jest.fn((_props: object) => {})
const mockLoader = jest.fn((_props: object) => {})
const mockCapture = jest.fn(() => Promise.resolve('/qr.png'))
const mockShotNode = {capture: mockCapture}
const mockShot = jest.fn((_props: object) => {})
type Area = {x: number; y: number; width: number; height: number}
type QrProps = {
  data: string
  style: unknown
  pieceSize: number
  padding: number
  pieceBorderRadius: number
  outerEyesOptions: unknown
  innerEyesOptions: unknown
  logo: {
    href: number
    onChange?: (area: Area | undefined) => void
    padding: number
    scale?: number
    hidePieces: boolean
  }
}
const mockQr = jest.fn((_props: QrProps) => {})
type ButtonProps = {
  label: string
  color: string
  size: string
  onPress: () => unknown
}
const mockButton = jest.fn((_props: ButtonProps) => {})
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
  useTheme: () => ({
    palette: {primary_500: '#1188ff'},
    atoms: {text_contrast_medium: {color: 'gray'}},
  }),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/lib/media/saveImage', () => ({
  useSaveImageToMediaLibrary: () => mockSaveHook(),
}))
jest.mock('#/lib/sharing', () => ({shareUrl: (url: string) => mockShare(url)}))
jest.mock('expo-image', () => ({
  Image: (props: object) => {
    'use no memo'
    mockImage(props)
    return null
  },
}))
jest.mock('react-native-qrcode-styled', () => ({
  __esModule: true,
  default: (props: QrProps) => {
    'use no memo'
    mockQr(props)
    return null
  },
}))
jest.mock('../../../assets/logo.png', () => 505)
jest.mock('#/view/icons/Logo', () => ({
  Logo: (props: object) => {
    'use no memo'
    mockLogo(props)
    return null
  },
}))
jest.mock('#/view/icons/Logotype', () => ({
  Logotype: (props: object) => {
    'use no memo'
    mockLogotype(props)
    return null
  },
}))
jest.mock('#/components/LinearGradientBackground', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    LinearGradientBackground: ({children, ...props}: PropsWithChildren) => {
      'use no memo'
      mockGradient(props)
      return <View>{children}</View>
    },
  }
})
jest.mock('#/components/Typography', () => {
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Text: ({children}: PropsWithChildren) => {
      'use no memo'
      return <Text>{children}</Text>
    },
  }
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
  return {
    Outer: ({children, ...props}: PropsWithChildren) => {
      'use no memo'
      mockOuter(props)
      return <View>{children}</View>
    },
    ScrollableInner: ({children, ...props}: PropsWithChildren) => {
      'use no memo'
      mockInner(props)
      return <View>{children}</View>
    },
    Handle: () => null,
    Close: () => null,
  }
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
            props.onPress()
          }}>
          {children}
        </Pressable>
      )
    },
    ButtonText: ({children}: PropsWithChildren) => {
      'use no memo'
      return <Text>{children}</Text>
    },
    ButtonIcon: () => null,
  }
})
jest.mock('#/components/icons/SvgIconChainLink', () => ({
  ChainLink_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconDownload', () => ({
  Download_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconQrCode', () => ({
  QrCode_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Loader', () => ({
  Loader: (props: object) => {
    'use no memo'
    mockLoader(props)
    return null
  },
}))
jest.mock('react-native-view-shot', () => {
  mockImportEvents.push('import')
  const React = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    __esModule: true,
    default: React.forwardRef<typeof mockShotNode, PropsWithChildren>(
      function Shot({children, ...props}, ref) {
        'use no memo'
        React.useImperativeHandle(ref, () => mockShotNode)
        // oxlint-disable-next-line typescript/only-throw-error -- React Suspense waits on the pending capture render promise
        if (mockGate) throw mockGate
        mockShot(props)
        return <View testID="shot">{children}</View>
      },
    ),
  }
})
function wrap(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
beforeEach(() => {
  jest.clearAllMocks()
  mockOrder = []
  mockDeferred = undefined
  mockWeb = false
  mockWide = false
  i18n.loadAndActivate({locale: 'en', messages: en})
})

test('card requires the exact record tag and lazily loads the capture component and ref', async () => {
  expect(mockImportEvents).toEqual([])
  const ref = createRef<ViewShotRef>()
  const invalid = {...pack, record: {name: 'Wrong record'}}
  let tree = await renderAsync(
    wrap(
      <Suspense fallback={null}>
        <QrCode starterPack={invalid} link={link} ref={ref} />
      </Suspense>,
    ),
  )
  expect(tree.queryByTestId('shot')).toBeNull()
  expect(mockImportEvents).toEqual([])
  expect(mockQr).not.toHaveBeenCalled()
  await tree.unmountAsync()
  let release = () => {}
  mockGate = new Promise(resolve => {
    release = resolve
  })
  tree = await renderAsync(
    wrap(
      <Suspense fallback={null}>
        <QrCode starterPack={pack} link={link} ref={ref} />
      </Suspense>,
    ),
  )
  expect(mockImportEvents).toEqual(['import'])
  expect(tree.queryByTestId('shot')).toBeNull()
  expect(ref.current).toBeNull()
  mockGate = undefined
  await act(async () => {
    release()
    await Promise.resolve()
  })
  expect(tree.getByTestId('shot')).toBeTruthy()
  expect(ref.current).toBe(mockShotNode)
  await expect(ref.current?.capture()).resolves.toBe('/qr.png')
  expect(mockCapture.mock.contexts.at(-1)).toBe(mockShotNode)
  expect(tree.getByText('Example Pack')).toBeTruthy()
  expect(tree.getByText('Join the conversation')).toBeTruthy()
  expect(mockLogo).toHaveBeenLastCalledWith({
    allowVariants: false,
    width: 25,
    fill: 'white',
  })
  expect(mockLogotype).toHaveBeenLastCalledWith({width: 72, fill: 'white'})
  expect(mockGradient.mock.lastCall?.[0]).toMatchObject({
    style: expect.arrayContaining([{width: 300, minHeight: 390}]),
  })
  expect(mockShot.mock.lastCall?.[0]).toEqual({})
  await act(async () => {
    i18n.loadAndActivate({locale: 'de', messages: de})
    await Promise.resolve()
  })
  expect(tree.getByText('An der Konversation teilnehmen')).toBeTruthy()
  expect(tree.getByText('auf')).toBeTruthy()
  await tree.unmountAsync()
  expect(ref.current).toBeNull()
})

test('QR settings preserve omitted native/web logo fields, eye shapes and web SVG overlay', () => {
  let ui = render(wrap(<QrCodeInner link={link} />))
  expect(mockQr.mock.lastCall?.[0]).toEqual({
    data: link,
    style: [
      {atom: 'rounded_sm'},
      {height: 225, width: 225, backgroundColor: '#f3f3f3'},
    ],
    pieceSize: 6,
    padding: 20,
    pieceBorderRadius: 3.5,
    outerEyesOptions: {
      topLeft: {borderRadius: [12, 12, 0, 12], color: '#1188ff'},
      topRight: {borderRadius: [12, 12, 12, 0], color: '#1188ff'},
      bottomLeft: {borderRadius: [12, 0, 12, 12], color: '#1188ff'},
    },
    innerEyesOptions: {borderRadius: 3},
    logo: {href: 505, padding: 2, scale: 0.95, hidePieces: true},
  })
  expect(Object.hasOwn(mockQr.mock.lastCall?.[0].logo ?? {}, 'onChange')).toBe(
    false,
  )
  expect(mockLogo).not.toHaveBeenCalled()
  ui.unmount()
  mockWeb = true
  ui = render(wrap(<QrCodeInner link={link} />))
  const props = mockQr.mock.lastCall?.[0]
  expect(props).toMatchObject({
    pieceSize: 8,
    pieceBorderRadius: 4.5,
    logo: {
      href: 505,
      padding: 28,
      hidePieces: true,
      onChange: expect.any(Function),
    },
  })
  expect(Object.hasOwn(props?.logo ?? {}, 'scale')).toBe(false)
  act(() => {
    props?.logo.onChange?.({x: 12, y: 15, width: 40, height: 50})
  })
  expect(mockLogo.mock.lastCall?.[0]).toEqual({
    allowVariants: false,
    width: 26,
    height: 36,
  })
  act(() => {
    props?.logo.onChange?.(undefined)
  })
  expect(mockLogo).toHaveBeenCalledTimes(1)
  ui.unmount()
})

test('share dialog waits for image and link, retains actual native save and deferred control order', async () => {
  let ui = render(
    wrap(
      <ShareDialog
        starterPack={pack}
        control={control}
        qrDialogControl={qrDialogControl}
        imageLoaded={false}
        link={link}
      />,
    ),
  )
  expect(mockOuter).toHaveBeenLastCalledWith({
    control,
    nativeOptions: {preventExpansion: true},
  })
  expect(mockInner).toHaveBeenLastCalledWith({label: 'Share link dialog'})
  expect(mockLoader).toHaveBeenLastCalledWith({size: 'xl'})
  expect(ui.queryByRole('button', {name: 'Share link'})).toBeNull()
  expect(mockSaveHook).toHaveBeenCalled()
  ui.unmount()

  ui = render(
    wrap(
      <ShareDialog
        starterPack={pack}
        control={control}
        qrDialogControl={qrDialogControl}
        imageLoaded
        link={link}
      />,
    ),
  )
  expect(ui.getByText('Invite people to this Starter Pack!')).toBeTruthy()
  expect(mockImage.mock.lastCall?.[0]).toMatchObject({
    source: {uri: imageUrl},
    accessibilityIgnoresInvertColors: true,
    style: expect.arrayContaining([{transform: [{scale: 1}], marginTop: 0}]),
  })
  fireEvent.press(ui.getByRole('button', {name: 'Share link'}))
  expect(mockOrder).toEqual(['metric', 'close'])
  expect(mockMetric).toHaveBeenLastCalledWith('starterPack:share', {
    starterPack: pack.uri,
    shareType: 'link',
  })
  expect(mockShare).not.toHaveBeenCalled()
  mockDeferred?.()
  expect(mockOrder).toEqual(['metric', 'close', 'share'])
  expect(mockShare).toHaveBeenLastCalledWith(link)
  mockOrder = []
  fireEvent.press(ui.getByRole('button', {name: 'Share QR code'}))
  expect(mockOrder).toEqual(['close'])
  mockDeferred?.()
  expect(mockOrder).toEqual(['close', 'qr'])
  const saveButton = mockButton.mock.calls.findLast(
    ([p]) => p.label === 'Save image',
  )?.[0]
  await expect(saveButton?.onPress()).resolves.toBeUndefined()
  expect(mockSave).toHaveBeenLastCalledWith(imageUrl)
})

test('web copy-link title case and wide image styling, no native save button', () => {
  mockWeb = true
  mockWide = true
  const ui = render(
    wrap(
      <ShareDialog
        starterPack={pack}
        control={control}
        qrDialogControl={qrDialogControl}
        imageLoaded
        link={link}
      />,
    ),
  )
  expect(ui.getByRole('button', {name: 'Copy link'})).toBeTruthy()
  expect(ui.getByText('Copy Link')).toBeTruthy()
  expect(ui.queryByRole('button', {name: 'Save image'})).toBeNull()
  expect(mockImage.mock.lastCall?.[0]).toMatchObject({
    style: expect.arrayContaining([
      {transform: [{scale: 0.85}], marginTop: -20},
    ]),
  })
  fireEvent.press(ui.getByRole('button', {name: 'Copy link'}))
  expect(mockOrder).toEqual(['metric', 'close'])
  mockDeferred?.()
  expect(mockShare).toHaveBeenCalledWith(link)
})
