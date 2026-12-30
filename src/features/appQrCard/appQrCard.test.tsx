import {
  type ComponentType,
  type PropsWithChildren,
  type ReactElement,
  useState as mockUseState,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  act,
  fireEventAsync,
  renderAsync,
  renderHook,
} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {APP_QR_CARD_MARGIN, APP_QR_CARD_WIDTH, AppQrCard} from './AppQrCard'
import {useLogAppQrOpen} from './useLogAppQrOpen'

type Props = Parameters<typeof AppQrCard>[0]
type Piece = {x: number; y: number; pieceSize: number; bitMatrix: number[][]}
type QrProps = {
  data: string
  viewBox: string
  onChangeSize: (size: number) => void
  renderCustomPieceItem: (piece: Piece) => ReactElement | null
}
const mockQr = jest.fn((_props: QrProps) => {})
const mockLogo = jest.fn((_props: Record<string, unknown>) => {})
const mockMetric = jest.fn()
const mockSetStorage = jest.fn()
const mockReaction = jest.fn(
  (_prepare: () => number, _react: (n: number) => void) => {},
)
const mockFooter = {get: jest.fn(() => 60)}
const mockAx = {
  metric: mockMetric,
  features: {
    enabled: jest.fn(() => true),
    WebAppQrCardEnable: 'web_app_qr_card:enable',
  },
}
const mockTheme = {
  scheme: 'light',
  atoms: {
    bg_contrast_25: {backgroundColor: '#fff'},
    border_contrast_low: {borderColor: '#ddd'},
  },
}
let mockWindowHeight = 800
let mockHasSession = false
let mockAccounts: unknown[] = []
let mockDismissedAt: number | null | undefined
let mockNative = true
let mockReduced = false
jest.mock('react-native', () => {
  const rn = jest.requireActual<typeof import('react-native')>('react-native')
  return Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(rn),
      useWindowDimensions: {
        value: () => ({width: 1000, height: mockWindowHeight}),
        enumerable: true,
      },
    },
  )
})
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  useTheme: () => mockTheme,
  web: (style: unknown) => style,
}))
jest.mock('#/alf/alfThemes', () => ({
  lightPalette: {
    primary_200: '#abcdef',
    primary_400: '#123456',
    primary_950: '#143567',
    primary_700: '#249abc',
    primary_500: '#6789ab',
    primary_900: '#124578',
  },
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockHasSession, accounts: mockAccounts}),
}))
jest.mock('#/state/shell/shellLayout', () => ({
  useShellLayout: () => ({footerHeight: mockFooter}),
}))
jest.mock('#/storage', () => ({
  device: {},
  useStorage: () => {
    'use no memo'
    const [value, setValue] = mockUseState(mockDismissedAt)
    return [
      value,
      (at: number) => {
        mockSetStorage(at)
        setValue(at)
      },
    ]
  },
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('react-native-reanimated', () => ({
  useAnimatedReaction: (prepare: () => number, react: (n: number) => void) =>
    mockReaction(prepare, react),
  useReducedMotion: () => mockReduced,
}))
jest.mock('react-native-worklets', () => ({
  scheduleOnRN: (fn: (n: number) => void, n: number) => fn(n),
}))
jest.mock('react-native-qrcode-styled', () => ({
  __esModule: true,
  default: (props: QrProps) => {
    mockQr(props)
    return null
  },
}))
jest.mock('#/view/icons/Logo', () => ({
  Logo: (props: Record<string, unknown>) => {
    mockLogo(props)
    return null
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
      testID="dismiss-qr"
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonIcon: () => null,
}))
jest.mock('react-native-svg', () => ({G: 'G', Rect: 'Rect', Circle: 'Circle'}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))

const now = Date.UTC(2026, 6, 1)
const post = {
  routeName: 'PostThread',
  routeParams: {name: 'alice.example', rkey: 'abc'},
  avoidTop: 80,
  aboveBottomBar: true,
}
const profile = {
  routeName: 'Profile',
  routeParams: {name: 'bob.example'},
  avoidTop: 80,
}
const providers = [
  ['en', en],
  ['de', de],
] as const

beforeEach(() => {
  jest.clearAllMocks()
  jest.spyOn(Date, 'now').mockReturnValue(now)
  mockHasSession = false
  mockAccounts = []
  mockDismissedAt = undefined
  mockTheme.scheme = 'light'
  mockWindowHeight = 800
  mockNative = true
  mockReduced = false
  mockAx.features.enabled.mockReturnValue(true)
})
afterEach(() => jest.restoreAllMocks())

function latestQr() {
  return mockQr.mock.calls.at(-1)![0]
}
function layout(tree: Awaited<ReturnType<typeof renderAsync>>) {
  return tree.UNSAFE_getAllByType(MockView).find(v => v.props.onLayout)?.props
    .onLayout as (event: {nativeEvent: {layout: {height: number}}}) => void
}
async function exercise(Component: ComponentType<Props>, locale: 'en' | 'de') {
  const messages = providers.find(([l]) => l === locale)![1]
  i18n.loadAndActivate({locale, messages})
  mockMetric.mockClear()
  mockQr.mockClear()
  mockLogo.mockClear()
  mockReaction.mockClear()
  mockSetStorage.mockClear()
  const tree = await renderAsync(
    <I18nProvider i18n={i18n}>
      <Component {...post} />
    </I18nProvider>,
  )
  expect(latestQr().data).toBe(
    'https://bsky.app/profile/alice.example/post/abc?ref=web_qr',
  )
  expect(latestQr().viewBox).toBe('0 0 0 0')
  expect(mockMetric).not.toHaveBeenCalled()
  const [prepare, react] = mockReaction.mock.calls.at(-1)!
  expect(prepare()).toBe(60)
  act(() => react(prepare()))
  act(() => layout(tree)({nativeEvent: {layout: {height: 240}}}))
  expect(mockMetric.mock.calls).toEqual([['appQrCard:seen', {context: 'post'}]])
  act(() => latestQr().onChangeSize(33))
  expect(latestQr().viewBox).toBe('0 0 132 132')
  const {renderCustomPieceItem} = latestQr()
  const matrix = Array.from({length: 33}, () =>
    Array.from({length: 33}, () => 1),
  )
  const shapes = []
  for (let y = 0; y < 33; y++)
    for (let x = 0; x < 33; x++)
      shapes.push(
        renderCustomPieceItem({x, y, pieceSize: 4, bitMatrix: matrix}),
      )
  expect(shapes[0]?.type).toBe('G')
  expect(shapes[1]).toBeNull()
  expect(shapes[16 * 33 + 16]).toBeNull()
  expect(shapes[8 * 33 + 8]?.type).toBe('Circle')
  expect(shapes.filter(shape => shape !== null)).toHaveLength(864)
  expect(mockLogo.mock.calls.at(-1)![0]).toMatchObject({
    fill: '#6789ab',
    width: (9 / 33) * 166 - 12,
  })
  expect(tree.toJSON()).not.toBeNull()
  await tree.rerenderAsync(
    <I18nProvider i18n={i18n}>
      <Component {...profile} />
    </I18nProvider>,
  )
  expect(latestQr().data).toBe(
    'https://bsky.app/profile/bob.example?ref=web_qr',
  )
  expect(mockMetric.mock.calls.at(-1)).toEqual([
    'appQrCard:seen',
    {context: 'profile'},
  ])
  // Localized button is the only accessible pressable in the card.
  await fireEventAsync.press(tree.getByTestId('dismiss-qr'))
  expect(mockMetric.mock.calls.at(-1)).toEqual([
    'appQrCard:dismiss',
    {context: 'profile'},
  ])
  expect(mockSetStorage).toHaveBeenCalledWith(now)
  expect(tree.toJSON()).toBeNull()
  await tree.unmountAsync()
}

it.each(['en', 'de'] as const)(
  'preserves actual QR geometry, visibility, impressions and dismissal (%s)',
  async locale => {
    await exercise(AppQrCard, locale)
    expect(APP_QR_CARD_WIDTH).toBe(200)
    expect(APP_QR_CARD_MARGIN).toBe(24)
  },
)
it('preserves native-only link metrics and updated link effect behavior', () => {
  for (const hook of [useLogAppQrOpen]) {
    mockMetric.mockClear()
    const {rerender, unmount} = renderHook(
      ({url}: {url: string | null}) => hook(url),
      {initialProps: {url: null}},
    )
    rerender({url: 'https://bsky.app/profile/alice.example?ref=web_qr'})
    rerender({url: 'https://bsky.app/profile/alice.example?ref=web_qr'})
    rerender({url: 'https://bsky.app/profile/alice.example/post/r?ref=web_qr'})
    rerender({url: 'https://bsky.app/profile/alice.example'})
    mockNative = false
    rerender({url: 'https://bsky.app/profile/bob.example?ref=web_qr'})
    expect(mockMetric.mock.calls).toEqual([
      ['appQrCard:open', {context: 'profile'}],
      ['appQrCard:open', {context: 'post'}],
    ])
    unmount()
    mockNative = true
  }
})

it('honors feature, route, session and dismissal boundaries before rendering the card', async () => {
  for (const Component of [AppQrCard]) {
    const cases = [
      {
        props: post,
        session: true,
        accounts: [],
        dismissed: undefined,
        feature: true,
      },
      {
        props: post,
        session: false,
        accounts: [{}],
        dismissed: undefined,
        feature: true,
      },
      {
        props: post,
        session: false,
        accounts: [],
        dismissed: now - 1,
        feature: true,
      },
      {
        props: post,
        session: false,
        accounts: [],
        dismissed: undefined,
        feature: false,
      },
      {
        props: {routeName: 'Search'},
        session: false,
        accounts: [],
        dismissed: undefined,
        feature: true,
      },
      {
        props: {routeName: 'Profile', routeParams: {name: ''}},
        session: false,
        accounts: [],
        dismissed: undefined,
        feature: true,
      },
    ]
    for (const c of cases) {
      mockHasSession = c.session
      mockAccounts = c.accounts
      mockDismissedAt = c.dismissed
      mockAx.features.enabled.mockReturnValue(c.feature)
      const tree = await renderAsync(<Component {...c.props} />)
      expect(tree.toJSON()).toBeNull()
      await tree.unmountAsync()
    }
    mockHasSession = false
    mockAccounts = []
    mockDismissedAt = now - 30 * 24 * 60 * 60 * 1000
    mockAx.features.enabled.mockReturnValue(true)
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <Component {...post} />
      </I18nProvider>,
    )
    expect(tree.toJSON()).not.toBeNull()
    await tree.unmountAsync()
  }
})
it('uses dark QR colors, reduced-motion fade and the measured overlap boundary', async () => {
  i18n.loadAndActivate({locale: 'en', messages: en})
  mockTheme.scheme = 'dark'
  mockWindowHeight = 350
  mockReduced = true
  for (const Component of [AppQrCard]) {
    mockQr.mockClear()
    mockMetric.mockClear()
    mockReaction.mockClear()
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <Component {...profile} />
      </I18nProvider>,
    )
    const initial = tree
      .UNSAFE_getAllByType(MockView)
      .find(v => v.props.onLayout)!
    expect((initial.props.style as unknown[]).at(-1)).toEqual({
      opacity: 0,
      pointerEvents: 'none',
    })
    expect(mockReaction.mock.calls.at(-1)![0]()).toBe(0)
    act(() => layout(tree)({nativeEvent: {layout: {height: 239}}}))
    expect(mockMetric).not.toHaveBeenCalled()
    act(() => layout(tree)({nativeEvent: {layout: {height: 238}}}))
    expect(mockMetric.mock.calls).toEqual([
      ['appQrCard:seen', {context: 'profile'}],
    ])
    const measured = tree
      .UNSAFE_getAllByType(MockView)
      .find(v => v.props.onLayout)!
    expect((measured.props.style as unknown[]).at(-1)).toEqual([
      {atom: 'fade_in'},
      {animationDelay: '250ms', animationFillMode: 'backwards'},
    ])
    expect(latestQr()).toMatchObject({
      gradient: {options: {colors: ['#ffffff', '#abcdef']}},
    })
    expect(mockLogo.mock.calls.at(-1)![0].fill).toBe('#123456')
    await tree.unmountAsync()
  }
})
