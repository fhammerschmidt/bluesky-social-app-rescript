import {type PropsWithChildren, type ReactElement} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import {ProfileHeaderLinks} from './components/ProfileLinks'
import {type ProfileLink} from './profileLinkTypes'

type Layout = {nativeEvent: {layout: {width: number; height: number}}}
type AnimatedProps = PropsWithChildren<{
  pointerEvents?: string
  onLayout: (event: Layout) => void
  entering?: unknown
  exiting?: unknown
  layout?: unknown
  style?: unknown
}>
const mockAnimated = jest.fn((_props: AnimatedProps) => {})
const mockPill = jest.fn((_props: Record<string, unknown>) => {})
const mockButton = jest.fn((_props: Record<string, unknown>) => {})
const mockPreview = jest.fn((_props: Record<string, unknown>) => {})
const mockReport = jest.fn((_props: Record<string, unknown>) => {})
const mockFocus = jest.fn((_effect: () => () => void) => {})
const mockFollow = jest.fn((_options: unknown) => {})
const mockTrace: unknown[][] = []
const mockMetric = jest.fn((name: string, props: unknown) => {
  mockTrace.push(['metric', name, props])
})
const mockTap = () => mockTrace.push(['tap'])
const mockLongPress = () => mockTrace.push(['longPress'])
const mockControl = {open: () => mockTrace.push(['preview-open'])}
const mockReportControl = {open: () => mockTrace.push(['report-open'])}
let mockNative = true
let mockSelf = false
let mockLinks: ProfileLink[] = []
jest.mock('#/alf', () => ({
  atoms: {
    flex_row: {flexDirection: 'row'},
    flex_wrap: {flexWrap: 'wrap'},
    align_center: {alignItems: 'center'},
    absolute: {position: 'absolute'},
  },
  useTheme: () => ({atoms: {text: {color: '#111'}}}),
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/lib/haptics/Haptics', () => ({
  useHaptics: () => ({tap: mockTap, longPress: mockLongPress}),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({
    currentAccount: mockSelf ? {did: 'did:plc:a'} : undefined,
  }),
}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/components/Link', () => ({
  useLink: (options: unknown) => {
    mockFollow(options)
    return {onPress: (event: unknown) => mockTrace.push(['follow', event])}
  },
}))
jest.mock('@react-navigation/native', () => ({
  useFocusEffect: (effect: () => () => void) => mockFocus(effect),
}))
jest.mock('#/components/moderation/ReportDialog', () => {
  const mock = {
    useReportDialogControl: () => mockReportControl,
    ReportDialog: (props: Record<string, unknown>) => {
      mockReport(props)
      return null
    },
  }
  return {...mock, make: mock.ReportDialog}
})
jest.mock('#/features/profileLinks/profileLinksState', () => ({
  useProfileViewLinks: () => mockLinks,
}))
jest.mock('./components/LinkHoverPreview', () => {
  const Preview = ({children}: PropsWithChildren) => children
  return {LinkHoverPreview: Preview, make: Preview}
})
jest.mock('./components/LinkPill', () => {
  const Pill = (props: Record<string, unknown>) => {
    'use no memo'
    mockPill(props)
    return <MockText>pill</MockText>
  }
  return {ProfileLinkPill: Pill, make: Pill}
})
jest.mock('./components/LinkPreviewSheet', () => {
  const Preview = (props: Record<string, unknown>) => {
    'use no memo'
    mockPreview(props)
    return null
  }
  return {LinkPreviewSheet: Preview, make: Preview}
})
jest.mock('#/components/Button', () => ({
  Button: ({
    children,
    ...props
  }: PropsWithChildren<{
    testID?: string
    onPress?: () => void
    label: string
  }>) => {
    'use no memo'
    mockButton(props)
    return (
      <MockPressable
        testID={props.testID}
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {children}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('react-native-reanimated', () => {
  const builder = (name: string) => ({
    duration: (duration: number) => ({
      name,
      duration,
      easing: (easing: unknown) => ({
        name,
        duration,
        easing,
        delay: (delay: number) => ({name, duration, easing, delay}),
      }),
    }),
  })
  const View = (props: AnimatedProps) => {
    'use no memo'
    mockAnimated(props)
    return (
      <MockView onLayout={props.onLayout} style={props.style as never}>
        {props.children}
      </MockView>
    )
  }
  return {
    __esModule: true,
    default: {View},
    Easing: {out: (x: unknown) => ['out', x], cubic: 'cubic'},
    LinearTransition: builder('linear'),
    FadeInDown: builder('fadeIn'),
    FadeOut: builder('fadeOut'),
  }
})
const profile = {
  did: 'did:plc:a',
  handle: 'a.test',
} as app.bsky.actor.defs.ProfileViewDetailed
const links: ProfileLink[] = Array.from({length: 5}, (_, i) => ({
  url: i === 0 ? 'https://ko-fi.com/a' : `https://example.test/${i}`,
  uri: `at://did:plc:a/app.bsky.actor.link/${i}`,
  cid: `cid${i}`,
}))
const event = (width: number): Layout => ({
  nativeEvent: {layout: {width, height: 10}},
})
const animated = () => mockAnimated.mock.calls.map(([p]) => p)
const latestRow = () =>
  animated()
    .filter(p => p.pointerEvents === 'box-none')
    .at(-1)!
const latestMore = () =>
  animated()
    .filter(p => p.exiting)
    .at(-1)!
const latestPill = (i: number) =>
  mockPill.mock.calls
    .map(([p]) => p)
    .filter(p => p.link === links[i])
    .at(-1)!
const preview = () => mockPreview.mock.lastCall![0]

async function cases(C: typeof ProfileHeaderLinks, locale: 'en' | 'de') {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockLinks = links
  mockNative = locale === 'en'
  mockSelf = false
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
  const wrap = (hidden = false, germButton?: ReactElement) => (
    <I18nProvider i18n={i18n}>
      <C profile={profile} hidden={hidden} germButton={germButton} />
    </I18nProvider>
  )
  const tree = await renderAsync(wrap())
  expect(mockMetric).toHaveBeenLastCalledWith('profile:links:impression', {
    profileDid: profile.did,
    linkCount: 5,
    supportLinkCount: 1,
    linkUris: links.map(l => l.uri),
    isOwnProfile: false,
  })
  expect(preview().link).toBeNull()
  const itemViews = animated().filter(
    p => p.pointerEvents === undefined && !p.exiting,
  )
  expect(itemViews).toHaveLength(5)
  act(() => {
    latestRow().onLayout(event(145))
    itemViews.forEach(p => p.onLayout(event(60)))
  })
  expect(tree.getByText('+2')).toBeTruthy()
  act(() => latestMore().onLayout(event(90)))
  expect(tree.getByText('+3')).toBeTruthy()
  act(() => latestMore().onLayout(event(50)))
  expect(tree.getByText('+3')).toBeTruthy()
  const expand = mockButton.mock.lastCall![0]
  mockAnimated.mockClear()
  act(() => (expand.onPress as () => void)())
  expect(tree.queryByText('+3')).toBeNull()
  const entering = animated()
    .filter(p => p.entering)
    .map(p => p.entering)
  expect(entering).toEqual(
    [0, 40, 80].map(delay => ({
      name: 'fadeIn',
      duration: 320,
      easing: ['out', 'cubic'],
      delay,
    })),
  )
  act(() => mockFocus.mock.lastCall![0]()())
  expect(tree.getByText('+3')).toBeTruthy()
  expect(mockMetric).toHaveBeenCalledTimes(1)
  const pill = latestPill(0)
  const gesture = {nativeEvent: {pageX: 1}}
  mockTrace.length = 0
  act(() => (pill.onPress as () => void)())
  expect(mockTrace[0]).toEqual(['tap'])
  expect(mockTrace[1]?.slice(0, 2)).toEqual(['metric', 'profile:links:click'])
  mockTrace.length = 0
  if (mockNative) {
    act(() => (pill.onLongPress as () => void)())
    expect(mockTrace[0]).toEqual(['longPress'])
  } else {
    expect(pill.onLongPress).toBeUndefined()
    const action = pill.a11yActions as {
      onAccessibilityAction: (e: {nativeEvent: {actionName: string}}) => void
    }
    act(() =>
      action.onAccessibilityAction({nativeEvent: {actionName: 'showDetails'}}),
    )
  }
  expect(preview().link).toBe(links[0])
  expect(mockFollow).toHaveBeenLastCalledWith({
    to: links[0].url,
    displayText: '',
    shouldProxy: true,
  })
  expect(mockTrace.at(-1)).toEqual(['preview-open'])
  expect(mockReport.mock.lastCall?.[0].subject).toEqual({
    $type: 'app.bsky.actor.defs#profileLinkView',
    url: links[0].url,
    uri: links[0].uri,
    cid: links[0].cid,
  })
  act(() =>
    (preview().onOpen as (link: ProfileLink, e: unknown) => void)(
      links[0],
      gesture,
    ),
  )
  expect(mockTrace.at(-1)?.[0]).toBe('follow')
  expect(mockTrace.at(-1)?.[1]).toBe(gesture)
  act(() => (preview().onReport as () => void)())
  expect(mockTrace.at(-1)).toEqual(['report-open'])
  const output = {
    entering,
    trace: [...mockTrace],
    expandLabel: expand.label,
    pillHint: pill.hint,
    subject: mockReport.mock.lastCall?.[0].subject,
  }
  await tree.rerenderAsync(wrap(true, <MockText>germ</MockText>))
  expect(tree.getByText('germ')).toBeTruthy()
  expect(tree.queryByText('pill')).toBeNull()
  await tree.unmountAsync()
  mockSelf = true
  const own = await renderAsync(wrap())
  const ownPill = latestPill(0)
  const action = ownPill.a11yActions as {
    onAccessibilityAction: (e: {nativeEvent: {actionName: string}}) => void
  }
  act(() =>
    action.onAccessibilityAction({nativeEvent: {actionName: 'showDetails'}}),
  )
  expect(preview().onReport).toBeUndefined()
  await own.unmountAsync()
  return output
}
test.each(['en', 'de'] as const)(
  'header preserves fold layout, transitions and report/analytics ordering (%s)',
  async locale => {
    await cases(ProfileHeaderLinks, locale)
  },
)
