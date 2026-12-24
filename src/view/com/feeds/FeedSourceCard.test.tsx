import {type ComponentType, type ReactNode} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderAsync} from '@testing-library/react-native'

import {messages} from '#/locale/locales/en/messages'
import {
  FeedSourceCard,
  FeedSourceCardLoaded,
  FeedSourceCardWithoutData,
} from './FeedSourceCard'

type Stub = {
  type: 'feed' | 'list'
  uri: string
  creatorHandle: string
  creatorDid: string
  displayName: string
  avatar?: string
  description?: object
  likeCount?: number | null
}
const mockFeed: Stub = {
  type: 'feed',
  uri: 'at://did:plc:test/app.bsky.feed.generator/key',
  creatorHandle: 'example.test',
  creatorDid: 'did:plc:test',
  displayName: 'Test source',
  avatar: 'https://example.test/a',
  description: {},
  likeCount: 2,
}
const mockList: Stub = {
  ...mockFeed,
  type: 'list',
  uri: 'at://did:plc:test/app.bsky.graph.list/list-key',
}
let mockQuery: {data?: Stub; error?: unknown} = {}
const mockHydrateGenerator = jest.fn((_data: unknown) => mockFeed)
const mockHydrateList = jest.fn((_data: unknown) => mockList)
const mockUseQuery = jest.fn((_props: unknown) => mockQuery)
type LinkProps = {children: ReactNode; style: unknown[]; to: {screen: string}}
const mockLink = jest.fn((_props: LinkProps) => {})
const mockAvatar = jest.fn((_props: unknown) => {})
type DescriptionProps = {value: unknown; numberOfLines: number}
const mockDescription = jest.fn((_props: DescriptionProps) => {})
type SkeletonProps = {style: unknown[]}
const mockSkeleton = jest.fn((_props: SkeletonProps) => {})
const mockMissing = jest.fn((_props: {error: unknown}) => {})

jest.mock('#/alf', () => {
  const atoms = new Proxy({}, {get: (_target, key) => ({[String(key)]: true})})
  return {atoms, useTheme: () => ({atoms})}
})
jest.mock('#/state/queries/feed', () => ({
  hydrateFeedGenerator: (value: unknown) => mockHydrateGenerator(value),
  hydrateList: (value: unknown) => mockHydrateList(value),
  useFeedSourceInfoQuery: (props: unknown) => mockUseQuery(props),
}))
jest.mock('#/state/queries/feedSourceInfo', () => ({
  hydrateFeedGenerator: (value: unknown) => mockHydrateGenerator(value),
  hydrateList: (value: unknown) => mockHydrateList(value),
  useFeedSourceInfoQuery: (props: unknown) => mockUseQuery(props),
  kind: (value: Stub) => value.type,
  uri: (value: Stub) => value.uri,
  creatorHandle: (value: Stub) => value.creatorHandle,
  creatorDid: (value: Stub) => value.creatorDid,
  displayName: (value: Stub) => value.displayName,
  avatar: (value: Stub) => value.avatar,
  description: (value: Stub) => value.description,
  likeCount: (value: Stub) => value.likeCount,
}))
jest.mock('#/components/Link', () => ({
  Link: function Link(props: LinkProps) {
    'use no memo'
    mockLink(props)
    return <MockView>{props.children}</MockView>
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: function Text({children}: {children: ReactNode}) {
    'use no memo'
    return <MockText>{children}</MockText>
  },
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: function UserAvatar(props: unknown) {
    'use no memo'
    mockAvatar(props)
    return null
  },
}))
jest.mock('#/components/RichText', () => ({
  RichText: function RichText(props: DescriptionProps) {
    'use no memo'
    mockDescription(props)
    return null
  },
}))
jest.mock('#/components/FeedCardSkeleton', () => {
  function FeedCardSkeleton(props: SkeletonProps) {
    'use no memo'
    mockSkeleton(props)
    return null
  }
  return {FeedCardSkeleton, make: FeedCardSkeleton}
})
jest.mock('./MissingFeed', () => {
  function MissingFeed(props: {error: unknown}) {
    'use no memo'
    mockMissing(props)
    return null
  }
  return {MissingFeed, make: MissingFeed}
})

// Feed stubs are intentionally minimal open SDK objects; the exact raw object
// passed through to hydration is the boundary under test, not SDK validation.
const rawProps = FeedSourceCard as unknown as ComponentType<
  Record<string, unknown>
>
const Loaded = FeedSourceCardLoaded as unknown as ComponentType<
  Record<string, unknown>
>
const Card = rawProps
const style = {margin: 7}
function providers(node: ReactNode) {
  return <I18nProvider i18n={i18n}>{node}</I18nProvider>
}
beforeEach(() => {
  jest.clearAllMocks()
  mockQuery = {}
  i18n.loadAndActivate({locale: 'en', messages})
})

test.each([
  ['app.bsky.feed.defs#generatorView', mockFeed, 'CustomFeed', 'key'],
  ['app.bsky.graph.defs#listView', mockList, 'ProfileList', 'list-key'],
] as const)(
  'hydrates %s without copying its input or querying',
  async ($type, feed, screen, rkey) => {
    const symbol = Symbol('sdk-extra')
    const feedData = {$type, [symbol]: 42}
    const tree = await renderAsync(
      providers(
        <Card
          feedUri={feed.uri}
          feedData={feedData}
          showLikes
          showDescription
          style={style}
        />,
      ),
    )
    const hydrate =
      feed.type === 'feed' ? mockHydrateGenerator : mockHydrateList
    expect(hydrate.mock.calls[0][0]).toBe(feedData)
    expect(mockUseQuery).not.toHaveBeenCalled()
    expect(mockAvatar.mock.calls[0][0]).toEqual({
      type: 'algo',
      size: 36,
      avatar: feed.avatar,
    })
    expect(mockDescription.mock.calls[0][0].value).toBe(feed.description)
    expect(mockDescription.mock.calls[0][0].numberOfLines).toBe(3)
    expect(mockLink.mock.calls[0][0]).toMatchObject({
      testID: `feed-${feed.displayName}`,
      to: {screen, params: {name: feed.creatorDid, rkey}},
    })
    expect(mockLink.mock.calls[0][0].style[3]).toBe(false)
    expect(mockLink.mock.calls[0][0].style[5]).toBe(style)
    expect(tree.getByText(feed.displayName)).toBeTruthy()
    expect(tree.queryByText('Liked by 2 users') !== null).toBe(
      feed.type === 'feed',
    )
    await tree.unmountAsync()
  },
)

test.each([0, 1, 2, null, NaN])(
  'preserves likes fallback/plural for %s',
  async likeCount => {
    const tree = await renderAsync(
      providers(
        <Loaded
          feedUri={mockFeed.uri}
          feed={{...mockFeed, likeCount}}
          showLikes
          link={false}
        />,
      ),
    )
    expect(
      tree.getByText(
        `Liked by ${likeCount || 0} ${likeCount === 1 ? 'user' : 'users'}`,
      ),
    ).toBeTruthy()
    expect(mockLink).not.toHaveBeenCalled()
    expect(mockDescription).not.toHaveBeenCalled()
    await tree.unmountAsync()
  },
)

test('no data queries by exact URI and retains loading and raw error branches', async () => {
  const tree = await renderAsync(
    providers(
      <FeedSourceCardWithoutData
        feedUri={mockFeed.uri}
        showMinimalPlaceholder
        hideTopBorder
        style={style}
      />,
    ),
  )
  expect(mockUseQuery).toHaveBeenCalledWith({uri: mockFeed.uri})
  expect(mockSkeleton.mock.calls[0][0]).toMatchObject({
    showTopBorder: false,
    showDescription: false,
  })
  expect(mockSkeleton.mock.calls[0][0].style[1]).toBe(false)
  expect(mockSkeleton.mock.calls[0][0].style[3]).toBe(style)
  await tree.unmountAsync()
  mockQuery = {error: new Error('test failure')}
  const failed = await renderAsync(
    providers(
      <FeedSourceCardWithoutData
        feedUri={mockFeed.uri}
        hideTopBorder
        style={style}
      />,
    ),
  )
  expect(mockMissing.mock.calls[0][0]).toMatchObject({
    uri: mockFeed.uri,
    style,
    hideTopBorder: true,
  })
  expect(mockMissing.mock.calls[0][0].error).toBe(mockQuery.error)
  await failed.unmountAsync()
})

test('rest props override hydrated values in the original component call order', async () => {
  const tree = await renderAsync(
    providers(
      <Card
        feedUri={mockFeed.uri}
        feedData={{$type: 'app.bsky.feed.defs#generatorView'}}
        feed={mockList}
      />,
    ),
  )
  expect(mockHydrateGenerator).toHaveBeenCalledTimes(1)
  expect(mockLink.mock.calls[0][0].to.screen).toBe('ProfileList')
  await tree.unmountAsync()
})
