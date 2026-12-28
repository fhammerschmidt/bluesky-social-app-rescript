import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, render, screen} from '@testing-library/react-native'

import {FeaturedAppsInterstitial} from '#/screens/Atmosphere/ActivityTab/components/FeaturedAppsInterstitial'
import {type AtmosphereApp} from '#/screens/Atmosphere/AppsTab/useAtmosphereAppsQuery'

const mockMetric = jest.fn()
const mockGalleryFocus = {focusRef: jest.fn(), tabIndex: 0, onFocus: jest.fn()}
let mockIsPending = false
let mockApps: AtmosphereApp[] = []

jest.mock('#/analytics', () => ({
  useAnalytics: () => ({metric: mockMetric}),
}))
jest.mock('#/components/atmosphere/metrics/AtmosphereMetricsContext', () => ({
  useAtmosphereMetricContext: () => ({tab: 'combined', surface: 'tab'}),
}))
jest.mock('#/screens/Atmosphere/AppsTab/useAtmosphereAppsQuery', () => ({
  useAtmosphereFeaturedAppsQuery: () => ({
    data: mockIsPending ? undefined : mockApps,
    isPending: mockIsPending,
  }),
  useAtmosphereAppsQuery: () => ({
    data: Array.from({length: 97}, (_, i) => ({
      id: `app${i}`,
      title: `App ${i}`,
    })),
    isPending: false,
  }),
}))
jest.mock('#/components/atmosphere/apps/AtmosphereAppMetric', () => ({
  getAppMetric: ({position}: {position: number}) => ({
    position,
    hasSocialProof: false,
  }),
}))
jest.mock('expo-image', () => ({Image: () => null}))
jest.mock('#/components/atmosphere/apps/AppBanner', () => {
  const AppBanner = () => null
  return {AppBanner, make: AppBanner}
})
jest.mock('#/components/AvatarStack', () => {
  const AvatarStack = () => null
  return {AvatarStack, make: AvatarStack}
})
jest.mock('#/alf', () => ({
  atoms: new Proxy(
    {text_sm: {fontSize: 14}},
    {get: (target, key) => target[key as keyof typeof target] ?? {}},
  ),
  useTheme: () => ({
    atoms: new Proxy({}, {get: () => ({})}),
    palette: {primary_500: '#0085ff'},
  }),
  utils: {alpha: (color: string) => color},
  web: () => undefined,
  ThemeProvider: ({children}: {children: React.ReactNode}) => children,
}))
jest.mock('expo-linear-gradient', () => ({LinearGradient: () => null}))
jest.mock('react-native-reanimated', () => ({useReducedMotion: () => true}))
jest.mock('#/components/atmosphere/AppThemeProvider', () => {
  const AppThemeProvider = ({children}: {children: React.ReactNode}) => children
  return {AppThemeProvider, make: AppThemeProvider}
})
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => ({open: jest.fn()}),
}))
jest.mock('#/components/atmosphere/apps/AppDialog', () => {
  const AppDialog = () => null
  return {AppDialog, make: AppDialog}
})
jest.mock('#/components/Gallery/GenericGallery', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Bleed = ({children}: {children: React.ReactNode}) => children
  const root = ({
    children,
    testID,
  }: {
    children: React.ReactNode
    testID?: string
  }) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(View, {testID}, children)
  const Item = ({
    children,
  }: {
    children: (focus: typeof mockGalleryFocus) => React.ReactNode
  }) => children(mockGalleryFocus)
  return {
    Bleed,
    Root: root,
    Item,
    RootView$make: root,
    ItemView$make: Item,
    useItemCursorStyle: () => undefined,
  }
})
jest.mock('#/components/Gallery/Bleed', () => {
  const Mock = ({children}: {children: React.ReactNode}) => children
  return {Bleed: Mock, make: Mock}
})
jest.mock('#/components/Skeleton', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Block: View,
    Col: View,
    Text: View,
    Row: View,
    Circle: View,
    Box$make: View,
    Column$make: View,
    TextLine$make: View,
    RowView$make: View,
    Round$make: View,
  }
})
jest.mock('#/components/icons/SvgIconArrow', () => ({
  ArrowRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconWindow', () => ({
  Window_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/Typography', () => {
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {Text}
})
jest.mock('#/components/Button', () => {
  const {Pressable} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: ({
      children,
      label,
      testID,
      onPress,
      onFocus,
      tabIndex,
    }: {
      children:
        | React.ReactNode
        | ((state: {hovered: boolean; pressed: boolean}) => React.ReactNode)
      label: string
      testID?: string
      onPress: () => void
      onFocus?: () => void
      tabIndex?: -1 | 0
    }) => (
      <Pressable
        testID={testID}
        accessibilityRole="button"
        accessibilityLabel={label}
        accessibilityHint=""
        tabIndex={tabIndex}
        onFocus={onFocus}
        onPress={onPress}>
        {typeof children === 'function'
          ? children({hovered: false, pressed: false})
          : children}
      </Pressable>
    ),
    ButtonText: ({children}: {children: React.ReactNode}) => children,
    ButtonIcon: () => null,
  }
})

i18n.loadAndActivate({locale: 'en', messages: {}})

function renderInterstitial(onPressSeeMore?: () => void) {
  return render(
    <I18nProvider i18n={i18n}>
      <FeaturedAppsInterstitial onPressSeeMore={onPressSeeMore} />
    </I18nProvider>,
  )
}

const app: AtmosphereApp = {
  id: 'app',
  title: 'Test app',
  url: 'https://example.com/app',
  banner: 'https://example.com/bg.jpg',
  profile: {
    did: 'did:plc:6ayddqghxhciedbaofoxkcbs',
    handle: 'app.test',
    followersCount: 42,
    viewer: {
      knownFollowers: {
        count: 1,
        followers: [{did: 'did:plc:follower', handle: 'follower.test'}],
      },
    },
  },
}

/** Apps without profiles, so they don't add follower rows. */
function otherApps(count: number): AtmosphereApp[] {
  return Array.from({length: count}, (_, i) => ({
    id: `other${i}`,
    title: `Other app ${i}`,
  }))
}

beforeEach(() => {
  jest.clearAllMocks()
  mockIsPending = false
  // Eight featured apps, so the feed's half has four.
  mockApps = [app, ...otherApps(7)]
})

it('ends the carousel with a card that opens all apps', () => {
  const onPressSeeMore = jest.fn()
  renderInterstitial(onPressSeeMore)

  expect(screen.getByRole('heading')).toHaveTextContent('Featured apps')
  expect(screen.getByText('View more apps')).toBeTruthy()

  fireEvent.press(screen.getByRole('button', {name: 'View more apps'}))

  expect(onPressSeeMore).toHaveBeenCalledTimes(1)
  expect(mockMetric).toHaveBeenCalledWith(
    'atmosphere:interstitial:featuredApps:seeMore',
    {tab: 'combined', surface: 'tab'},
  )
})

it('shows the header but no end card while pending', () => {
  mockIsPending = true
  renderInterstitial(jest.fn())

  expect(screen.getByRole('heading')).toHaveTextContent('Featured apps')
  expect(screen.queryByRole('button')).toBeNull()
})

it('forwards gallery focus and attributes card metrics to the interstitial', () => {
  renderInterstitial()

  const card = screen.getByRole('button', {name: 'View details for Test app'})
  expect(card.props.tabIndex).toBe(0)
  fireEvent(card, 'focus')
  expect(mockGalleryFocus.onFocus).toHaveBeenCalledTimes(1)

  fireEvent.press(card)
  expect(mockMetric.mock.calls).toEqual([
    [
      'atmosphere:appCard:detailsOpened',
      {
        tab: 'combined',
        surface: 'tab',
        interstitial: 'featuredApps',
        position: 0,
        hasSocialProof: true,
      },
    ],
  ])
})

it('omits View all without a navigation callback', () => {
  renderInterstitial()

  expect(screen.getByRole('heading')).toHaveTextContent('Featured apps')
  expect(screen.queryByRole('button', {name: 'View more apps'})).toBeNull()
})

it('shows the first half of the featured apps', () => {
  mockApps = [app, ...otherApps(8)]
  renderInterstitial()

  expect(screen.getByText('Test app')).toBeTruthy()
  expect(screen.getByText('Other app 3')).toBeTruthy()
  expect(screen.queryByText('Other app 4')).toBeNull()
})

it('hides when its half has fewer than three apps', () => {
  mockApps = [app, ...otherApps(3)]
  renderInterstitial(jest.fn())

  expect(screen.queryByTestId('activityFeedFeaturedApps')).toBeNull()
})

it('hides an empty loaded interstitial', () => {
  mockApps = []
  renderInterstitial(jest.fn())

  expect(screen.queryByTestId('activityFeedFeaturedApps')).toBeNull()
})
