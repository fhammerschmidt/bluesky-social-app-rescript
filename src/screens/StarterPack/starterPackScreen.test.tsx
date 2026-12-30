jest.unmock('multiformats/cid')
import {
  type ComponentProps,
  type PropsWithChildren,
  type ReactElement,
} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import {
  StarterPackScreen,
  StarterPackScreenInner,
  StarterPackScreenShort,
} from './StarterPackScreen'

const cid = 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
const indexedAt = '2026-01-02T03:04:05.000Z'
const owner = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'owner.test',
} satisfies app.bsky.actor.defs.ProfileViewBasic
const params = {name: owner.handle, rkey: 'current'}
const list = {
  uri: `at://${owner.did}/app.bsky.graph.list/list`,
  cid,
  name: 'Current list',
  purpose: 'app.bsky.graph.defs#referencelist',
} satisfies app.bsky.graph.defs.ListViewBasic
const feed = {
  cid,
  indexedAt,
  uri: `at://${owner.did}/app.bsky.feed.generator/feed`,
  did: owner.did,
  displayName: 'Feed',
  creator: owner,
} satisfies app.bsky.feed.defs.GeneratorView
const pack: app.bsky.graph.defs.StarterPackView = {
  $type: 'app.bsky.graph.defs#starterPackView',
  cid,
  indexedAt,
  creator: owner,
  uri: `at://${owner.did}/app.bsky.graph.starterpack/current`,
  list,
  feeds: [feed],
  record: {
    $type: 'app.bsky.graph.starterpack',
    name: 'Current pack',
    list: list.uri,
    createdAt: indexedAt,
  },
}
type Query<T> = {data?: T | null; isLoading: boolean; isError: boolean}
let mockPack: Query<app.bsky.graph.defs.StarterPackView>
let mockDid: Query<string>
let mockShort: Query<typeof params>
let mockModeration: ModerationOpts | undefined
let mockAccount: typeof owner | undefined
let mockEvents: string[]
let mockWide: boolean
let mockCanGoBack: boolean
let mockDialogIndex: number
const mockState = {routes: []}
const mockNav = {
  canGoBack: () => mockCanGoBack,
  goBack: jest.fn(() => {
    mockEvents.push('back')
  }),
  getState: () => mockState,
  dispatch: jest.fn((_action: object) => {
    mockEvents.push('dispatch')
  }),
}
const mockHomeAction = jest.fn((_state: object, _method: string) => ({
  type: 'REPLACE',
}))
const mockMetric = jest.fn((_name: string, _args: object) => {
  mockEvents.push('metric')
})
const mockAnalytics = {metric: mockMetric}
const mockQrOpen = jest.fn(() => {
  mockEvents.push('qr')
})
const mockShareOpen = jest.fn(() => {
  mockEvents.push('share')
})
const mockControls = [{open: mockQrOpen}, {open: mockShareOpen}]
function deferred<T>() {
  let resolve!: (value: T) => void
  let reject!: (error: unknown) => void
  const promise = new Promise<T>((res, rej) => {
    resolve = res
    reject = rej
  })
  return {promise, resolve, reject}
}
let mockShortDeferred: ReturnType<typeof deferred<{url: string}>>
let mockImageDeferred: ReturnType<typeof deferred<boolean>>
const mockShorten = jest.fn((_url: string) => {
  mockEvents.push('shorten')
  return mockShortDeferred.promise
})
const mockPrefetch = jest.fn((_url: string) => {
  mockEvents.push('prefetch')
  return mockImageDeferred.promise
})
const mockDelete = jest.fn((_args: {rkey: string; listUri?: string}) => {
  mockEvents.push('delete')
})
const mockLog = jest.fn((_message: string, _details: object) => {
  mockEvents.push('log')
})
const mockToast = jest.fn((_message: string, _options: object) => {
  mockEvents.push('toast')
})
let mockMutation: {onSuccess: () => void; onError: (error: unknown) => void}
type Pager = {
  items: string[]
  isHeaderReady: boolean
  renderHeader: () => ReactElement
  children: Array<
    | ((props: {
        headerHeight: number
        scrollElRef: object
        isFocused: boolean
      }) => ReactElement)
    | null
  >
}
const mockPager = jest.fn((_props: Pager) => {})
const mockPlaceholder = jest.fn((_props: object) => {})
const mockQr = jest.fn((_props: object) => {})
const mockShare = jest.fn((_props: object) => {})
const mockProfiles = jest.fn((_props: object) => {})
const mockFeeds = jest.fn((_props: object) => {})
const mockPosts = jest.fn((_props: object) => {})
jest.mock('#/state/queries/starterPackQueries', () => ({
  useStarterPackQuery: () => mockPack,
  useDeleteStarterPackMutation: (callbacks: typeof mockMutation) => {
    mockMutation = callbacks
    return {mutate: mockDelete}
  },
  useReferenceListOptOutMutation: jest.fn(),
}))
jest.mock('#/state/queries/resolveUri', () => ({
  useResolveDidQuery: () => mockDid,
}))
jest.mock('#/state/queries/resolveShortLink', () => ({
  useResolvedStarterPackShortLink: () => mockShort,
}))
jest.mock('#/state/queries/shortenLink', () => ({
  useShortenLink: () => mockShorten,
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
  useAppviewClient: jest.fn(),
  usePdsClient: jest.fn(),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/lib/routes/NavigationActions', () => ({
  getHomeNavigationAction: (state: object, method: string) =>
    mockHomeAction(state, method),
}))
jest.mock('@react-navigation/native', () => ({useNavigation: () => mockNav}))
jest.mock('expo-image', () => ({
  Image: {prefetch: (url: string) => mockPrefetch(url)},
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (message: string, details: object) => mockLog(message, details),
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (message: string, options: object) => mockToast(message, options),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => {
    const [control] = jest
      .requireActual<typeof import('react')>('react')
      .useState(() => mockControls[mockDialogIndex++])
    return control
  },
}))
jest.mock('#/view/com/pager/PagerWithHeader', () => ({
  PagerWithHeader: (props: Pager) => {
    'use no memo'
    mockPager(props)
    const {View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return (
      <View>
        {props.children.map((child, i) =>
          child ? (
            <View key={i}>
              {child({
                headerHeight: 42,
                scrollElRef: mockScroll,
                isFocused: true,
              })}
            </View>
          ) : null,
        )}
      </View>
    )
  },
}))
const mockScroll = {current: null}
jest.mock('#/components/StarterPack/Main/ProfilesList', () => {
  const Profiles = (props: object) => {
    'use no memo'
    mockProfiles(props)
    return null
  }
  return {ProfilesList: Profiles, make: Profiles}
})
jest.mock('#/components/StarterPack/Main/FeedsList', () => {
  const Feeds = (props: object) => {
    'use no memo'
    mockFeeds(props)
    return null
  }
  return {FeedsList: Feeds, make: Feeds}
})
jest.mock('#/components/StarterPack/Main/PostsList', () => {
  const Posts = (props: object) => {
    'use no memo'
    mockPosts(props)
    return null
  }
  return {PostsList: Posts, make: Posts}
})
jest.mock('#/components/StarterPack/QrCodeDialog', () => {
  const Qr = (props: object) => {
    'use no memo'
    mockQr(props)
    return null
  }
  return {QrCodeDialog: Qr, make: Qr}
})
jest.mock('#/components/StarterPack/ShareDialog', () => {
  const Share = (props: object) => {
    'use no memo'
    mockShare(props)
    return null
  }
  return {ShareDialog: Share, make: Share}
})
jest.mock('#/components/Lists', () => {
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Placeholder = (props: object) => {
    'use no memo'
    mockPlaceholder(props)
    return <Text>Placeholder</Text>
  }
  return {ListMaybePlaceholder: Placeholder, Placeholder$make: Placeholder}
})
jest.mock('#/components/Layout', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Layout = ({children}: PropsWithChildren) => {
    'use no memo'
    return <View>{children}</View>
  }
  return {Screen: Layout, Content: Layout}
})
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Button', () => {
  const {Pressable, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: ({
      label,
      onPress,
      children,
      disabled,
    }: PropsWithChildren<{
      label: string
      onPress: () => void
      disabled: boolean
    }>) => {
      'use no memo'
      return (
        <Pressable
          accessibilityLabel={label}
          accessibilityHint=""
          disabled={disabled}
          onPress={onPress}>
          {children}
        </Pressable>
      )
    },
    ButtonText: Text,
    ButtonIcon: () => null,
  }
})
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key: string) => ({atom: key})}),
  useBreakpoints: () => ({gtMobile: mockWide}),
  useTheme: () => ({atoms: {text_contrast_high: {color: 'gray'}}}),
}))
jest.mock('#/screens/StarterPack/StarterPackHeader', () => ({
  StarterPackHeader: () => null,
}))
jest.mock('#/state/cache/profileShadow', () => ({
  updateProfileShadow: jest.fn(),
}))
jest.mock('#/state/queries/listMembersQueries', () => ({
  getAllListMembers: jest.fn(),
}))
jest.mock('#/state/shell/landing', () => ({useSetActiveStarterPack: jest.fn()}))
jest.mock('#/state/shell/loggedOutState', () => ({
  useLoggedOutViewControls: jest.fn(),
}))
jest.mock('#/state/shell/progressGuide', () => ({
  useProgressGuideControls: jest.fn(),
  ProgressGuideAction: {Follow: 'Follow'},
}))
jest.mock('#/view/com/profile/ProfileSubpageHeader', () => ({
  ProfileSubpageHeader: () => null,
}))
jest.mock('#/screens/Onboarding/onboardingFollow', () => ({
  bulkWriteFollows: jest.fn(),
}))
jest.mock('#/components/dialogs/lists/CreateListFromStarterPackDialog', () => ({
  CreateListFromStarterPackDialog: () => null,
}))
jest.mock('#/components/Menu', () => ({}))
jest.mock('#/components/moderation/ReportDialog', () => {
  const mock = {
    ReportDialog: () => null,
    useReportDialogControl: jest.fn(),
  }
  return {...mock, make: mock.ReportDialog}
})
jest.mock('#/components/Prompt', () => ({}))
jest.mock('#/components/RichText', () => ({RichText: () => null}))
jest.mock('#/env', () => ({IS_WEB: false}))
jest.mock('#/components/icons/SvgIconArrowOutOfBox', () => ({}))
jest.mock('#/components/icons/SvgIconChainLink', () => ({}))
jest.mock('#/components/icons/SvgIconCircleInfo', () => ({}))
jest.mock('#/components/icons/SvgIconDotGrid', () => ({}))
jest.mock('#/components/icons/SvgIconListSparkle', () => ({}))
jest.mock('#/components/icons/SvgIconPencil', () => ({}))
jest.mock('#/components/icons/SvgIconTrash', () => ({}))
jest.mock('#/components/icons/SvgIconTrending', () => ({}))
beforeEach(() => {
  jest.clearAllMocks()
  i18n.loadAndActivate({locale: 'en', messages})
  mockPack = {data: pack, isLoading: false, isError: false}
  mockDid = {data: owner.did, isLoading: false, isError: false}
  mockShort = {data: params, isLoading: false, isError: false}
  mockModeration = {} as ModerationOpts
  mockAccount = undefined
  mockEvents = []
  mockWide = false
  mockCanGoBack = true
  mockDialogIndex = 0
  mockShortDeferred = deferred()
  mockImageDeferred = deferred()
})
function mount(routeParams: typeof params & {new?: boolean} = params) {
  return render(
    <I18nProvider i18n={i18n}>
      <StarterPackScreenInner routeParams={routeParams} />
    </I18nProvider>,
  )
}
test('missing route and invalid foreign pack preserve exact loading/error props', () => {
  mockDid = {isLoading: true, isError: false}
  mockPack = {isLoading: true, isError: false}
  const ui = mount()
  expect(ui.getByText('Placeholder')).toBeTruthy()
  expect(mockPlaceholder.mock.lastCall?.[0]).toEqual({
    isLoading: true,
    isError: true,
    errorMessage: 'That Starter Pack could not be found.',
    emptyMessage: 'That Starter Pack could not be found.',
  })
  mockDid = {data: owner.did, isLoading: false, isError: false}
  mockPack = {
    data: {...pack, list: undefined},
    isLoading: false,
    isError: false,
  }
  ui.rerender(
    <I18nProvider i18n={i18n}>
      <StarterPackScreenInner routeParams={params} />
    </I18nProvider>,
  )
  expect(mockPlaceholder.mock.lastCall?.[0]).toMatchObject({
    isLoading: false,
    isError: true,
  })
})
test('real trusted synthetic view and raw pager slots/drawer props', () => {
  mount()
  const pager = mockPager.mock.lastCall![0]
  expect(pager.items).toEqual(['People', 'Feeds', 'Posts'])
  expect(pager.isHeaderReady).toBe(true)
  expect(pager.renderHeader().props).toMatchObject({
    starterPack: pack,
    routeParams: params,
  })
  expect(mockProfiles.mock.lastCall?.[0]).toEqual({
    listUri: list.uri,
    headerHeight: 42,
    scrollElRef: mockScroll,
    moderationOpts: mockModeration,
  })
  expect(mockFeeds.mock.lastCall?.[0]).toEqual({
    feeds: pack.feeds,
    headerHeight: 42,
    scrollElRef: mockScroll,
  })
  expect(mockPosts.mock.lastCall?.[0]).toEqual({
    listUri: list.uri,
    headerHeight: 42,
    scrollElRef: mockScroll,
  })
  expect(mockQr.mock.lastCall?.[0]).toEqual({
    starterPack: pack,
    control: mockControls[0],
    link: undefined,
  })
  expect(mockShare.mock.lastCall?.[0]).toEqual({
    starterPack: pack,
    control: mockControls[1],
    qrDialogControl: mockControls[0],
    link: undefined,
    imageLoaded: false,
  })
  expect(mockEvents).toEqual(['metric'])
  expect(mockMetric).toHaveBeenCalledWith('starterPack:opened', {
    starterPack: pack.uri,
  })
})
test('missing feeds retain the original null pager slot', () => {
  mockPack = {...mockPack, data: {...pack, feeds: undefined}}
  mount()
  const pager = mockPager.mock.lastCall![0]
  expect(pager.items).toEqual(['People', 'Posts'])
  expect(pager.children).toHaveLength(3)
  expect(pager.children[1]).toBeNull()
  expect(mockFeeds).not.toHaveBeenCalled()
})
test('new route starts shorten and prefetch before opening and preserves independent settlement', async () => {
  mount({...params, new: true})
  expect(mockEvents).toEqual(['metric', 'shorten', 'prefetch', 'share'])
  expect(mockShorten).toHaveBeenCalledWith(
    'https://bsky.app/start/' + owner.did + '/current',
  )
  expect(mockPrefetch).toHaveBeenCalledWith(
    'https://ogcard.cdn.bsky.app/start/' + owner.did + '/current',
  )
  await act(async () => {
    mockImageDeferred.reject(new Error('offline'))
    await Promise.resolve()
  })
  expect(mockShare.mock.lastCall?.[0]).toMatchObject({
    imageLoaded: true,
    link: undefined,
  })
  await act(async () => {
    mockShortDeferred.resolve({url: 'https://go.bsky.app/abc'})
    await Promise.resolve()
  })
  expect(mockShare.mock.lastCall?.[0]).toMatchObject({
    imageLoaded: true,
    link: 'https://go.bsky.app/abc',
  })
  expect(mockQr.mock.lastCall?.[0]).toMatchObject({
    link: 'https://go.bsky.app/abc',
  })
})
test('invalid owner pack deletes only rkey and raw error reaches logger by identity', () => {
  mockPack = {...mockPack, data: {...pack, list: undefined}}
  mockAccount = owner
  const ui = mount()
  expect(ui.getByText('Starter Pack is invalid')).toBeTruthy()
  fireEvent.press(ui.getByLabelText('Delete Starter Pack'))
  expect(mockDelete.mock.lastCall?.[0]).toEqual({rkey: 'current'})
  expect(Object.hasOwn(mockDelete.mock.lastCall![0], 'listUri')).toBe(false)
  const error = {reason: Symbol('raw')}
  act(() => mockMutation.onError(error))
  expect(mockEvents).toEqual(['delete', 'log', 'toast'])
  expect(
    (mockLog.mock.lastCall![1] as {safeMessage: object}).safeMessage === error,
  ).toBe(true)
  fireEvent.press(ui.getByLabelText('Delete Starter Pack'))
  act(() => mockMutation.onSuccess())
  expect(mockEvents).toEqual(['delete', 'log', 'toast', 'delete', 'back'])
})
test('invalid owner fallback navigation uses replace with actual state', () => {
  mockPack = {...mockPack, data: {...pack, list: undefined}}
  mockAccount = owner
  mockCanGoBack = false
  mockWide = true
  const ui = mount()
  fireEvent.press(ui.getByLabelText('Return to previous page'))
  expect(mockHomeAction).toHaveBeenCalledWith(mockState, 'replace')
  expect(mockEvents).toEqual(['dispatch'])
})
test('short-link wrapper preserves loading/error and resolved actual route', () => {
  mockShort = {isLoading: true, isError: false}
  const props = {route: {params: {code: 'abc'}}} as ComponentProps<
    typeof StarterPackScreenShort
  >
  const ui = render(
    <I18nProvider i18n={i18n}>
      <StarterPackScreenShort {...props} />
    </I18nProvider>,
  )
  expect(mockPlaceholder.mock.lastCall?.[0]).toMatchObject({
    isLoading: true,
    isError: false,
  })
  mockShort = {data: params, isLoading: false, isError: false}
  ui.rerender(
    <I18nProvider i18n={i18n}>
      <StarterPackScreenShort {...props} />
    </I18nProvider>,
  )
  expect(mockPager.mock.lastCall?.[0].renderHeader().props).toMatchObject({
    routeParams: params,
  })
})
test('direct navigation wrapper passes the same route params', () => {
  const props = {route: {params}} as ComponentProps<typeof StarterPackScreen>
  render(
    <I18nProvider i18n={i18n}>
      <StarterPackScreen {...props} />
    </I18nProvider>,
  )
  expect(mockPager.mock.lastCall?.[0].renderHeader().props).toMatchObject({
    routeParams: params,
  })
})
