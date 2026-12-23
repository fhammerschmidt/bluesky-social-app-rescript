import {
  type ComponentType,
  createContext,
  forwardRef as mockForwardRef,
  type PropsWithChildren,
  useContext as mockUseContext,
  useImperativeHandle as mockUseImperativeHandle,
} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ValuePropositionPager as NativePager} from './ValuePropositionPager'

const WebPager = jest.requireActual<typeof import('./ValuePropositionPager')>(
  './ValuePropositionPager.web.res.js',
).ValuePropositionPager
type Theme = 'light' | 'dim' | 'dark'
let mockTheme: Theme = 'light'
const mockThemeContext = createContext<Theme>('light')
const {PROP_1, PROP_2, PROP_3} = jest.requireMock<{
  PROP_1: Record<Theme, object>
  PROP_2: Record<Theme, object>
  PROP_3: Record<Theme, object>
}>('./images')
const mockAssets = [PROP_1, PROP_2, PROP_3]
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
const mockSetPage = jest.fn((_page: number) => {})
type PagerProps = PropsWithChildren<{
  initialPage: number
  onPageSelected: (event: {nativeEvent: {position: number}}) => void
}>
const mockPager = jest.fn((_props: PagerProps) => {})
type ImageProps = {
  source: unknown
  style: unknown
  alt: string
  accessibilityIgnoresInvertColors: boolean
  useAppleWebpCodec?: boolean
}
const mockImage = jest.fn((_props: ImageProps) => {})

jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  tokens: {space: {xl: 24}},
  useTheme: () => ({
    name: mockUseContext(mockThemeContext),
    palette: {primary_500: 'blue'},
    atoms: {
      bg_contrast_50: {backgroundColor: 'gray'},
      text_contrast_medium: {color: 'silver'},
    },
  }),
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('./images', () => ({
  PROP_1: {light: {asset: '1l'}, dim: {asset: '1d'}, dark: {asset: '1D'}},
  PROP_2: {light: {asset: '2l'}, dim: {asset: '2d'}, dark: {asset: '2D'}},
  PROP_3: {light: {asset: '3l'}, dim: {asset: '3d'}, dark: {asset: '3D'}},
}))
jest.mock('react-native-pager-view', () => ({
  __esModule: true,
  default: mockForwardRef<{setPage: (page: number) => void}, PagerProps>(
    (props, ref) => {
      mockPager(props)
      mockUseImperativeHandle(ref, () => ({setPage: mockSetPage}), [])
      return <MockView testID="native-pager">{props.children}</MockView>
    },
  ),
}))
jest.mock('expo-image', () => ({
  Image: (props: ImageProps) => {
    mockImage(props)
    return (
      <MockView
        testID="illustration"
        accessibilityLabel={props.alt}
        accessibilityHint=""
      />
    )
  },
}))

const i18n = setupI18n({locale: 'en', messages: {en, de}})
const Wrapper = ({children}: PropsWithChildren) => (
  <mockThemeContext.Provider value={mockTheme}>
    <I18nProvider i18n={i18n}>{children}</I18nProvider>
  </mockThemeContext.Provider>
)
beforeEach(() => {
  jest.clearAllMocks()
  mockTheme = 'light'
  i18n.activate('en')
})

function assertNativeImages(
  screen: Awaited<ReturnType<typeof renderAsync>>,
  theme: Theme,
  avatarUri: string | undefined,
) {
  const {Image} = jest.requireMock<{Image: ComponentType<ImageProps>}>(
    'expo-image',
  )
  const images = screen
    .UNSAFE_getAllByType(Image)
    .map(node => node.props as ImageProps)
  expect(images).toHaveLength(4)
  expect(images[0].source).toBe(mockAssets[0][theme])
  expect(images[1].source).toBe(mockAssets[1][theme])
  expect(images[2].source).toBe(avatarUri)
  expect(images[3].source).toBe(mockAssets[2][theme])
  expect(images.map(p => p.accessibilityIgnoresInvertColors)).toEqual([
    false,
    false,
    true,
    false,
  ])
  expect(images.every(p => p.useAppleWebpCodec === true)).toBe(true)
  expect(images[2].style).toEqual([
    {atom: 'z_10'},
    {atom: 'absolute'},
    {atom: 'rounded_full'},
    {width: `${(80 / 393) * 100}%`, height: `${(80 / 393) * 100}%`},
  ])
}

test('native pager drives ref only after commits, renders all themed assets and emits changed swipe steps', async () => {
  const setStep = jest.fn()
  const screen = await renderAsync(
    <NativePager
      step={0}
      setStep={setStep}
      avatarUri="https://avatar.invalid/a"
    />,
    {wrapper: Wrapper},
  )
  expect(screen.getByTestId('native-pager')).toBeTruthy()
  expect(mockPager.mock.calls.at(-1)?.[0].initialPage).toBe(0)
  expect(mockSetPage).toHaveBeenCalledTimes(1)
  expect(mockSetPage).toHaveBeenLastCalledWith(0)
  expect(screen.getByText('Free your feed')).toBeTruthy()
  expect(screen.getByText('Find your people')).toBeTruthy()
  expect(screen.getByText('Forget the noise')).toBeTruthy()
  assertNativeImages(screen, 'light', 'https://avatar.invalid/a')
  act(() => {
    mockPager.mock.calls
      .at(-1)?.[0]
      .onPageSelected({nativeEvent: {position: 0}})
  })
  expect(setStep).not.toHaveBeenCalled()
  act(() => {
    mockPager.mock.calls
      .at(-1)?.[0]
      .onPageSelected({nativeEvent: {position: 1}})
  })
  expect(setStep).toHaveBeenCalledTimes(1)
  expect(setStep).toHaveBeenCalledWith(1)
  expect(mockSetPage).toHaveBeenCalledTimes(1)
  await screen.rerenderAsync(<NativePager step={1} setStep={setStep} />)
  expect(mockPager.mock.calls.at(-1)?.[0].initialPage).toBe(1)
  expect(mockSetPage).toHaveBeenCalledTimes(2)
  expect(mockSetPage).toHaveBeenLastCalledWith(1)
  mockTheme = 'dim'
  await screen.rerenderAsync(<NativePager step={1} setStep={setStep} />)
  assertNativeImages(screen, 'dim', undefined)
  expect(mockSetPage).toHaveBeenCalledTimes(2)
  mockTheme = 'dark'
  await screen.rerenderAsync(<NativePager step={2} setStep={setStep} />)
  assertNativeImages(screen, 'dark', undefined)
  expect(mockSetPage).toHaveBeenCalledTimes(3)
  expect(mockSetPage).toHaveBeenLastCalledWith(2)
  act(() => {
    i18n.activate('de')
  })
  expect(screen.queryByText('Free your feed')).toBeNull()
})

test('web renders only selected page and avatar, has exact codec absence and never invokes native pager or setter', async () => {
  const setStep = jest.fn()
  const screen = await renderAsync(<WebPager step={0} setStep={setStep} />, {
    wrapper: Wrapper,
  })
  expect(screen.getByText('Free your feed')).toBeTruthy()
  expect(screen.queryByText('Find your people')).toBeNull()
  expect(screen.getAllByTestId('illustration')).toHaveLength(1)
  expect(mockImage.mock.calls.at(-1)?.[0].source).toBe(mockAssets[0].light)
  mockTheme = 'dim'
  await screen.rerenderAsync(
    <WebPager
      step={1}
      setStep={setStep}
      avatarUri="https://avatar.invalid/b"
    />,
  )
  expect(screen.getByText('Find your people')).toBeTruthy()
  expect(screen.queryByText('Free your feed')).toBeNull()
  expect(screen.getAllByTestId('illustration')).toHaveLength(2)
  const [illustration, avatar] = mockImage.mock.calls
    .slice(-2)
    .map(([props]) => props)
  expect(illustration.source).toBe(mockAssets[1].dim)
  expect(illustration.style).toEqual([{atom: 'w_full'}, {aspectRatio: 1}])
  expect(illustration.accessibilityIgnoresInvertColors).toBe(false)
  expect(avatar.source).toBe('https://avatar.invalid/b')
  expect(avatar.accessibilityIgnoresInvertColors).toBe(true)
  expect(Object.hasOwn(illustration, 'useAppleWebpCodec')).toBe(false)
  expect(Object.hasOwn(avatar, 'useAppleWebpCodec')).toBe(false)
  expect(avatar.style).toEqual([
    {atom: 'z_10'},
    {atom: 'absolute'},
    {atom: 'rounded_full'},
    {width: `${(80 / 393) * 100}%`, height: `${(80 / 393) * 100}%`},
  ])
  mockTheme = 'dark'
  await screen.rerenderAsync(<WebPager step={2} setStep={setStep} />)
  expect(screen.getByText('Forget the noise')).toBeTruthy()
  expect(screen.getAllByTestId('illustration')).toHaveLength(1)
  expect(mockImage.mock.calls.at(-1)?.[0].source).toBe(mockAssets[2].dark)
  expect(mockPager).not.toHaveBeenCalled()
  expect(setStep).not.toHaveBeenCalled()
  act(() => {
    i18n.activate('de')
  })
  expect(screen.queryByText('Forget the noise')).toBeNull()
})
