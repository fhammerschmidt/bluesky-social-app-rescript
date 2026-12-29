import {
  type PropsWithChildren,
  type ReactNode,
  useRef as mockUseRef,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ProfileHeaderShell} from './ProfileHeaderShell'

type Props = Parameters<typeof ProfileHeaderShell>[0]
let mockIos = true
let mockWide = false
let mockSelf = false
let mockLive: {
  isActive: boolean
  embed?: {external: {uri: string}}
  record: object
}
let mockBlur = false
let mockNoOverride = false
let mockCanBack = true
const mockTrace: unknown[][] = []
const mockRefIds = new Map<unknown, number>()
const mockBanner = jest.fn((_p: Record<string, unknown>) => {})
const mockAvi = jest.fn((_p: Record<string, unknown>) => {})
const mockBack = jest.fn((_p: Record<string, unknown>) => {})
const mockAvatar = jest.fn((_p: Record<string, unknown>) => {})
const mockUserBanner = jest.fn((_p: Record<string, unknown>) => {})
const mockLabels = jest.fn((_p: Record<string, unknown>) => {})
const mockAlerts = jest.fn((_p: Record<string, unknown>) => {})
const mockEdit = jest.fn((_p: Record<string, unknown>) => {})
const mockLiveDialog = jest.fn((_p: Record<string, unknown>) => {})
const mockOpen = jest.fn((p: Record<string, unknown>) => {
  mockTrace.push(['lightbox', p])
})
const mockUi = jest.fn((name: string) => ({
  blur: mockBlur,
  noOverride: mockNoOverride,
  name,
}))
const mockMetric = jest.fn((name: string, p: unknown) =>
  mockTrace.push(['metric', name, p]),
)
const mockTap = jest.fn(() => mockTrace.push(['tap']))
const mockControl = {open: () => mockTrace.push(['open-live'])}
const mockNavState = {routeNames: ['Home']}
const mockAction = {type: 'NAVIGATE', payload: {name: 'Home'}}
const mockNavigation = {
  canGoBack: () => {
    mockTrace.push(['canGoBack'])
    return mockCanBack
  },
  goBack: () => mockTrace.push(['goBack']),
  getState: () => {
    mockTrace.push(['getState'])
    return mockNavState
  },
  dispatch: (action: unknown) => mockTrace.push(['dispatch', action]),
}
const mockHome = jest.fn((state: unknown, mode: unknown) => {
  mockTrace.push(['home', state, mode])
  return mockAction
})
const mockAnalytics = {metric: mockMetric}
const mockHaptics = {tap: mockTap}
const mockLightbox = {openLightbox: mockOpen}
const mockSelfAccount = {did: 'did:plc:owner'}

jest.mock('#/env', () => ({
  get IS_IOS() {
    return mockIos
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => ({
    atoms: {bg: {backgroundColor: '#fff'}},
    palette: {negative_500: '#b00'},
  }),
  useBreakpoints: () => ({gtMobile: mockWide}),
  platform: ({web, default: other}: {web: number; default: number}) =>
    mockIos ? other : web,
  utils: {alpha: (color: string, a: number) => color + ':' + String(a)},
}))
jest.mock('@bsky.app/alf', () => ({
  utils: {alpha: (color: string, a: number) => color + ':' + String(a)},
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockSelf ? mockSelfAccount : null}),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => mockHaptics}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/lib/routes/NavigationActions', () => ({
  getHomeNavigationAction: (s: unknown, m: unknown) => mockHome(s, m),
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => ({top: 30, bottom: 0}),
}))
jest.mock('#/components/Lightbox/lightboxState', () => ({
  useLightboxControls: () => mockLightbox,
}))
jest.mock('#/features/liveNow', () => ({useActorStatus: () => mockLive}))
jest.mock('#/features/liveNow/liveNowState', () => ({
  useActorStatus: () => mockLive,
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: ({children}: PropsWithChildren) => {
      'use no memo'
      return <MockView>{children}</MockView>
    },
  },
  useAnimatedRef: () => {
    const ref = mockUseRef<(() => null) | null>(null)
    if (!ref.current) {
      ref.current = () => null
      mockRefIds.set(ref.current, mockRefIds.size)
    }
    return ref.current
  },
}))
jest.mock('./GrowableBanner', () => {
  const C = ({
    children,
    backButton,
    ...props
  }: PropsWithChildren<{backButton?: ReactNode}> & Record<string, unknown>) => {
    'use no memo'
    mockBanner(props)
    return (
      <MockView>
        {children}
        {backButton}
      </MockView>
    )
  }
  return {GrowableBanner: C, make: C}
})
jest.mock('./GrowableAvatar', () => {
  const C = ({
    children,
    ...props
  }: PropsWithChildren<Record<string, unknown>>) => {
    'use no memo'
    mockAvi(props)
    return <MockView>{children}</MockView>
  }
  return {GrowableAvatar: C, make: C}
})
jest.mock('./StatusBarShadow', () => {
  const C = () => {
    'use no memo'
    return <MockText>SHADOW</MockText>
  }
  return {StatusBarShadow: C, make: C}
})
jest.mock('#/view/com/util/LoadingPlaceholder', () => {
  const C = () => {
    'use no memo'
    return <MockText>LOADING</MockText>
  }
  return {LoadingPlaceholder: C, make: C}
})
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (p: Record<string, unknown>) => {
    'use no memo'
    mockAvatar(p)
    return <MockText>AVATAR</MockText>
  },
}))
jest.mock('#/view/com/util/UserBanner', () => {
  const component = (p: Record<string, unknown>) => {
    'use no memo'
    mockUserBanner(p)
    return <MockText>BANNER</MockText>
  }
  return {UserBanner: component, make: component}
})
jest.mock('#/components/icons/SvgIconArrow', () => ({
  ArrowLeft_Stroke2_Corner0_Rounded: () => {
    'use no memo'
    return <MockText>ARROW</MockText>
  },
}))
jest.mock('#/components/moderation/LabelsOnMe', () => ({
  LabelsOnMe: (p: Record<string, unknown>) => {
    'use no memo'
    mockLabels(p)
    return <MockText>LABELS</MockText>
  },
}))
jest.mock('#/components/moderation/ProfileHeaderAlerts', () => ({
  ProfileHeaderAlerts: (p: Record<string, unknown>) => {
    'use no memo'
    mockAlerts(p)
    return <MockText>ALERTS</MockText>
  },
}))
jest.mock('#/features/liveNow/components/LiveIndicator', () => {
  const C = () => {
    'use no memo'
    return <MockText>LIVE</MockText>
  }
  return {LiveIndicator: C, make: C}
})
jest.mock('#/features/liveNow/components/EditLiveDialog', () => {
  const C = (p: Record<string, unknown>) => {
    'use no memo'
    mockEdit(p)
    return <MockText>EDIT</MockText>
  }
  return {EditLiveDialog: C, make: C}
})
jest.mock('#/features/liveNow/components/LiveStatusDialog', () => {
  const C = (p: Record<string, unknown>) => {
    'use no memo'
    mockLiveDialog(p)
    return <MockText>LIVE-DIALOG</MockText>
  }
  return {LiveStatusDialog: C, make: C}
})
jest.mock('#/components/Button', () => ({
  Button: ({
    children,
    ...props
  }: {children: (i: {hovered: boolean}) => ReactNode} & Record<
    string,
    unknown
  >) => {
    'use no memo'
    mockBack(props)
    return (
      <MockPressable
        testID={props.testID as string}
        accessibilityLabel={props.label as string}
        accessibilityHint=""
        onPress={props.onPress as () => void}>
        {children({hovered: true})}
      </MockPressable>
    )
  },
}))

const profile = {
  did: 'did:plc:owner',
  handle: 'owner.test',
  avatar: 'https://example.test/avi.jpg',
  banner: 'https://example.test/banner.jpg',
  labels: [],
  [Symbol('opaque')]: true,
} as unknown as Props['profile']
const moderation = {ui: mockUi} as unknown as Props['moderation']
const configs = [
  {
    labeler: false,
    placeholder: false,
    blur: false,
    noOverride: false,
    active: false,
    self: false,
    wide: false,
    ios: true,
    hide: false,
  },
  {
    labeler: true,
    placeholder: false,
    blur: false,
    noOverride: false,
    active: false,
    self: false,
    wide: true,
    ios: false,
    hide: false,
  },
  {
    labeler: false,
    placeholder: false,
    blur: true,
    noOverride: true,
    active: false,
    self: false,
    wide: false,
    ios: true,
    hide: false,
  },
  {
    labeler: false,
    placeholder: false,
    blur: true,
    noOverride: false,
    active: false,
    self: false,
    wide: false,
    ios: true,
    hide: false,
  },
  {
    labeler: false,
    placeholder: false,
    blur: false,
    noOverride: false,
    active: true,
    self: true,
    wide: false,
    ios: true,
    hide: false,
  },
  {
    labeler: false,
    placeholder: false,
    blur: false,
    noOverride: false,
    active: true,
    self: false,
    wide: false,
    ios: true,
    hide: false,
  },
  {
    labeler: false,
    placeholder: true,
    blur: false,
    noOverride: false,
    active: false,
    self: false,
    wide: false,
    ios: true,
    hide: true,
  },
]
async function cases(C: typeof ProfileHeaderShell, locale: 'en' | 'de') {
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
  const results: unknown[] = []
  for (const config of configs) {
    jest.clearAllMocks()
    mockTrace.length = 0
    mockRefIds.clear()
    mockIos = config.ios
    mockWide = config.wide
    mockSelf = config.self
    mockBlur = config.blur
    mockNoOverride = config.noOverride
    mockCanBack = true
    mockLive = {
      isActive: config.active,
      embed: config.active
        ? {external: {uri: 'https://example.test/live'}}
        : undefined,
      record: {},
    }
    const p = {
      ...profile,
      associated: config.labeler ? {labeler: true} : undefined,
    } as typeof profile
    const view = () => (
      <I18nProvider i18n={i18n}>
        <C
          profile={p}
          moderation={moderation}
          hideBackButton={config.hide}
          isPlaceholderProfile={config.placeholder}>
          <MockText>CONTENT</MockText>
        </C>
      </I18nProvider>
    )
    const tree = await renderAsync(view())
    expect(!!tree.queryByText('SHADOW')).toBe(!config.wide)
    expect(!!tree.queryByText('LOADING')).toBe(config.placeholder)
    expect(!!tree.queryByText('ALERTS')).toBe(
      !config.self && !config.placeholder,
    )
    expect(!!tree.queryByText('LABELS')).toBe(
      config.self && !config.placeholder,
    )
    expect(!!tree.queryByText('LIVE')).toBe(config.active)
    expect(!!tree.queryByText('EDIT')).toBe(config.active && config.self)
    expect(!!tree.queryByText('LIVE-DIALOG')).toBe(
      config.active && !config.self,
    )
    const banner = mockBanner.mock.lastCall![0]
    expect(mockRefIds.get(banner.bannerRef)).toBe(1)
    expect(mockAvatar.mock.lastCall![0].size).toBe(config.active ? 88 : 90)
    expect(mockAvatar.mock.lastCall![0].type).toBe(
      config.labeler ? 'labeler' : 'user',
    )
    if (!config.placeholder)
      expect(mockUserBanner.mock.lastCall![0].type).toBe(
        config.labeler ? 'labeler' : 'default',
      )
    if (config.active) {
      const dialog = (config.self ? mockEdit : mockLiveDialog).mock.lastCall![0]
      expect(dialog.status).toBe(mockLive)
      expect(dialog.embed).toBe(mockLive.embed)
      if (!config.self) expect(dialog.profile).toBe(p)
      expect(mockTrace).toEqual([
        ['metric', 'live:view:profile', {subject: p.did}],
      ])
    }
    if (config.hide)
      expect(tree.queryByTestId('profileHeaderBackBtn')).toBeNull()
    else {
      await fireEventAsync.press(tree.getByTestId('profileHeaderBackBtn'))
      mockCanBack = false
      await fireEventAsync.press(tree.getByTestId('profileHeaderBackBtn'))
      expect(mockHome).toHaveBeenLastCalledWith(mockNavState, 'navigate')
      expect(mockTrace.slice(-4)).toEqual([
        ['canGoBack'],
        ['getState'],
        ['home', mockNavState, 'navigate'],
        ['dispatch', mockAction],
      ])
    }
    if (config.placeholder) expect(banner.onPress).toBeUndefined()
    else act(() => (banner.onPress as () => void)())
    await fireEventAsync.press(tree.getByTestId('profileHeaderAviButton'))
    if (config.active)
      expect(mockTrace.slice(-3)).toEqual([
        ['tap'],
        ['metric', 'live:card:open', {subject: p.did, from: 'profile'}],
        ['open-live'],
      ])
    const payloads = mockOpen.mock.calls.map(
      ([p]) =>
        p as {
          images: {
            uri: string
            thumbUri: string
            thumbRef: unknown
            thumbRect: null
            thumbDimensions: null
            dimensions: {width: number; height: number}
            type: string
          }[]
          index: number
        },
    )
    if (config.blur && config.noOverride) expect(payloads).toHaveLength(0)
    else {
      const expected = (config.placeholder ? 0 : 1) + (config.active ? 0 : 1)
      expect(payloads).toHaveLength(expected)
      for (const payload of payloads) {
        const img = payload.images[0]
        expect(img.thumbUri).toBe(img.uri)
        expect(img.thumbRect).toBeNull()
        expect(img.thumbDimensions).toBeNull()
        expect(mockRefIds.get(img.thumbRef)).toBe(img.type === 'image' ? 1 : 0)
        expect(img.dimensions).toEqual(
          img.type === 'image'
            ? {width: 3000, height: 1000}
            : {width: 1000, height: 1000},
        )
        if (img.type !== 'image')
          expect(img.type).toBe(config.labeler ? 'rect-avi' : 'circle-avi')
      }
    }
    const moderationCalls = mockUi.mock.calls.map(([name]) => name)
    await tree.rerenderAsync(view())
    expect(mockBanner.mock.lastCall![0].onPress).toBe(banner.onPress)
    expect(
      mockMetric.mock.calls.filter(([name]) => name === 'live:view:profile'),
    ).toHaveLength(config.active ? 1 : 0)
    const trace = mockTrace.map(item =>
      item[0] === 'lightbox'
        ? [
            'lightbox',
            (item[1] as (typeof payloads)[number]).images.map(img => ({
              ...img,
              thumbRef: mockRefIds.get(img.thumbRef),
            })),
          ]
        : item,
    )
    results.push({
      trace,
      moderation: moderationCalls,
      text: JSON.stringify(tree.toJSON()),
      banner: banner.testID,
      label: banner.label,
      avatar: mockAvatar.mock.lastCall![0].type,
    })
    await tree.unmountAsync()
  }
  return results
}
test.each(['en', 'de'] as const)(
  'profile shell native/web back action, guarded image lightbox, live and placeholder behavior (%s)',
  async locale => {
    await cases(ProfileHeaderShell, locale)
  },
)
