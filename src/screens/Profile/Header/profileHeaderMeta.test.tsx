import {type PropsWithChildren, useRef as mockUseRef} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {AccordionAnimation} from '#/lib/custom-animations/AccordionAnimation'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ProfileHeaderDisplayName} from './DisplayName'
import {ProfileHeaderHandle} from './Handle'
import {ProfileHeaderMetrics} from './ProfileHeaderMetrics'
import {ProfileHeaderSuggestedFollows} from './SuggestedFollows'

let mockIos = true
let mockWeb = false
let mockWide = false
let mockBlur = false
const mockUi = jest.fn((_name: string) => ({blur: mockBlur}))
const mockBadges = jest.fn((_p: Record<string, unknown>) => {})
const mockNewskie = jest.fn((_p: Record<string, unknown>) => {})
const mockLinks = jest.fn((_p: Record<string, unknown>) => {})
const mockText = jest.fn((_p: Record<string, unknown>) => {})
const mockGrid = jest.fn((_p: Record<string, unknown>) => {})
const mockAnimated = jest.fn((_p: Record<string, unknown>) => {})
const mockTiming = jest.fn((v: number, _options: unknown) => v)
const mockEntry = jest.fn((duration: number) => ({enter: duration}))
const mockExit = jest.fn((duration: number) => ({exit: duration}))
const mockDismiss = jest.fn((_did: string) => {})
const mockError = new Error('test')
const mockProfiles = [
  {actor: {did: 'did:plc:suggested', handle: 'suggested.test'}, recId: 'rec'},
]
const mockQuery = jest.fn((_p: {did: string}) => ({
  profiles: mockProfiles,
  onDismiss: mockDismiss,
  isLoading: false,
  error: mockError,
}))
jest.mock('#/env', () => ({
  get IS_IOS() {
    return mockIos
  },
  get IS_WEB() {
    return mockWeb
  },
  get IS_NATIVE() {
    return !mockWeb
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => ({
    atoms: {
      text: {color: '#111'},
      text_contrast_medium: {color: '#888'},
      bg_contrast_50: {backgroundColor: '#eee'},
    },
    palette: {contrast_200: '#aaa', contrast_600: '#777'},
  }),
  useBreakpoints: () => ({gtMobile: mockWide}),
  web: (value: unknown) => (mockWeb ? value : undefined),
}))
jest.mock('#/components/ProfileBadges', () => {
  const C = (props: Record<string, unknown>) => {
    'use no memo'
    mockBadges(props)
    return <MockText>BADGES</MockText>
  }
  return {ProfileBadges: C, make: C}
})
jest.mock('#/components/dialogs/NewskieDialog', () => {
  const C = (props: Record<string, unknown>) => {
    'use no memo'
    mockNewskie(props)
    return null
  }
  return {NewskieDialog: C, make: C}
})
jest.mock('#/components/Typography', () => ({
  Text: ({children, ...props}: PropsWithChildren<Record<string, unknown>>) => {
    'use no memo'
    mockText(props)
    return (
      <MockText testID={props.testID as string | undefined}>
        {children}
      </MockText>
    )
  },
}))
jest.mock('#/components/Link', () => ({
  InlineLinkText: ({
    children,
    ...props
  }: PropsWithChildren<Record<string, unknown>>) => {
    'use no memo'
    mockLinks(props)
    return (
      <MockView testID={props.testID as string | undefined}>
        {children}
      </MockView>
    )
  },
}))
jest.mock('#/state/queries/suggestedFollowsQueries', () => ({
  useSuggestedFollowsByActorWithDismiss: (p: {did: string}) => mockQuery(p),
}))
jest.mock('#/components/FeedInterstitials', () => ({
  ProfileGrid: (props: Record<string, unknown>) => {
    'use no memo'
    mockGrid(props)
    return <MockText>GRID</MockText>
  },
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: ({
      children,
      ...props
    }: PropsWithChildren<Record<string, unknown>>) => {
      'use no memo'
      mockAnimated(props)
      return <MockView>{children}</MockView>
    },
  },
  useSharedValue: <T,>(v: T) => {
    const ref = mockUseRef({
      value: v,
      get: () => ref.current.value,
      set: (x: T) => {
        ref.current.value = x
      },
    })
    return ref.current
  },
  useAnimatedStyle: (fn: () => unknown) => fn(),
  Easing: {cubic: 'cubic', out: (e: unknown) => ({out: e})},
  withTiming: (v: number, options: unknown) => mockTiming(v, options),
  FadeInUp: {duration: (d: number) => mockEntry(d)},
  FadeOutUp: {duration: (d: number) => mockExit(d)},
}))

const profile = {
  did: 'did:plc:owner',
  handle: 'NAME.test',
  displayName: '  Name ✓  ',
  pronouns: ' they/them  ',
  viewer: {followedBy: 'at://follows/1'},
  followersCount: 1250,
  followsCount: 1,
  postsCount: 14000,
  [Symbol('unknown')]: true,
} as unknown as Parameters<typeof ProfileHeaderHandle>[0]['profile']
const moderation = {ui: mockUi} as unknown as Parameters<
  typeof ProfileHeaderHandle
>[0]['moderation']
type metaComponents = {
  Name: typeof ProfileHeaderDisplayName
  Handle: typeof ProfileHeaderHandle
  Metrics: typeof ProfileHeaderMetrics
}
const port = {
  Name: ProfileHeaderDisplayName,
  Handle: ProfileHeaderHandle,
  Metrics: ProfileHeaderMetrics,
}
async function metaCases(
  {Name, Handle, Metrics}: metaComponents,
  locale: 'en' | 'de',
) {
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
  const trace: unknown[] = []
  for (const config of [
    {
      profile,
      blur: false,
      wide: false,
      web: false,
      disabled: undefined,
      shows: true,
      calls: ['displayName', 'profileView'],
    },
    {
      profile: {
        ...profile,
        viewer: {...profile.viewer, blocking: 'at://blocked/1'},
      },
      blur: false,
      wide: true,
      web: true,
      disabled: true,
      shows: false,
      calls: ['displayName'],
    },
    {
      profile: {...profile, viewer: {...profile.viewer, blockedBy: true}},
      blur: false,
      wide: false,
      web: false,
      disabled: false,
      shows: false,
      calls: ['displayName'],
    },
    {
      profile,
      blur: true,
      wide: false,
      web: false,
      disabled: false,
      shows: false,
      calls: ['displayName', 'profileView'],
    },
    {
      profile: {
        ...profile,
        pronouns: '  ',
        displayName: '',
        handle: 'handle.invalid',
        postsCount: 0,
        followersCount: NaN,
        followsCount: 0,
        viewer: undefined,
      },
      blur: false,
      wide: false,
      web: true,
      disabled: undefined,
      shows: false,
      calls: ['displayName'],
    },
    {
      profile: {
        ...profile,
        pronouns: undefined,
        displayName: undefined,
        followersCount: -0,
        followsCount: undefined,
        postsCount: 1,
      },
      blur: false,
      wide: true,
      web: false,
      disabled: undefined,
      shows: false,
      calls: ['displayName'],
    },
  ]) {
    jest.clearAllMocks()
    mockBlur = config.blur
    mockWide = config.wide
    mockWeb = config.web
    mockIos = !config.web
    const p = config.profile as typeof profile
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <Name profile={p} moderation={moderation} />
        <Handle
          profile={p}
          moderation={moderation}
          disableTaps={config.disabled}
        />
        <Metrics profile={p} />
      </I18nProvider>,
    )
    expect(mockUi.mock.calls.map(([p]) => p)).toEqual(config.calls)
    expect(mockBadges.mock.lastCall![0].profile).toBe(p)
    expect(mockNewskie.mock.lastCall![0].profile).toBe(p)
    expect(mockNewskie.mock.lastCall![0].disabled).toBe(config.disabled)
    expect(!!tree.queryByTestId('profileHeaderPronouns')).toBe(config.shows)
    if (config.shows) expect(tree.getByText('they/them')).toBeTruthy()
    expect(tree.getByTestId('profileHeaderDisplayName')).toBeTruthy()
    const links = mockLinks.mock.calls.map(([p]) => p)
    expect(links).toHaveLength(2)
    const segment = p.handle === 'handle.invalid' ? p.did : p.handle
    expect(links.map(p => p.to)).toEqual([
      '/profile/' + segment + '/followers',
      '/profile/' + segment + '/follows',
    ])
    trace.push({
      tree: tree.toJSON(),
      links,
      text: mockText.mock.calls.map(([p]) => p),
      moderation: mockUi.mock.calls,
    })
    await tree.unmountAsync()
  }
  return trace
}
test.each(['en', 'de'] as const)(
  'profile header sanitization, private pronouns guard and localized count labels (%s)',
  async locale => {
    await metaCases(port, locale)
  },
)
async function accordionCases(
  C: typeof AccordionAnimation,
  S: typeof ProfileHeaderSuggestedFollows,
  platform: 'ios' | 'android' | 'web',
) {
  jest.clearAllMocks()
  mockWeb = platform === 'web'
  mockIos = platform === 'ios'
  const hide = jest.fn()
  const view = (expanded: boolean) => (
    <S isExpanded={expanded} actorDid="did:plc:owner" onRequestHide={hide} />
  )
  const tree = await renderAsync(view(true))
  expect(mockQuery.mock.lastCall![0]).toEqual({did: 'did:plc:owner'})
  const grid = mockGrid.mock.lastCall![0]
  expect(grid.profiles).toBe(mockProfiles)
  expect(grid.error).toBe(mockError)
  expect(grid.onDismiss).toBe(mockDismiss)
  expect(grid.onRequestHide).toBe(hide)
  expect(grid.totalProfileCount).toBe(1)
  expect(grid.viewContext).toBe('profileHeader')
  act(() => {
    ;(grid.onDismiss as (did: string) => void)('did:plc:suggested')
    ;(grid.onRequestHide as () => void)()
  })
  expect(mockDismiss).toHaveBeenLastCalledWith('did:plc:suggested')
  expect(hide).toHaveBeenCalledTimes(1)
  const initial = mockAnimated.mock.lastCall![0]
  await tree.rerenderAsync(view(false))
  expect(!!tree.queryByText('GRID')).toBe(mockWeb)
  if (mockWeb) expect(mockGrid.mock.lastCall![0].isVisible).toBe(false)
  else {
    expect(mockEntry).toHaveBeenLastCalledWith(200)
    expect(mockExit).toHaveBeenLastCalledWith(100)
    expect(initial.pointerEvents).toBe(mockIos ? 'auto' : 'box-none')
  }
  await tree.unmountAsync()
  const a = await renderAsync(
    <C isExpanded duration={80} style={{width: 50}}>
      <MockText>custom</MockText>
    </C>,
  )
  const direct = mockAnimated.mock.lastCall![0]
  if (mockWeb) {
    const node = a
      .UNSAFE_getAllByType(MockView)
      .find(x => typeof x.props.onLayout === 'function')
    expect(node).toBeTruthy()
    const onLayout = node!.props.onLayout as (event: {
      nativeEvent: {layout: {height: number; width: number}}
    }) => void
    act(() => onLayout({nativeEvent: {layout: {height: 120, width: 50}}}))
    act(() => onLayout({nativeEvent: {layout: {height: 300, width: 50}}}))
    await a.rerenderAsync(
      <C isExpanded duration={80} style={{width: 50}}>
        <MockText>custom</MockText>
      </C>,
    )
    expect(mockTiming).toHaveBeenLastCalledWith(120, {
      duration: 80,
      easing: {out: 'cubic'},
    })
  } else {
    expect(mockEntry).toHaveBeenLastCalledWith(80)
    expect(mockExit).toHaveBeenLastCalledWith(40)
  }
  await a.unmountAsync()
  return {
    initial,
    direct,
    timing: mockTiming.mock.calls,
    entry: mockEntry.mock.calls,
    exit: mockExit.mock.calls,
  }
}
test.each(['ios', 'android', 'web'] as const)(
  'suggestions pass original callback identity and accordion platform behavior (%s)',
  async platform => {
    await accordionCases(
      AccordionAnimation,
      ProfileHeaderSuggestedFollows,
      platform,
    )
  },
)
