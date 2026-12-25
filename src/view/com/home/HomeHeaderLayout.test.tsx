import {createElement as mockCreateElement, type ReactElement} from 'react'
import {jsx} from 'react/jsx-runtime'
import {View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {type HomeHeaderLayout} from './HomeHeaderLayout'

type Props = React.ComponentProps<typeof HomeHeaderLayout>
let mockLarge = true
let mockSession = true
let mockVariant = 'normal'
let mockMobileProps: Record<string | symbol, unknown> | undefined
const mockCenters: Record<string, unknown>[] = []
const mockLink: Record<string, unknown>[] = []
const mockLogo: Record<string, unknown>[] = []
const mockIcon: Record<string, unknown>[] = []
const mockTrace: unknown[][] = []
const mockOnLayout = (event: unknown) => mockTrace.push(['layout', event])
const mockAx = {
  metric(this: unknown, event: string, payload: unknown) {
    mockTrace.push(['metric', this === mockAx, event, payload])
  },
}
const mockAtoms = {
  flex_row: {flexDirection: 'row'},
  align_center: {alignItems: 'center'},
  pt_md: {paddingTop: 8},
  flex_1: {flex: 1},
  justify_center: {justifyContent: 'center'},
  sticky: {position: 'sticky'},
  z_10: {zIndex: 10},
}
const mockBg = {backgroundColor: '#abc'}
const mockGutters = {paddingHorizontal: 6}
const mockMobile = (props: Record<string | symbol, unknown>) => {
  mockMobileProps = props
  return mockCreateElement(
    MockView,
    {testID: 'mobile'},
    props.children as ReactElement,
  )
}
jest.mock('#/view/com/home/HomeHeaderLayoutMobile', () => ({
  get HomeHeaderLayoutMobile() {
    return mockMobile
  },
  get make() {
    return mockMobile
  },
}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useBreakpoints: () => ({gtMobile: mockLarge}),
  useTheme: () => ({atoms: {bg: mockBg}}),
  useGutters: (value: unknown) => {
    mockTrace.push(['gutters', value])
    return mockGutters
  },
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockSession}),
}))
jest.mock('#/state/shell/shell-layout', () => ({
  useShellHeaderLayout: () => ({onLayout: mockOnLayout}),
}))
jest.mock('#/view/icons/useLogoVariant', () => ({
  useLogoVariant: () => mockVariant,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/lib/constants', () => ({
  HITSLOP_10: {top: 10, left: 10, right: 10, bottom: 10},
}))
jest.mock('#/components/Layout', () => ({
  Center: (props: Record<string, unknown>) => {
    mockCenters.push(props)
    return mockCreateElement(MockView, {}, props.children as ReactElement)
  },
}))
jest.mock('#/components/Link', () => ({
  Link: (props: Record<string, unknown>) => {
    mockLink.push(props)
    return mockCreateElement(
      MockView,
      {testID: 'feed-link'},
      props.children as ReactElement,
    )
  },
}))
jest.mock('#/view/icons/Logo', () => ({
  Logo: (props: Record<string, unknown>) => {
    mockLogo.push(props)
    return null
  },
}))
jest.mock('#/components/Button', () => ({
  ButtonIcon: (props: Record<string, unknown>) => {
    mockIcon.push(props)
    return null
  },
}))
jest.mock('#/components/icons/SvgIconHashtag', () => ({
  Hashtag_Stroke2_Corner0_Rounded: () => null,
}))
const i18n = setupI18n({
  locale: 'de',
  messages: {de: {'/5HcOy': 'Feeds ansehen DE'}},
})
const child = mockCreateElement(MockView, {testID: 'child'})
const anchor = mockCreateElement(MockView, {testID: 'anchor'})
beforeEach(() => {
  mockLarge = true
  mockSession = true
  mockVariant = 'normal'
  mockMobileProps = undefined
  mockCenters.length =
    mockLink.length =
    mockLogo.length =
    mockIcon.length =
    mockTrace.length =
      0
})
const readMobile = () => mockMobileProps
const Web = (props: Props) => {
  const mod = jest.requireActual<typeof import('./HomeHeaderLayout')>(
    './HomeHeaderLayout.web.res.js',
  )
  return jsx(mod.HomeHeaderLayout, props)
}
test('native layout remains the exact mobile function alias', () => {
  const mod = jest.requireActual<typeof import('./HomeHeaderLayout')>(
    './HomeHeaderLayout.res.js',
  )
  expect(mod.HomeHeaderLayout).toBe(mockMobile)
})
describe('web Home layout', () => {
  const Component = Web
  const cases = [false, true].flatMap(large =>
    [false, true].flatMap(session =>
      ['normal', 'kawaii'].flatMap(variant =>
        [null, undefined, anchor].map(tabBarAnchor => ({
          large,
          session,
          variant,
          tabBarAnchor,
        })),
      ),
    ),
  )
  test.each(cases)(
    'preserves platform layout and raw anchor $large $session $variant',
    ({large, session, variant, tabBarAnchor}) => {
      mockLarge = large
      mockSession = session
      mockVariant = variant
      const symbol = Symbol('raw')
      const raw = {
        children: child,
        tabBarAnchor,
        extra: 'forwarded',
        [symbol]: 42,
      }
      const result = render(
        mockCreateElement(I18nProvider, {i18n}, jsx(Component, raw)),
      )
      expect(result.getByTestId('child')).toBeTruthy()
      if (!large) {
        expect(result.getByTestId('mobile')).toBeTruthy()
        expect(readMobile()?.children).toBe(child)
        expect(readMobile()?.tabBarAnchor).toBe(tabBarAnchor)
        expect(readMobile()?.extra).toBe('forwarded')
        expect(readMobile()?.[symbol]).toBe(42)
        expect(mockCenters).toEqual([])
        expect(mockTrace).toEqual([])
        return
      }
      expect(result.queryByTestId('mobile')).toBeNull()
      expect(result.queryByTestId('anchor') !== null).toBe(
        tabBarAnchor === anchor,
      )
      expect(mockTrace).toEqual([['gutters', [0, 'base']]])
      const sticky = mockCenters.at(-1)
      expect(sticky?.style).toEqual([
        mockAtoms.sticky,
        mockAtoms.z_10,
        mockAtoms.align_center,
        mockBg,
        {top: 0},
      ])
      expect(sticky?.onLayout).toBe(mockOnLayout)
      expect(sticky?.children).toBe(child)
      if (session) {
        expect(result.getByTestId('feed-link')).toBeTruthy()
        expect(mockLogo).toEqual([{width: variant === 'kawaii' ? 60 : 28}])
        expect(mockLink[0]).toMatchObject({
          to: '/feeds',
          hitSlop: {top: 10, left: 10, right: 10, bottom: 10},
          label: 'Feeds ansehen DE',
          size: 'small',
          variant: 'ghost',
          color: 'secondary',
          shape: 'square',
          style: [mockAtoms.justify_center],
        })
        expect(mockIcon[0]).toMatchObject({size: 'lg'})
        const press = mockLink[0].onPress as () => void
        expect(press()).toBeUndefined()
        expect(mockTrace.at(-1)).toEqual([
          'metric',
          true,
          'nav:click',
          {item: 'feeds', surface: 'topBar'},
        ])
      } else {
        expect(result.queryByTestId('feed-link')).toBeNull()
        expect(mockLink).toEqual([])
        expect(mockLogo).toEqual([])
      }
    },
  )
})
