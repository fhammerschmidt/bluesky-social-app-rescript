import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {InviteFriendsDialog} from './InviteFriendsDialog'
import {InviteScannerScreen} from './InviteScannerScreen'

const {InviteScannerScreen: WebScanner} = jest.requireActual<
  typeof import('./InviteScannerScreen')
>('./InviteScannerScreen.web.res.js')
const {InviteFriendsDialog: WebDialog} = jest.requireActual<
  typeof import('./InviteFriendsDialog')
>('./InviteFriendsDialog.web.res.js')
let mockPermission: {granted: boolean} | null = null
const mockRequest = jest.fn(() => Promise.resolve({granted: true}))
const mockEvents: unknown[] = []
const mockMetrics = {
  metric: jest.fn((...args: unknown[]) => mockEvents.push(args)),
}
const mockNavigation = {
  goBack: jest.fn(() => mockEvents.push('back')),
  replace: jest.fn((...args: unknown[]) => mockEvents.push(args)),
}
const mockScreen = jest.fn((_props: unknown) => {})
const mockPath = jest.fn((_props: unknown) => {})
const mockSvg = jest.fn((_props: unknown) => {})
const mockOuter = jest.fn((_props: unknown) => {})
const mockInner = jest.fn((_props: unknown) => {})
type CameraProps = {
  style: unknown
  facing: string
  barcodeScannerSettings: {barcodeTypes: string[]}
  onBarcodeScanned: ((result: {data?: string | null}) => void) | undefined
}
const mockCamera = jest.fn((_props: CameraProps) => {})
const mockTheme = {
  atoms: {text_contrast_medium: {color: '#999999'}},
  palette: {
    black: '#000000',
    white: '#ffffff',
    negative_500: '#ff0000',
    contrast_700: '#444444',
  },
}
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockMetrics}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => ({top: 23, bottom: 10, left: 0, right: 0}),
}))
jest.mock('react-native', () =>
  Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(jest.requireActual('react-native')),
      useWindowDimensions: {
        value: () => ({width: 390, height: 844}),
        enumerable: true,
      },
    },
  ),
)
jest.mock('expo-camera', () => ({
  useCameraPermissions: () => [mockPermission, mockRequest, jest.fn()],
  CameraView: (props: CameraProps) => {
    mockCamera(props)
    return <MockView testID="camera" />
  },
}))
jest.mock('react-native-svg', () => ({
  __esModule: true,
  default: ({children, ...props}: PropsWithChildren) => {
    mockSvg(props)
    return <MockView>{children}</MockView>
  },
  Path: (props: unknown) => {
    mockPath(props)
    return null
  },
}))
jest.mock('#/components/icons/SvgIconCircleInfo', () => ({
  CircleInfo_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconArrow', () => ({
  ArrowLeft_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Layout', () => ({
  Screen: ({children, ...props}: PropsWithChildren) => {
    mockScreen(props)
    return <MockView>{children}</MockView>
  },
  Header: {
    Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
    BackButton: () => null,
    Content: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
    TitleText: ({children}: PropsWithChildren) => (
      <MockText>{children}</MockText>
    ),
    Slot: () => null,
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    children,
  }: PropsWithChildren<{label: string; onPress: () => void}>) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Dialog', () => ({
  Outer: ({children, ...props}: PropsWithChildren) => {
    mockOuter(props)
    return <MockView>{children}</MockView>
  },
}))
jest.mock('./InviteFriendsDialogInner', () => {
  const mockComponent = (props: unknown) => {
    mockInner(props)
    return null
  }
  return {InviteFriendsDialogInner: mockComponent, make: mockComponent}
})
function translated(children: React.ReactNode) {
  return (
    <I18nProvider i18n={setupI18n({locale: 'en', messages: {en}})}>
      {children}
    </I18nProvider>
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockPermission = null
})
describe.each([['rescript', InviteScannerScreen]])(
  '%s scanner',
  (_name, Scanner) => {
    test('loading, denied request and granted camera geometry', async () => {
      const tree = await renderAsync(translated(<Scanner />))
      expect(mockScreen).toHaveBeenLastCalledWith({})
      expect(tree.queryByTestId('camera')).toBeNull()
      mockPermission = {granted: false}
      await tree.rerenderAsync(translated(<Scanner />))
      expect(tree.getByText('Camera access needed')).toBeTruthy()
      await fireEventAsync.press(tree.getByLabelText('Grant access'))
      expect(mockRequest).toHaveBeenCalledTimes(1)
      mockPermission = {granted: true}
      await tree.rerenderAsync(translated(<Scanner />))
      expect(mockScreen).toHaveBeenLastCalledWith({
        minimalShell: true,
        noInsetTop: true,
        style: {backgroundColor: '#000000'},
      })
      expect(mockCamera.mock.lastCall?.[0]).toMatchObject({
        facing: 'back',
        barcodeScannerSettings: {barcodeTypes: ['qr']},
      })
      expect(mockSvg.mock.lastCall?.[0]).toMatchObject({
        width: 390,
        height: 844,
        pointerEvents: 'none',
      })
      expect(mockPath.mock.lastCall?.[0]).toEqual({
        d: 'M0 0 H390 V844 H0 Z M44.5 255.5 H345.5 A16 16 0 0 1 361.5 271.5 V572.5 A16 16 0 0 1 345.5 588.5 H44.5 A16 16 0 0 1 28.5 572.5 V271.5 A16 16 0 0 1 44.5 255.5 Z',
        fill: 'rgba(0, 0, 0, 0.55)',
        fillRule: 'evenodd',
      })
      await fireEventAsync.press(tree.getByLabelText('Close scanner'))
      expect(mockEvents).toEqual(['back'])
      await tree.unmountAsync()
    })
    test('empty, invalid, retry and valid barcode preserve analytics/navigation order', async () => {
      mockPermission = {granted: true}
      const tree = await renderAsync(translated(<Scanner />))
      function scan(data?: string | null) {
        act(() => mockCamera.mock.lastCall?.[0].onBarcodeScanned?.({data}))
      }
      scan()
      scan(null)
      scan('  ')
      expect(mockEvents).toEqual([])
      scan('not a profile QR')
      expect(mockEvents).toEqual([
        ['invite:scanner:scanned', {result: 'invalidQr'}],
      ])
      expect(mockCamera.mock.lastCall?.[0].onBarcodeScanned).toBeUndefined()
      expect(tree.getByText('Profile not found')).toBeTruthy()
      await fireEventAsync.press(tree.getByLabelText('Try again'))
      expect(tree.queryByText('Profile not found')).toBeNull()
      expect(mockCamera.mock.lastCall?.[0].onBarcodeScanned).toEqual(
        expect.any(Function),
      )
      scan(' https://bsky.app/profile/example.test ')
      expect(mockEvents).toEqual([
        ['invite:scanner:scanned', {result: 'invalidQr'}],
        ['invite:scanner:scanned', {result: 'profileFound'}],
        ['Profile', {name: 'example.test'}],
      ])
      expect(mockCamera.mock.lastCall?.[0].onBarcodeScanned).toBeUndefined()
      await tree.unmountAsync()
    })
  },
)
describe.each([['rescript', WebScanner, InviteFriendsDialog, WebDialog]])(
  '%s platform wrappers',
  (_name, Scanner, Dialog, Noop) => {
    test('web fallback never uses camera and native dialog preserves callbacks', async () => {
      const tree = await renderAsync(translated(<Scanner />))
      expect(tree.getByText('Not available on this platform')).toBeTruthy()
      expect(
        tree.getByText('Please use the Bluesky mobile app to scan a QR code.'),
      ).toBeTruthy()
      expect(mockCamera).not.toHaveBeenCalled()
      await tree.unmountAsync()
      const control = {id: 'control'} as unknown as DialogControlProps
      const onClose = jest.fn()
      const dialog = await renderAsync(
        <Dialog control={control} onClose={onClose} />,
      )
      expect(mockOuter.mock.lastCall?.[0]).toEqual({
        control,
        onClose,
        nativeOptions: {preventExpansion: true},
      })
      expect(mockInner.mock.lastCall?.[0]).toEqual({control})
      expect(onClose).not.toHaveBeenCalled()
      await dialog.unmountAsync()
      const web = await renderAsync(
        <Noop control={control} onClose={onClose} />,
      )
      expect(web.toJSON()).toBeNull()
      expect(mockOuter).toHaveBeenCalledTimes(1)
      await web.unmountAsync()
    })
  },
)
