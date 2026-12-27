jest.unmock('multiformats/cid')
import {type PropsWithChildren} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import {
  AppClipOverlay,
  LandingScreen,
  postAppClipMessage,
} from './StarterPackLandingScreen'

const cid = 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
const indexedAt = '2026-01-02T03:04:05.000Z'
const owner = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'owner.test',
} satisfies app.bsky.actor.defs.ProfileViewBasic
const pack: app.bsky.graph.defs.StarterPackView = {
  $type: 'app.bsky.graph.defs#starterPackView',
  cid,
  uri: `at://${owner.did}/app.bsky.graph.starterpack/current`,
  creator: owner,
  indexedAt,
  list: {
    uri: `at://${owner.did}/app.bsky.graph.list/list`,
    cid,
    name: 'Current list',
    purpose: 'app.bsky.graph.defs#referencelist',
    listItemCount: 11,
  },
  record: {
    $type: 'app.bsky.graph.starterpack',
    name: 'Current Pack',
    description: 'Example description',
    list: `at://${owner.did}/app.bsky.graph.list/list`,
    createdAt: indexedAt,
  },
  listItemsSample: Array.from(
    {length: 10},
    (_, i): app.bsky.graph.defs.ListItemView => ({
      uri: `at://${owner.did}/app.bsky.graph.listitem/i${i}`,
      subject: {
        did: `did:plc:abcdefghijklmnopqrstuv${String(i).padStart(2, '0')}`,
        handle: `person${i}.test`,
        associated: {labeler: i === 0},
      },
    }),
  ),
  feeds: [
    {
      cid,
      indexedAt,
      uri: `at://${owner.did}/app.bsky.feed.generator/feed`,
      did: owner.did,
      displayName: 'Feed',
      creator: owner,
    },
  ],
}
let mockPack: app.bsky.graph.defs.StarterPackView | undefined | null
let mockError: boolean
let mockFetching: boolean
let mockModeration: ModerationOpts | undefined
let mockActive: {uri: string; isClip?: boolean} | undefined
let mockAndroid: boolean
let mockTablet: boolean
let mockEvents: string[]
let mockWeb: boolean
const mockSetScreen = jest.fn((state: number) => {
  mockEvents.push('screen:' + state)
})
const mockSetActive = jest.fn((_value: unknown) => {
  mockEvents.push('clear')
})
const mockMetric = jest.fn((_name: string, _args: object) => {
  mockEvents.push('metric')
})
const mockOpen = jest.fn(() => {
  mockEvents.push('open')
})
const mockPost = jest.fn((_message: string) => {
  mockEvents.push('post')
})
const mockProfile = jest.fn((_props: object) => {})
const mockFeed = jest.fn((_props: object) => {})
const mockRich = jest.fn((_text: string) => {})
const mockAnimated = jest.fn((_props: object) => {})
const mockGradient = jest.fn((_props: object) => {})
const mockFadeIn = {kind: 'in'}
const mockFadeOut = {kind: 'out'}
const mockControl = {open: mockOpen}
const mockDescription = {text: 'Example description'}
type ButtonProps = PropsWithChildren<{label: string; onPress: () => void}>
jest.mock('#/state/queries/starterPackQueries', () => ({
  useStarterPackQuery: () => ({
    data: mockPack,
    isError: mockError,
    isFetching: mockFetching,
  }),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/state/shell/landing', () => ({
  useActiveStarterPack: () => mockActive,
  useSetActiveStarterPack: () => mockSetActive,
}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_WEB_MOBILE_ANDROID() {
    return mockAndroid
  },
}))
jest.mock('#/view/com/auth/LoggedOut', () => ({
  LoggedOutScreenState: {S_LoginOrCreateAccount: 0, S_CreateAccount: 2},
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/lib/hooks/useWebMediaQueries', () => ({
  useWebMediaQueries: () => ({isTabletOrDesktop: mockTablet}),
}))
jest.mock('#/components/hooks/useRichText', () => ({
  useRichText: (text: string) => {
    mockRich(text)
    return [mockDescription, false]
  },
}))
jest.mock('#/components/Lists', () => {
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Placeholder = () => {
    'use no memo'
    return <Text>Loading</Text>
  }
  return {ListMaybePlaceholder: Placeholder, Placeholder$make: Placeholder}
})
jest.mock('#/components/LinearGradientBackground', () => ({
  LinearGradientBackground: (props: PropsWithChildren) => {
    'use no memo'
    mockGradient(props)
    const {View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return <View>{props.children}</View>
  },
}))
jest.mock('#/components/Layout', () => ({
  Content: ({children}: PropsWithChildren) => {
    'use no memo'
    const {View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return <View>{children}</View>
  },
}))
jest.mock('#/view/icons/Logo', () => ({Logo: () => null}))
jest.mock('#/components/icons/SvgIconTrending', () => ({
  Trending3_Stroke2_Corner1_Rounded: () => null,
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Button', () => ({
  Button: ({label, onPress, children}: ButtonProps) => {
    'use no memo'
    const {Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return (
      <Pressable
        accessibilityLabel={label}
        accessibilityHint=""
        onPress={onPress}>
        {children}
      </Pressable>
    )
  },
  ButtonText:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/components/Prompt', () => {
  const {Pressable, View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Outer: ({children}: PropsWithChildren) => {
      'use no memo'
      return <View>{children}</View>
    },
    Content: View,
    TitleText: Text,
    DescriptionText: Text,
    Actions: View,
    Action: ({cta, onPress}: {cta: string; onPress: () => void}) => {
      'use no memo'
      return (
        <Pressable
          accessibilityLabel={cta}
          accessibilityHint=""
          onPress={onPress}>
          <Text>{cta}</Text>
        </Pressable>
      )
    },
  }
})
jest.mock('#/components/ProfileCardMain', () => ({
  Default: (props: object) => {
    'use no memo'
    mockProfile(props)
    return null
  },
}))
jest.mock('#/components/FeedCard', () => {
  const Card = (props: object) => {
    'use no memo'
    mockFeed(props)
    return null
  }
  return {Default: Card, make: Card}
})
jest.mock('#/components/RichText', () => ({
  RichText: () => {
    'use no memo'
    const {Text} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return <Text>Rich description</Text>
  },
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    createAnimatedComponent:
      () => (props: PropsWithChildren<{onPress: () => void}>) => {
        'use no memo'
        mockAnimated(props)
        const {Pressable} =
          jest.requireActual<typeof import('react-native')>('react-native')
        return (
          <Pressable
            accessibilityLabel="clip-overlay"
            accessibilityHint=""
            onPress={props.onPress}>
            {props.children}
          </Pressable>
        )
      },
  },
  get FadeIn() {
    return mockFadeIn
  },
  get FadeOut() {
    return mockFadeOut
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key: string) => ({atom: key})}),
  useTheme: () => ({
    atoms: {
      text_contrast_medium: {color: 'gray'},
      border_contrast_low: {borderColor: 'gray'},
    },
  }),
}))
const originalWebkit = Object.getOwnPropertyDescriptor(window, 'webkit')
const originalLocation = Object.getOwnPropertyDescriptor(window, 'location')
let mockHref = ''
beforeEach(() => {
  jest.clearAllMocks()
  i18n.loadAndActivate({locale: 'en', messages: en})
  mockPack = pack
  mockError = false
  mockFetching = false
  mockModeration = {} as ModerationOpts
  mockActive = {uri: pack.uri}
  mockAndroid = false
  mockTablet = false
  mockWeb = false
  mockEvents = []
  mockHref = ''
  Object.defineProperty(window, 'webkit', {
    configurable: true,
    value: {messageHandlers: {onMessage: {postMessage: mockPost}}},
  })
  Object.defineProperty(window, 'location', {
    configurable: true,
    value: {
      set href(value: string) {
        mockHref = value
      },
    },
  })
})
afterEach(() => {
  if (originalWebkit) Object.defineProperty(window, 'webkit', originalWebkit)
  else Reflect.deleteProperty(window, 'webkit')
  if (originalLocation)
    Object.defineProperty(window, 'location', originalLocation)
  else Reflect.deleteProperty(window, 'location')
})
function mount() {
  return render(
    <I18nProvider i18n={i18n}>
      <LandingScreen setScreenState={mockSetScreen} />
    </I18nProvider>,
  )
}
test('loading and query validation preserve fallback', () => {
  mockPack = undefined
  const screen = mount()
  expect(screen.getByText('Loading')).toBeTruthy()
  expect(mockEvents).toEqual([])
  mockPack = null
  screen.rerender(
    <I18nProvider i18n={i18n}>
      <LandingScreen setScreenState={mockSetScreen} />
    </I18nProvider>,
  )
  expect(mockEvents).toEqual([])
  mockError = true
  screen.rerender(
    <I18nProvider i18n={i18n}>
      <LandingScreen setScreenState={mockSetScreen} />
    </I18nProvider>,
  )
  expect(mockEvents).toEqual(['screen:0'])
})
test('invalid list and loading states preserve the redirect dependency', () => {
  mockPack = {...pack, list: undefined}
  const screen = mount()
  expect(screen.getByText('Loading')).toBeTruthy()
  expect(mockEvents).toEqual(['screen:0'])
  mockPack = pack
  mockFetching = true
  screen.rerender(
    <I18nProvider i18n={i18n}>
      <LandingScreen setScreenState={mockSetScreen} />
    </I18nProvider>,
  )
  expect(screen.getByText('Loading')).toBeTruthy()
  expect(mockEvents).toEqual(['screen:0'])
  mockFetching = false
  mockModeration = undefined
  screen.rerender(
    <I18nProvider i18n={i18n}>
      <LandingScreen setScreenState={mockSetScreen} />
    </I18nProvider>,
  )
  expect(screen.getByText('Loading')).toBeTruthy()
  mockModeration = {} as ModerationOpts
  screen.rerender(
    <I18nProvider i18n={i18n}>
      <LandingScreen setScreenState={mockSetScreen} />
    </I18nProvider>,
  )
  expect(screen.getByText('Current Pack')).toBeTruthy()
})
test('real schema and actual rows preserve raw references, ordering and translations', () => {
  mockTablet = true
  const screen = mount()
  expect(screen.getByText('Current Pack')).toBeTruthy()
  expect(screen.getByText('Starter Pack by @owner.test')).toBeTruthy()
  expect(
    screen.getByText("You'll follow these people and 3 others"),
  ).toBeTruthy()
  expect(mockRich).toHaveBeenCalledWith('Example description')
  expect(mockProfile).toHaveBeenCalledTimes(8)
  for (let i = 0; i < 8; i++) {
    expect(mockProfile.mock.calls[i][0]).toEqual({
      profile: pack.listItemsSample![i + 1].subject,
      moderationOpts: mockModeration,
    })
    expect(
      (mockProfile.mock.calls[i][0] as {profile: object}).profile ===
        pack.listItemsSample![i + 1].subject,
    ).toBe(true)
  }
  expect(mockFeed.mock.calls[0][0]).toEqual({view: pack.feeds![0]})
  act(() => i18n.loadAndActivate({locale: 'de', messages: de}))
  expect(screen.queryByText('Starter Pack by @owner.test')).toBeNull()
})
test('ordinary signup and signup without pack preserve order', () => {
  const screen = mount()
  fireEvent.press(screen.getByLabelText('Join Bluesky'))
  expect(mockEvents).toEqual(['screen:2', 'metric'])
  expect(mockMetric).toHaveBeenCalledWith('starterPack:ctaPress', {
    starterPack: pack.uri,
  })
  fireEvent.press(
    screen.getByLabelText('Create an account without using this Starter Pack'),
  )
  expect(mockEvents).toEqual(['screen:2', 'metric', 'clear', 'screen:2'])
  expect(mockSetActive).toHaveBeenCalledWith(undefined)
})
test('Android prompt opens then logs; actual Google Play URL and continue action', () => {
  mockAndroid = true
  const screen = mount()
  fireEvent.press(screen.getByLabelText('Join Bluesky'))
  expect(mockEvents).toEqual(['open', 'metric'])
  fireEvent.press(screen.getByLabelText('Download on Google Play'))
  expect(mockHref).toBe(
    'https://play.google.com/store/apps/details?id=xyz.blueskyweb.app&referrer=utm_source%3Dbluesky%26utm_medium%3Dstarterpack%26utm_content%3Dstarterpack_owner.test_current',
  )
  fireEvent.press(screen.getByLabelText('Continue on web'))
  expect(mockEvents).toEqual(['open', 'metric', 'screen:2'])
})
test('App Clip posts raw JSON, logs after post, and preserves animation builders', () => {
  mockActive = {uri: pack.uri, isClip: true}
  const screen = mount()
  fireEvent.press(screen.getByLabelText('Join Bluesky'))
  expect(mockEvents).toEqual(['post', 'metric'])
  expect(mockPost).toHaveBeenLastCalledWith('{"action":"present"}')
  expect(mockAnimated.mock.lastCall?.[0]).toMatchObject({
    entering: mockFadeIn,
    exiting: mockFadeOut,
    accessibilityRole: 'button',
  })
  fireEvent.press(screen.getByLabelText('clip-overlay'))
  expect(screen.queryByLabelText('clip-overlay')).toBeNull()
  fireEvent.press(
    screen.getByLabelText('Create an account without using this Starter Pack'),
  )
  expect(mockEvents).toEqual(['post', 'metric', 'post'])
  postAppClipMessage({
    action: 'store',
    keyToStoreAs: 'pack',
    jsonToStore: '{"a":1}',
  })
  expect(mockPost).toHaveBeenLastCalledWith(
    '{"action":"store","keyToStoreAs":"pack","jsonToStore":"{\\"a\\":1}"}',
  )
})
test('hidden overlay renders nothing; visible overlay receives the raw false action', () => {
  const setter = jest.fn()
  const screen = render(
    <AppClipOverlay visible={false} setIsVisible={setter} />,
  )
  expect(screen.queryByLabelText('clip-overlay')).toBeNull()
  screen.rerender(<AppClipOverlay visible setIsVisible={setter} />)
  fireEvent.press(screen.getByLabelText('clip-overlay'))
  expect(setter).toHaveBeenCalledWith(false)
})
