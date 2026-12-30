import {createRef, type ReactNode} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {FeedCardSkeleton} from '#/components/FeedCardSkeleton'
import {ProfileStarterPacks} from './ProfileStarterPacks'

type P = Record<string, unknown>
type Pack = {uri: string; extra: symbol}
type ListProps = {
  data?: Pack[]
  keyExtractor: (item: Pack) => string
  renderItem: (p: {item: Pack; index: number}) => React.ReactElement
  ListEmptyComponent?: React.ComponentType
  ListFooterComponent?: React.ComponentType
  refreshing: boolean
  onRefresh: () => void
  onEndReached: () => void
  ref?: unknown
  testID?: string
  headerOffset: number
  progressViewOffset?: number
  contentContainerStyle: {minHeight: number; paddingBottom: number}
}
const mockPackA: Pack = {uri: 'at://a', extra: Symbol('a')}
const mockPackB: Pack = {uri: 'at://b', extra: Symbol('b')}
const mockData = {
  pages: [{starterPacks: [mockPackA]}, {starterPacks: [mockPackB]}],
}
const mockTrace: unknown[][] = []
const mockRefetch = jest.fn((): Promise<unknown> => {
  mockTrace.push(['refetch'])
  return Promise.resolve()
})
const mockFetch = jest.fn((): Promise<unknown> => {
  mockTrace.push(['fetch'])
  return Promise.resolve()
})
const mockLogger = jest.fn((...args: unknown[]) =>
  mockTrace.push(['log', ...args]),
)
const mockQueryCall = jest.fn((_p: P) => {})
let mockQuery: {
  data?: typeof mockData
  refetch: typeof mockRefetch
  fetchNextPage: typeof mockFetch
  isError: boolean
  hasNextPage: boolean
  isFetchingNextPage: boolean
}
let mockNative = true
let mockTablet = false
const mockFind = jest.fn((_list: unknown) => 42)
const mockList = jest.fn((_p: ListProps) => {})
const mockCard = jest.fn((_p: {starterPack: Pack}) => {})
const mockEmptyState = jest.fn((_p: P) => {})
const mockNavigate = jest.fn((...args: unknown[]) =>
  mockTrace.push(['navigate', ...args]),
)
const mockPush = jest.fn((...args: unknown[]) =>
  mockTrace.push(['push', ...args]),
)
const mockNavigation = {navigate: mockNavigate, push: mockPush}
const mockControls = ['confirm', 'followers', 'error'].map(name => ({
  open: jest.fn(() => mockTrace.push(['dialog', name])),
  name,
}))
let mockDialogIndex = 0
const mockVerify = jest.fn(
  (action: () => void, _opts: {instructions: React.ReactElement[]}) => () => {
    mockTrace.push(['verified'])
    action()
  },
)
const mockGenerate = jest.fn(() => mockTrace.push(['generate']))
const mockGeneration = jest.fn(
  (_options: {
    onSuccess: (p: {uri: string; cid: string}) => void
    onError: (e: Error) => void
  }) => ({mutate: mockGenerate}),
)
type ButtonProps = {
  children: ReactNode
  label: string
  onPress: () => void
  disabled?: boolean
}
const mockButton = jest.fn((_p: ButtonProps & P) => {})
const mockPromptAction = jest.fn((_p: {cta: string; onPress: () => void}) => {})
const mockPromptBasic = jest.fn(
  (_p: {
    title: string
    description: string
    control: unknown
    showCancel?: boolean
    onConfirm: () => void
  }) => {},
)

jest.mock('react-native', () => {
  const actual = jest.requireActual<object>('react-native')
  return Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(actual),
      useWindowDimensions: {
        enumerable: true,
        value: () => ({height: 600, width: 390, scale: 1, fontScale: 1}),
      },
    },
  )
})
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy(
    {},
    {
      get: (_t, name) =>
        name === 'border' ? {borderWidth: 1} : {[String(name)]: true},
    },
  ),
  ios: (value: number) => (mockNative ? value : undefined),
  useTheme: () => ({atoms: {border_contrast_low: {borderColor: 'low'}}}),
}))
jest.mock('#/lib/hooks/useBottomBarOffset', () => ({
  useBottomBarOffset: (value: number) => value + 24,
}))
jest.mock('#/lib/hooks/useWebMediaQueries', () => ({
  useWebMediaQueries: () => ({isTabletOrDesktop: mockTablet}),
}))
jest.mock('#/lib/hooks/useRequireEmailVerification', () => ({
  useRequireEmailVerification: () => mockVerify,
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/state/queries/actorStarterPacksQueries', () => ({
  useActorStarterPacksQuery: (p: P) => {
    mockQueryCall(p)
    return mockQuery
  },
}))
jest.mock('#/lib/generateStarterPack', () => ({
  useGenerateStarterPackMutation: (p: Parameters<typeof mockGeneration>[0]) =>
    mockGeneration(p),
}))
jest.mock('#/view/com/util/listNativeTag', () => ({
  findListNativeTag: (x: unknown) => mockFind(x),
}))
jest.mock('#/view/com/util/List', () => ({
  List: (p: ListProps) => {
    mockList(p)
    return <MockView />
  },
}))
jest.mock('#/components/StarterPack/StarterPackCard', () => {
  const Card = (p: {starterPack: Pack}) => {
    'use no memo'
    mockCard(p)
    return <MockText>starter pack</MockText>
  }
  return {Default: Card, make: Card}
})
jest.mock('#/components/FeedCardSkeleton', () => {
  const Skeleton = () => {
    'use no memo'
    return <MockText>skeleton</MockText>
  }
  return {FeedCardSkeleton: Skeleton, make: Skeleton}
})
jest.mock('#/view/com/util/EmptyState', () => {
  const mockComponentAlias = (p: P) => {
    'use no memo'
    mockEmptyState(p)
    return <MockText>{String(p.message)}</MockText>
  }
  return {EmptyState: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/components/Button', () => ({
  Button: (p: ButtonProps & P) => {
    mockButton(p)
    return <MockView>{p.children}</MockView>
  },
  ButtonText: ({children}: {children: ReactNode}) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: () => <MockView />,
}))
jest.mock('#/components/Prompt', () => ({
  Outer: ({children}: {children: ReactNode}) => <MockView>{children}</MockView>,
  Content: ({children}: {children: ReactNode}) => (
    <MockView>{children}</MockView>
  ),
  TitleText: ({children}: {children: ReactNode}) => (
    <MockText>{children}</MockText>
  ),
  DescriptionText: ({children}: {children: ReactNode}) => (
    <MockText>{children}</MockText>
  ),
  Actions: ({children}: {children: ReactNode}) => (
    <MockView>{children}</MockView>
  ),
  Action: (p: Parameters<typeof mockPromptAction>[0]) => {
    mockPromptAction(p)
    return <MockText>{p.cta}</MockText>
  },
  Basic: (p: Parameters<typeof mockPromptBasic>[0]) => {
    mockPromptBasic(p)
    return null
  },
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControls[mockDialogIndex++ % mockControls.length],
}))
jest.mock('#/components/LinearGradientBackground', () => ({
  LinearGradientBackground: ({children}: {children: ReactNode}) => (
    <MockView>{children}</MockView>
  ),
}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockText>loading</MockText>,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: {children: ReactNode}) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/icons/SvgIconPlus', () => ({
  PlusSmall_Stroke2_Corner0_Rounded: () => <MockView />,
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockLogger(...args)},
}))

const element = (children: ReactNode) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
type Props = Parameters<typeof ProfileStarterPacks>[0]
const scrollElRef = {
  current: {scrollToOffset: jest.fn()},
} as unknown as Props['scrollElRef']
const base = {
  did: 'did:plc:owner',
  scrollElRef,
  headerOffset: 12.5,
  enabled: true,
  testID: 'packs',
  setScrollViewTag: jest.fn(),
  isMe: true,
}
const lastList = () => mockList.mock.lastCall![0]
async function invoke(action: () => void) {
  await act(async () => {
    action()
    await Promise.resolve()
  })
}

beforeEach(() => {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockNative = true
  mockTablet = false
  mockDialogIndex = 0
  mockQuery = {
    data: mockData,
    refetch: mockRefetch,
    fetchNextPage: mockFetch,
    isError: false,
    hasNextPage: true,
    isFetchingNextPage: false,
  }
  i18n.loadAndActivate({locale: 'en', messages: en})
})

test('paged SDK records, scroll ref, native tag and render-item styles preserve identity', async () => {
  const ref = createRef<{scrollToTop: () => void}>()
  const rendered = await renderAsync(
    element(<ProfileStarterPacks {...base} ref={ref} />),
  )
  expect(mockQueryCall).toHaveBeenLastCalledWith({did: base.did, enabled: true})
  expect(lastList().data?.[0]).toBe(mockPackA)
  expect(lastList().data?.[1]).toBe(mockPackB)
  expect(lastList().data?.map(lastList().keyExtractor)).toEqual([
    'at://a',
    'at://b',
  ])
  expect(lastList().ref === scrollElRef).toBe(true)
  expect(lastList()).toMatchObject({
    testID: 'packs-flatlist',
    headerOffset: 12.5,
    progressViewOffset: 0,
    contentContainerStyle: {minHeight: 612.5, paddingBottom: 124},
  })
  expect(mockFind).toHaveBeenLastCalledWith(scrollElRef.current)
  expect(base.setScrollViewTag).toHaveBeenLastCalledWith(42)
  ref.current?.scrollToTop()
  expect(scrollElRef.current?.scrollToOffset).not.toHaveBeenCalled()
  const item = await renderAsync(
    element(lastList().renderItem({item: mockPackA, index: 0})),
  )
  expect(mockCard.mock.lastCall?.[0].starterPack).toBe(mockPackA)
  expect(item.UNSAFE_getAllByType(MockView)[0]?.props.style).toEqual([
    {p_lg: true},
    false,
    {borderColor: 'low'},
  ])
  await item.unmountAsync()
  await rendered.unmountAsync()
})

test('pending and other-user empty gates, web tag policy and further-pack footer', async () => {
  mockQuery.data = undefined
  mockNative = false
  const rendered = await renderAsync(
    element(<ProfileStarterPacks {...base} enabled={undefined} />),
  )
  expect(mockQueryCall).toHaveBeenLastCalledWith({
    did: base.did,
    enabled: undefined,
  })
  expect(lastList().ListEmptyComponent).toBe(FeedCardSkeleton)
  expect(lastList().data).toBeUndefined()
  expect(lastList().ListFooterComponent).toBeUndefined()
  expect(lastList().progressViewOffset).toBeUndefined()
  expect(mockFind).not.toHaveBeenCalled()
  mockQuery.data = {pages: [{starterPacks: []}]}
  await rendered.rerenderAsync(
    element(<ProfileStarterPacks {...base} isMe={false} enabled={false} />),
  )
  expect(lastList().ListEmptyComponent).toBeUndefined()
  expect(lastList().ListFooterComponent).toBeUndefined()
  mockQuery.data = mockData
  await rendered.rerenderAsync(element(<ProfileStarterPacks {...base} />))
  const Footer = lastList().ListFooterComponent!
  const footer = await renderAsync(element(<Footer />))
  expect(footer.getByText('Create another')).toBeTruthy()
  await invoke(() => mockButton.mock.lastCall?.[0].onPress())
  expect(mockNavigate).toHaveBeenLastCalledWith('StarterPackWizard', {})
  await footer.unmountAsync()
  await rendered.unmountAsync()
})

test('typed custom empty button and icon are forwarded unchanged, with nullish text fallback', async () => {
  mockQuery.data = {pages: [{starterPacks: []}]}
  const icon = <MockText>custom icon</MockText>
  const button = {
    label: 'Create',
    text: 'Create',
    onPress: jest.fn(),
    color: 'secondary' as const,
    size: 'small' as const,
  }
  const rendered = await renderAsync(
    element(
      <ProfileStarterPacks
        {...base}
        emptyStateIcon={icon}
        emptyStateButton={button}
        emptyStateMessage=""
      />,
    ),
  )
  const Empty = lastList().ListEmptyComponent!
  const empty = await renderAsync(element(<Empty />))
  expect(mockEmptyState.mock.lastCall?.[0].button).toBe(button)
  expect(mockEmptyState.mock.lastCall?.[0].icon).toBe(icon)
  expect(mockEmptyState.mock.lastCall?.[0].message).toBe('')
  await empty.unmountAsync()
  await rendered.rerenderAsync(
    element(<ProfileStarterPacks {...base} emptyStateIcon={icon} />),
  )
  const Fallback = lastList().ListEmptyComponent!
  const fallback = await renderAsync(element(<Fallback />))
  expect(
    fallback.getByText(
      'Starter Packs let you share your favorite feeds and people with your friends.',
    ),
  ).toBeTruthy()
  await fallback.unmountAsync()
  const nullMessage = {emptyStateMessage: null} as unknown as Pick<
    Props,
    'emptyStateMessage'
  >
  await rendered.rerenderAsync(
    element(
      <ProfileStarterPacks {...base} emptyStateIcon={icon} {...nullMessage} />,
    ),
  )
  const NullFallback = lastList().ListEmptyComponent!
  const nul = await renderAsync(element(<NullFallback />))
  expect(
    nul.getByText(
      'Starter Packs let you share your favorite feeds and people with your friends.',
    ),
  ).toBeTruthy()
  await nul.unmountAsync()
  await rendered.unmountAsync()
})

test('refresh and pagination preserve pending state, skip gates and raw rejection metadata', async () => {
  const raw = Symbol('raw rejected reason')
  let reject = (_reason: unknown) => {}
  mockRefetch.mockImplementationOnce(
    () =>
      new Promise((_resolve, rejectPromise) => {
        reject = rejectPromise
      }),
  )
  const rendered = await renderAsync(element(<ProfileStarterPacks {...base} />))
  await invoke(() => lastList().onRefresh())
  expect(lastList().refreshing).toBe(true)
  await invoke(() => reject(raw))
  expect(lastList().refreshing).toBe(false)
  expect(mockLogger).toHaveBeenLastCalledWith(
    'Failed to refresh Starter Packs',
    {message: raw},
  )
  mockQuery.hasNextPage = false
  await rendered.rerenderAsync(element(<ProfileStarterPacks {...base} />))
  await invoke(() => lastList().onEndReached())
  expect(mockFetch).not.toHaveBeenCalled()
  mockQuery.hasNextPage = true
  mockQuery.isError = true
  await rendered.rerenderAsync(element(<ProfileStarterPacks {...base} />))
  await invoke(() => lastList().onEndReached())
  expect(mockFetch).not.toHaveBeenCalled()
  mockQuery.isError = false
  mockQuery.isFetchingNextPage = true
  await rendered.rerenderAsync(element(<ProfileStarterPacks {...base} />))
  await invoke(() => lastList().onEndReached())
  expect(mockFetch).not.toHaveBeenCalled()
  mockQuery.isFetchingNextPage = false
  mockFetch.mockImplementationOnce(() => {
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- raw JS rejection identity is under test
    return Promise.reject(raw)
  })
  await rendered.rerenderAsync(element(<ProfileStarterPacks {...base} />))
  await invoke(() => lastList().onEndReached())
  expect(mockLogger).toHaveBeenLastCalledWith(
    'Failed to load more Starter Packs',
    {message: raw},
  )
  await rendered.unmountAsync()
})

test('empty generation verifies email, preserves instruction keys and mutation/dialog outcomes', async () => {
  mockQuery.data = {pages: [{starterPacks: []}]}
  const rendered = await renderAsync(element(<ProfileStarterPacks {...base} />))
  const Empty = lastList().ListEmptyComponent!
  const empty = await renderAsync(element(<Empty />))
  expect(
    empty.getByText("You haven't created a Starter Pack yet!"),
  ).toBeTruthy()
  expect(
    mockVerify.mock.calls.map(([, opts]) => opts.instructions[0]?.key),
  ).toEqual(['confirm', 'nav'])
  const makeForMe = mockButton.mock.calls.find(
    ([p]) => p.label === 'Create a Starter Pack for me',
  )?.[0]
  await invoke(() => makeForMe?.onPress())
  expect(mockTrace).toEqual([['verified'], ['dialog', 'confirm']])
  const generate = mockPromptAction.mock.calls.find(
    ([p]) => p.cta === 'Choose for me',
  )?.[0]
  await invoke(() => generate?.onPress())
  expect(mockGenerate).toHaveBeenCalledTimes(1)
  expect(empty.getByText('loading')).toBeTruthy()
  const options = mockGeneration.mock.lastCall![0]
  await invoke(() =>
    options.onSuccess({
      uri: 'at://did:plc:owner/app.bsky.graph.starterpack/pack',
      cid: 'cid',
    }),
  )
  expect(mockPush).toHaveBeenLastCalledWith('StarterPack', {
    name: 'did:plc:owner',
    rkey: 'pack',
  })
  expect(empty.queryByText('loading')).toBeNull()
  const followers = new Error('NOT_ENOUGH_FOLLOWERS')
  await invoke(() => mockGeneration.mock.lastCall?.[0].onError(followers))
  expect(mockLogger.mock.lastCall?.[1]).toEqual({safeMessage: followers})
  expect(mockControls[1]?.open).toHaveBeenCalled()
  const failed = new Error('other')
  await invoke(() => mockGeneration.mock.lastCall?.[0].onError(failed))
  expect(mockControls[2]?.open).toHaveBeenCalled()
  expect(mockPromptBasic.mock.calls.some(([p]) => p.showCancel === false)).toBe(
    true,
  )
  await empty.unmountAsync()
  await rendered.unmountAsync()
})

test('cleanup-capable section ref callback receives the actual no-op scroll handle', async () => {
  const cleanup = jest.fn()
  const callback = jest.fn(
    (_handle: {scrollToTop: () => void} | null) => cleanup,
  )
  const rendered = await renderAsync(
    element(<ProfileStarterPacks {...base} ref={callback} />),
  )
  const handle = callback.mock.lastCall?.[0]
  expect(handle?.scrollToTop).toEqual(expect.any(Function))
  handle?.scrollToTop()
  expect(scrollElRef.current?.scrollToOffset).not.toHaveBeenCalled()
  await rendered.unmountAsync()
  expect(cleanup).toHaveBeenCalledTimes(1)
})
