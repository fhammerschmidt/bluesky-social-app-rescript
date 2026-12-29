import {
  type ComponentProps,
  createContext as mockCreateContext,
  createElement as mockCreateElement,
  type ReactElement,
} from 'react'
import {View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {HomeHeaderLayoutMobile} from './HomeHeaderLayoutMobile'

type Props = ComponentProps<typeof HomeHeaderLayoutMobile>
type Captured = Record<string, unknown>
let mockNative = true
let mockGlass = false
let mockDev = false
let mockSession = true
let mockLarge = false
let mockInsets = {top: 24, bottom: 0, left: 0, right: 0}
let mockTheme = {name: 'light', atoms: {bg: {backgroundColor: '#fff'}}}
const mockThemeContext = mockCreateContext(mockTheme)
const mockInsetsContext = mockCreateContext(mockInsets)
const mockHeaderTransform = {transform: [{translateY: 12}]}
const mockAtoms = {
  fixed: {position: 'absolute'},
  z_10: {zIndex: 10},
  w_full: {width: '100%'},
  self_center: {alignSelf: 'center'},
  flex_1: {flex: 1},
  align_center: {alignItems: 'center'},
  justify_center: {justifyContent: 'center'},
  bg_transparent: {backgroundColor: 'transparent'},
}
const mockTrace: unknown[][] = []
const mockGradients: Captured[] = []
const mockAnimated: Captured[] = []
const mockMenu: Captured[] = []
const mockSlots: Captured[] = []
const mockOuter: Captured[] = []
const mockScale: Captured[] = []
const mockLogo: Captured[] = []
const mockLink: Captured[] = []
let mockMounts = 0
let mockUnmounts = 0
let mockTapFailure: Error | undefined
const mockNav = {
  navigate(this: unknown, screen: string) {
    mockTrace.push(['navigate', this === mockNav, screen])
    return 'ignored'
  },
}
const mockHaptics = {
  tap(this: unknown) {
    mockTrace.push(['tap', this === mockHaptics])
    if (mockTapFailure) throw mockTapFailure
    return 'ignored'
  },
}
const mockAx = {
  metric(this: unknown, event: string, payload: unknown) {
    mockTrace.push(['metric', this === mockAx, event, payload])
  },
}
const mockLayout = (value: unknown) => mockTrace.push(['layout', value])
const mockAlpha = (color: string, opacity: number) =>
  color + '|' + String(opacity)

jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_LIQUID_GLASS() {
    return mockGlass
  },
  get IS_DEV() {
    return mockDev
  },
}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () =>
    jest
      .requireActual<typeof import('react')>('react')
      .useContext(mockThemeContext),
  useBreakpoints: () => ({gtMobile: mockLarge}),
  utils: {alpha: (color: string, opacity: number) => mockAlpha(color, opacity)},
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () =>
    jest
      .requireActual<typeof import('react')>('react')
      .useContext(mockInsetsContext),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockSession}),
}))
jest.mock('#/state/shell/shellLayout', () => ({
  useShellHeaderLayout: () => ({onLayout: mockLayout}),
}))
jest.mock('#/view/com/util/MainScrollProvider', () => ({
  useHomeHeaderTransform: () => mockHeaderTransform,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => mockHaptics}))
jest.mock('@react-navigation/native', () => ({useNavigation: () => mockNav}))
jest.mock('#/state/events', () => ({
  emitSoftReset: () => mockTrace.push(['reset']),
}))
jest.mock('#/lib/constants', () => ({
  HITSLOP_10: {top: 10, right: 10, bottom: 10, left: 10},
}))
jest.mock('#/components/Layout', () => ({
  CENTER_COLUMN_WIDTH: 550,
  BUTTON_VISUAL_ALIGNMENT_OFFSET: 4,
  Header: {
    Outer: (props: Captured) => {
      mockOuter.push(props)
      return mockCreateElement(MockView, {}, props.children as ReactElement)
    },
    Slot: (props: Captured) => {
      mockSlots.push(props)
      return mockCreateElement(MockView, {}, props.children as ReactElement)
    },
    MenuButton: (props: Captured) => {
      mockMenu.push(props)
      return mockCreateElement(MockView, {testID: 'menu'})
    },
  },
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (props: Captured) => {
      mockAnimated.push(props)
      return mockCreateElement(
        MockView,
        {testID: 'animated-header'},
        props.children as ReactElement,
      )
    },
  },
}))
jest.mock('expo-linear-gradient', () => ({
  LinearGradient: (props: Captured) => {
    const R = jest.requireActual<typeof import('react')>('react')
    R.useEffect(() => {
      mockMounts++
      return () => {
        mockUnmounts++
      }
    }, [])
    mockGradients.push(props)
    return mockCreateElement(MockView, {testID: 'gradient'})
  },
}))
jest.mock('#/lib/custom-animations/PressableScale', () => ({
  PressableScale: (props: Captured) => {
    mockScale.push(props)
    return mockCreateElement(MockView, {}, props.children as ReactElement)
  },
}))
jest.mock('#/view/icons/Logo', () => ({
  Logo: (props: Captured) => {
    mockLogo.push(props)
    return null
  },
}))
jest.mock('#/components/Link', () => ({
  Link: (props: Captured) => {
    mockLink.push(props)
    return mockCreateElement(
      MockView,
      {testID: props.testID as string},
      props.children as ReactElement,
    )
  },
}))
jest.mock('#/components/Button', () => ({ButtonIcon: () => null}))
jest.mock('#/components/icons/SvgIconHashtag', () => ({
  Hashtag_Stroke2_Corner0_Rounded: () => null,
}))
const i18n = setupI18n({
  locale: 'de',
  messages: {de: {'/5HcOy': 'Feeds ansehen DE'}},
})
const child = mockCreateElement(MockView, {testID: 'child'})
const anchor = mockCreateElement(MockView, {testID: 'anchor'})
const props: Props = {children: child, tabBarAnchor: anchor}
const expectedLocations = Array.from({length: 11}, (_, i) => i / 10)
const expectedOpacity = expectedLocations.map(x => {
  const end = Math.exp(-4)
  return (Math.exp(-4 * x * x) - end) / (1 - end)
})
beforeEach(() => {
  mockNative = true
  mockGlass = false
  mockDev = false
  mockSession = true
  mockLarge = false
  mockInsets = {top: 24, bottom: 0, left: 0, right: 0}
  mockTheme = {name: 'light', atoms: {bg: {backgroundColor: '#fff'}}}
  mockTapFailure = undefined
  mockMounts = mockUnmounts = 0
  mockTrace.length =
    mockGradients.length =
    mockAnimated.length =
    mockMenu.length =
    mockSlots.length =
    mockOuter.length =
    mockScale.length =
    mockLogo.length =
    mockLink.length =
      0
})

describe('mobile Home header', () => {
  const Component = HomeHeaderLayoutMobile
  const cases = Array.from({length: 32}, (_, i) => ({
    native: Boolean(i & 1),
    glass: Boolean(i & 2),
    dev: Boolean(i & 4),
    session: Boolean(i & 8),
    large: Boolean(i & 16),
  }))
  const element = (p: Props = props) =>
    mockCreateElement(
      mockThemeContext.Provider,
      {value: mockTheme},
      mockCreateElement(
        mockInsetsContext.Provider,
        {value: mockInsets},
        mockCreateElement(
          I18nProvider,
          {i18n},
          mockCreateElement(Component, p),
        ),
      ),
    )
  test.each(cases)(
    'preserves fade, platform layout and navigation $native $glass $dev $session $large',
    ({native, glass, dev, session, large}) => {
      mockNative = native
      mockGlass = glass
      mockDev = dev
      mockSession = session
      mockLarge = large
      const result = render(element())
      expect(result.getByTestId('animated-header')).toBeTruthy()
      expect(result.getByTestId('menu')).toBeTruthy()
      expect(result.getByTestId('child')).toBeTruthy()
      expect(result.queryByTestId('anchor')).toBeNull()
      const width = large
        ? [mockAtoms.w_full, mockAtoms.self_center, {maxWidth: 550}]
        : {left: 0, right: 0}
      const animated = mockAnimated.at(-1)!
      expect(animated.style).toEqual([
        mockAtoms.fixed,
        mockAtoms.z_10,
        mockTheme.atoms.bg,
        {top: 0},
        width,
        native ? {paddingTop: 24} : false,
        mockHeaderTransform,
      ])
      expect(animated.onLayout).toBe(mockLayout)
      expect(mockOuter[0].noBottomBorder).toBe(true)
      expect(mockMenu).toEqual([{}])
      expect(mockScale[0].targetScale).toBe(0.9)
      expect(mockLogo).toEqual([{width: 30}])
      if (native && !glass) {
        expect(result.getByTestId('gradient')).toBeTruthy()
        const gradient = mockGradients.at(-1)!
        expect(gradient).toEqual({
          pointerEvents: 'none',
          style: [mockAtoms.fixed, mockAtoms.z_10, {top: 0, height: 48}, width],
          start: [0.5, 0],
          end: [0.5, 1],
          colors: expectedOpacity.map(opacity => mockAlpha('#fff', opacity)),
          locations: expectedLocations,
        })
        expect((gradient.style as unknown[])[3]).toBe(
          (animated.style as unknown[])[4],
        )
      } else {
        expect(result.queryByTestId('gradient')).toBeNull()
        expect(mockGradients).toEqual([])
      }
      expect((mockScale[0].onPress as () => void)()).toBeUndefined()
      expect(mockTrace).toEqual(
        dev ? [['navigate', false, 'Debug']] : [['tap', true], ['reset']],
      )
      if (session) {
        expect(result.getByTestId('viewHeaderHomeFeedPrefsBtn')).toBeTruthy()
        expect(mockLink[0]).toMatchObject({
          to: {screen: 'Feeds'},
          hitSlop: {top: 10, right: 10, bottom: 10, left: 10},
          label: 'Feeds ansehen DE',
          size: 'small',
          variant: 'ghost',
          color: 'secondary',
          shape: 'square',
          style: [
            mockAtoms.justify_center,
            {marginRight: -4},
            mockAtoms.bg_transparent,
          ],
        })
        expect((mockLink[0].onPress as () => void)()).toBeUndefined()
        expect(mockTrace.at(-1)).toEqual([
          'metric',
          true,
          'nav:click',
          {item: 'feeds', surface: 'topBar'},
        ])
      } else {
        expect(result.queryByTestId('viewHeaderHomeFeedPrefsBtn')).toBeNull()
        expect(mockSlots[1].children).toBe(false)
      }
    },
  )
  test('preserves native gradient-array and style identities and the Android theme remount', () => {
    const result = render(element())
    const first = mockGradients.at(-1)!
    const firstHeader = mockAnimated.at(-1)!
    expect(mockMounts).toBe(1)
    result.rerender(
      element({
        ...props,
        children: mockCreateElement(MockView, {testID: 'changed'}),
      }),
    )
    expect(mockAnimated.at(-1)?.style).toBe(firstHeader.style)
    expect(mockGradients.at(-1)?.colors).toBe(first.colors)
    expect(mockGradients.at(-1)?.locations).toBe(first.locations)
    mockInsets = {...mockInsets, top: 32}
    result.rerender(element())
    const taller = mockGradients.at(-1)!
    expect(taller.colors).toBe(first.colors)
    expect(taller.locations).toBe(first.locations)
    expect(taller.start).toBe(first.start)
    expect(taller.end).toBe(first.end)
    expect((taller.style as unknown[])[2]).toEqual({top: 0, height: 64})
    expect(mockMounts).toBe(1)
    mockTheme = {...mockTheme, atoms: {bg: {backgroundColor: '#222'}}}
    result.rerender(element())
    expect(mockGradients.at(-1)?.colors).toEqual(
      expectedOpacity.map(opacity => mockAlpha('#222', opacity)),
    )
    expect(mockGradients.at(-1)?.colors).not.toBe(first.colors)
    expect(mockGradients.at(-1)?.locations).toBe(first.locations)
    expect(mockMounts).toBe(1)
    mockTheme = {...mockTheme, name: 'dark'}
    result.rerender(element())
    expect(mockMounts).toBe(2)
    expect(mockUnmounts).toBe(1)
  })
  test('propagates a raw haptic failure before soft reset', () => {
    render(element())
    const failure = new Error('haptic failed')
    mockTapFailure = failure
    expect(() => (mockScale[0].onPress as () => void)()).toThrow(failure)
    expect(mockTrace).toEqual([['tap', true]])
  })
})
