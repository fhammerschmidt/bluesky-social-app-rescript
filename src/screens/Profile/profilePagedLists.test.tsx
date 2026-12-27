import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {LikedByList} from '#/components/LikedByList'
import {ProfileKnownFollowersScreen} from './ProfileKnownFollowersScreen'

type P = Record<string, unknown>
let mockResolvedDid: string | undefined
let mockResolvedUri: unknown
let mockResolveError: unknown
let mockResolveLoading = false
let mockData: unknown
let mockLoading = false
let mockFetching = false
let mockHasNext = true
let mockError: unknown
const mockTrace: unknown[][] = []
const mockRefetch = jest.fn(() => Promise.resolve())
const mockFetch = jest.fn(() => Promise.resolve())
const mockList = jest.fn((_p: P) => {})
const mockFooter = jest.fn((_p: P) => {})
const mockPlaceholder = jest.fn((_p: P) => {})
const mockProfileCard = jest.fn((_p: P) => {})
const mockResolveDid = jest.fn((_name: string) => ({
  data: mockResolvedDid,
  error: mockResolveError,
  isLoading: mockResolveLoading,
}))
const mockResolveUri = jest.fn((_uri: string) => ({
  data: mockResolvedUri,
  error: mockResolveError,
  isLoading: mockResolveLoading,
}))
const mockQuery = jest.fn((_id: string | undefined) => ({
  data: mockData,
  isLoading: mockLoading,
  isFetchingNextPage: mockFetching,
  hasNextPage: mockHasNext,
  error: mockError,
  refetch: mockRefetch,
  fetchNextPage: mockFetch,
}))
const mockClean = jest.fn((error: unknown) => (error ? 'error message' : ''))
const mockLog = jest.fn((m: string, p: unknown) => {
  mockTrace.push(['log', m, p])
})
jest.mock('#/state/queries/resolveUri', () => ({
  useResolveDidQuery: (name: string) => mockResolveDid(name),
  useResolveUriQuery: (uri: string) => mockResolveUri(uri),
}))
jest.mock('#/state/queries/KnownFollowersQueries', () => ({
  useProfileKnownFollowersQuery: (id: string | undefined) => mockQuery(id),
}))
jest.mock('#/state/queries/PostLikedByQueries', () => ({
  useLikedByQuery: (id: string | undefined) => mockQuery(id),
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (p: unknown) => mockClean(p),
}))
jest.mock('#/lib/hooks/useInitialNumToRender', () => ({
  useInitialNumToRender: () => 9,
}))
jest.mock('#/logger', () => ({
  logger: {error: (m: string, p: unknown) => mockLog(m, p)},
}))
jest.mock('#/components/Layout', () => ({
  Screen: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Header: {
    Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
    BackButton: () => null,
    Content: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
    TitleText: ({children}: PropsWithChildren) => (
      <MockText>{children}</MockText>
    ),
    Slot: () => null,
  },
}))
jest.mock('#/components/Lists', () => {
  const footer = (p: P) => {
    'use no memo'
    mockFooter(p)
    return null
  }
  const placeholder = (p: P) => {
    'use no memo'
    mockPlaceholder(p)
    return <MockText>{String(p.emptyMessage)}</MockText>
  }
  return {
    ListFooter: footer,
    ListMaybePlaceholder: placeholder,
    Footer$make: footer,
    Placeholder$make: placeholder,
  }
})
jest.mock('#/view/com/profile/ProfileCard', () => ({
  ProfileCardWithFollowBtn: (p: P) => {
    'use no memo'
    mockProfileCard(p)
    return <MockText>card</MockText>
  },
}))
jest.mock('#/view/com/util/List', () => ({
  List: (p: P) => {
    'use no memo'
    mockList(p)
    const items = p.data as unknown[]
    const render = p.renderItem as (mockItem: {
      item: unknown
      index: number
    }) => React.ReactElement
    return (
      <MockView>
        {items.map((item, index) => render({item, index}))}
        {p.ListFooterComponent as React.ReactNode}
      </MockView>
    )
  },
}))

const profile1 = {did: 'did:plc:a', handle: 'a.test'}
const profile2 = {did: 'did:plc:b', handle: 'b.test'}
const route = {route: {params: {name: 'owner.test'}}} as Parameters<
  typeof ProfileKnownFollowersScreen
>[0]
const uri = 'at://owner.test/app.bsky.labeler.service/self'
const latest = (fn: jest.Mock<void, [P]>): P => {
  const p = fn.mock.calls.at(-1)?.[0]
  if (!p) throw new Error('Missing component call')
  return p
}
function reset() {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockResolvedDid = undefined
  mockResolvedUri = undefined
  mockResolveError = undefined
  mockResolveLoading = false
  mockData = undefined
  mockLoading = false
  mockFetching = false
  mockHasNext = true
  mockError = undefined
  mockRefetch.mockResolvedValue(undefined)
  mockFetch.mockResolvedValue(undefined)
}
describe.each([['port', ProfileKnownFollowersScreen, LikedByList]] as const)(
  'profile paginated lists %s',
  (_name, Followers, Likes) => {
    beforeEach(reset)
    test.each(['followers', 'likes'] as const)(
      '%s empty/error/loading and retry identity',
      async kind => {
        i18n.loadAndActivate({locale: 'en', messages: en})
        mockResolveLoading = true
        const render = () => (
          <I18nProvider i18n={i18n}>
            {kind === 'followers' ? (
              <Followers {...route} />
            ) : (
              <Likes uri={uri} />
            )}
          </I18nProvider>
        )
        const tree = await renderAsync(render())
        expect(latest(mockPlaceholder)).toMatchObject({
          isLoading: true,
          isError: false,
          emptyType: 'results',
          topBorder: false,
          sideBorders: false,
          onRetry: undefined,
        })
        expect(mockQuery).toHaveBeenCalledWith(undefined)
        expect(
          kind === 'followers' ? mockResolveDid : mockResolveUri,
        ).toHaveBeenCalledWith(kind === 'followers' ? 'owner.test' : uri)
        const first = {message: 'resolve', RE_EXN_ID: 'spoof'}
        const second = {message: 'query'}
        mockResolveLoading = false
        mockResolveError = first
        mockError = second
        mockResolvedDid = 'did:plc:owner'
        mockResolvedUri = {
          uri: 'at://did:plc:owner/app.bsky.labeler.service/self',
        }
        await tree.rerenderAsync(render())
        expect(latest(mockPlaceholder)).toMatchObject({
          isLoading: false,
          isError: true,
          errorMessage: 'error message',
          onRetry: mockRefetch,
        })
        expect(mockClean.mock.calls.at(-1)?.[0]).toBe(first)
        expect(mockQuery).toHaveBeenCalledWith(
          kind === 'followers'
            ? mockResolvedDid
            : (mockResolvedUri as {uri: string}).uri,
        )
        expect(mockList).not.toHaveBeenCalled()
        await tree.unmountAsync()
      },
    )

    test.each(['followers', 'likes'] as const)(
      '%s lists preserve item/key/row order, refresh and raw rejection timing',
      async kind => {
        i18n.loadAndActivate({locale: 'en', messages: en})
        const first = kind === 'followers' ? profile1 : {actor: profile1}
        const second = kind === 'followers' ? profile2 : {actor: profile2}
        const pageKey = kind === 'followers' ? 'followers' : 'likes'
        mockData = {pages: [{[pageKey]: [first]}, {[pageKey]: [second]}]}
        const render = () => (
          <I18nProvider i18n={i18n}>
            {kind === 'followers' ? (
              <Followers {...route} />
            ) : (
              <Likes uri={uri} />
            )}
          </I18nProvider>
        )
        const tree = await renderAsync(render())
        const p = latest(mockList)
        expect(p.data).toEqual([first, second])
        expect(p).toMatchObject({
          refreshing: false,
          initialNumToRender: 9,
          windowSize: 11,
          sideBorders: false,
          onEndReachedThreshold: kind === 'followers' ? 4 : 3,
        })
        expect(p.desktopFixedHeight).toBe(
          kind === 'followers' ? true : undefined,
        )
        expect(mockProfileCard.mock.calls.map(([p]) => p)).toEqual([
          {profile: profile1, noBorder: true},
          {profile: profile2, noBorder: false},
        ])
        const key = p.keyExtractor as (p: unknown) => string
        expect(key(first)).toBe(profile1.did)
        expect(key(second)).toBe(profile2.did)
        expect(latest(mockFooter).onRetry).toBe(mockFetch)
        expect(latest(mockFooter).error).toBe('')
        const refresh = p.onRefresh as () => Promise<void>
        const next = p.onEndReached as () => Promise<void>
        let resolveRefresh: () => void = () => {}
        mockRefetch.mockImplementationOnce(
          () =>
            new Promise<void>(resolve => {
              resolveRefresh = resolve
              mockTrace.push(['refetch'])
            }),
        )
        let awaiting: Promise<void> | undefined
        await act(async () => {
          awaiting = refresh()
          await Promise.resolve()
        })
        expect(latest(mockList).refreshing).toBe(true)
        expect(latest(mockList).onRefresh).toBe(refresh)
        expect(latest(mockList).onEndReached).toBe(next)
        expect(mockTrace).toEqual([['refetch']])
        await act(async () => {
          resolveRefresh()
          await awaiting
        })
        expect(latest(mockList).refreshing).toBe(false)
        const raw = {message: {raw: true}, RE_EXN_ID: 'spoof'}
        // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Preserve raw JS catch.
        mockRefetch.mockRejectedValueOnce(raw)
        await act(async () => {
          await refresh()
        })
        expect(latest(mockList).refreshing).toBe(false)
        expect(mockLog.mock.calls.at(-1)?.[0]).toBe(
          kind === 'followers'
            ? 'Failed to refresh followers'
            : 'Failed to refresh likes',
        )
        expect(
          (mockLog.mock.calls.at(-1)?.[1] as {message: unknown}).message,
        ).toBe(raw)
        // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Preserve arbitrary raw JS rejection.
        mockFetch.mockRejectedValueOnce(raw)
        await act(async () => {
          await next()
        })
        expect(mockLog.mock.calls.at(-1)?.[0]).toBe(
          kind === 'followers'
            ? 'Failed to load more followers'
            : 'Failed to load more likes',
        )
        expect(
          (mockLog.mock.calls.at(-1)?.[1] as {message: unknown}).message,
        ).toBe(raw)
        expect(latest(mockList).data).toBe(p.data)
        expect(latest(mockList).onRefresh).toBe(refresh)
        expect(latest(mockList).onEndReached).toBe(next)
        await tree.unmountAsync()
      },
    )

    test.each(['followers', 'likes'] as const)(
      '%s paging guard retains exact resolve-error distinction',
      async kind => {
        i18n.loadAndActivate({locale: 'en', messages: en})
        mockData = {
          pages: [
            kind === 'followers'
              ? {followers: [profile1]}
              : {likes: [{actor: profile1}]},
          ],
        }
        const render = () => (
          <I18nProvider i18n={i18n}>
            {kind === 'followers' ? (
              <Followers {...route} />
            ) : (
              <Likes uri={uri} />
            )}
          </I18nProvider>
        )
        mockFetching = true
        const tree = await renderAsync(render())
        await act(async () => {
          await (latest(mockList).onEndReached as () => Promise<void>)()
        })
        expect(mockFetch).not.toHaveBeenCalled()
        mockFetching = false
        mockHasNext = false
        await tree.rerenderAsync(render())
        await act(async () => {
          await (latest(mockList).onEndReached as () => Promise<void>)()
        })
        expect(mockFetch).not.toHaveBeenCalled()
        mockHasNext = true
        const resolveError = {message: 'resolve'}
        mockResolveError = resolveError
        await tree.rerenderAsync(render())
        await act(async () => {
          await (latest(mockList).onEndReached as () => Promise<void>)()
        })
        expect(mockFetch.mock.calls.length).toBe(kind === 'followers' ? 1 : 0)
        expect(latest(mockFooter).error).toBe(
          kind === 'followers' ? '' : 'error message',
        )
        mockFetch.mockClear()
        mockError = {message: 'query'}
        await tree.rerenderAsync(render())
        await act(async () => {
          await (latest(mockList).onEndReached as () => Promise<void>)()
        })
        expect(mockFetch).not.toHaveBeenCalled()
        await tree.unmountAsync()
      },
    )
  },
)
