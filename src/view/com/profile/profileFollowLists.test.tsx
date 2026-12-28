import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {ProfileFollowers} from './ProfileFollowers'
import {ProfileFollows} from './ProfileFollows'

type P = Record<string, unknown>
let mockResolvedDid: string | undefined
let mockCurrentAccount: unknown
let mockResolveError: unknown
let mockResolveLoading = false
let mockData: unknown
let mockLoading = false
let mockFetching = false
let mockHasNext = true
let mockError: unknown
let mockNative = true
let mockWeb = false
let mockFeatureSort = true
let mockContactsDisabled = false
let mockContactsAllowed = true
let mockPromoDismissed = false
const mockTrace: unknown[][] = []
const mockRefetch = jest.fn(() => Promise.resolve())
const mockFetch = jest.fn(() => Promise.resolve())
const mockList = jest.fn((_p: P) => {})
const mockFooter = jest.fn((_p: P) => {})
const mockPlaceholder = jest.fn((_p: P) => {})
const mockProfileCard = jest.fn((_p: P) => {})
const mockPromo = jest.fn((_p: P) => {})
const mockNux = jest.fn()
const mockDismiss = jest.fn((_v: boolean) => {})
const mockResolve = jest.fn((_name: string) => ({
  data: mockResolvedDid,
  error: mockResolveError,
  isLoading: mockResolveLoading,
}))
const mockQuery = jest.fn((_id: string | undefined, _options: unknown) => ({
  data: mockData,
  isLoading: mockLoading,
  isFetchingNextPage: mockFetching,
  hasNextPage: mockHasNext,
  error: mockError,
  refetch: mockRefetch,
  fetchNextPage: mockFetch,
}))
const mockMetric = jest.fn((_name: string, _p: unknown) => {})
const mockLog = jest.fn((_name: string, _p: unknown) => {})
const mockClean = jest.fn((error: unknown) => (error ? 'error message' : ''))
const mockFeatures = {
  FollowSortEnable: 'follow_sort:enable',
  ImportContactsSettingsDisable: 'import_contacts:settings:disable',
  enabled: jest.fn((feature: string) =>
    feature === 'follow_sort:enable' ? mockFeatureSort : mockContactsDisabled,
  ),
}
const mockAnalytics = {features: mockFeatures, metric: mockMetric}
const mockAction = {type: 'NAVIGATE', payload: {name: 'SearchTab'}}
const mockNavigation = {
  navigate: jest.fn((...args: unknown[]) => {
    mockTrace.push(['navigate', ...args])
  }),
  goBack: jest.fn(() => {
    mockTrace.push(['goBack'])
  }),
  dispatch: jest.fn((p: unknown) => {
    mockTrace.push(['dispatch', p])
  }),
  popToTop: jest.fn(() => {
    mockTrace.push(['popToTop'])
  }),
}
jest.mock('#/components/icons/SvgIconPeopleRemove2', () => ({
  PeopleRemove2_Stroke1_Corner0_Rounded: () => null,
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockCurrentAccount}),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/lib/routes/NavigationActions', () => ({
  getTabNavigationAction: () => mockAction,
}))
jest.mock('#/state/queries/resolveUri', () => ({
  useResolveDidQuery: (name: string) => mockResolve(name),
}))
jest.mock('#/state/queries/ProfileFollowersQueries', () => ({
  useProfileFollowersQuery: (id: string | undefined, options: unknown) =>
    mockQuery(id, options),
}))
jest.mock('#/state/queries/ProfileFollowsQueries', () => ({
  useProfileFollowsQuery: (id: string | undefined, options: unknown) =>
    mockQuery(id, options),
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
jest.mock('#/components/contacts/countryAllowlist', () => ({
  useIsFindContactsFeatureEnabledBasedOnGeolocation: () => mockContactsAllowed,
}))
jest.mock('#/features/inviteFriends/hooks/useFollowersPromoDismissed', () => ({
  useFollowersPromoDismissed: () => [mockPromoDismissed, mockDismiss],
}))
jest.mock('#/features/inviteFriends/components/FollowersPromoBanner', () => {
  const component = (p: P) => {
    'use no memo'
    mockPromo(p)
    return <MockText>followers promo</MockText>
  }
  return {FollowersPromoBanner: component, make: component}
})
jest.mock('#/components/contacts/FindContactsBannerNUX', () => {
  const component = () => {
    'use no memo'
    mockNux()
    return <MockText>contacts nux</MockText>
  }
  return {FindContactsBannerNUX: component, make: component}
})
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
jest.mock('./ProfileCard', () => ({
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
        {p.ListHeaderComponent as React.ReactNode}
        {items.map((item, index) => render({item, index}))}
        {p.ListFooterComponent as React.ReactNode}
      </MockView>
    )
  },
}))

const profile1 = {did: 'did:plc:a', handle: 'a.test'}
const profile2 = {did: 'did:plc:b', handle: 'b.test'}
const profile3 = {did: 'did:plc:c', handle: 'c.test'}
const profile4 = {did: 'did:plc:d', handle: 'd.test'}
const latest = (fn: jest.Mock<void, [P]>): P => {
  const p = fn.mock.calls.at(-1)?.[0]
  if (!p) throw new Error('Missing component call')
  return p
}
function reset() {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockResolvedDid = undefined
  mockCurrentAccount = undefined
  mockResolveError = undefined
  mockResolveLoading = false
  mockData = undefined
  mockLoading = false
  mockFetching = false
  mockHasNext = true
  mockError = undefined
  mockNative = true
  mockWeb = false
  mockFeatureSort = true
  mockAnalytics.features = mockFeatures
  mockContactsDisabled = false
  mockContactsAllowed = true
  mockPromoDismissed = false
  mockRefetch.mockResolvedValue(undefined)
  mockFetch.mockResolvedValue(undefined)
}
describe.each([['port', ProfileFollowers, ProfileFollows]] as const)(
  'profile follow lists %s',
  (_name, Followers, Follows) => {
    beforeEach(reset)
    test.each(['followers', 'follows'] as const)(
      '%s preserves sort, pageview/pagination and seen tracking',
      async kind => {
        i18n.loadAndActivate({locale: 'en', messages: en})
        mockResolvedDid = 'did:plc:owner'
        mockCurrentAccount = {did: 'did:plc:owner'}
        const itemKey = kind === 'followers' ? 'followers' : 'follows'
        const metricPrefix =
          kind === 'followers' ? 'profile:followers' : 'profile:following'
        mockData = {pages: [{[itemKey]: [profile1]}, {[itemKey]: [profile2]}]}
        const Screen = kind === 'followers' ? Followers : Follows
        const render = () => (
          <I18nProvider i18n={i18n}>
            <Screen name="owner.test" />
          </I18nProvider>
        )
        const tree = await renderAsync(render())
        expect(mockQuery).toHaveBeenCalledWith(mockResolvedDid, {
          sort: 'latest',
        })
        expect(mockMetric.mock.calls).toEqual([
          [
            metricPrefix + ':view',
            {
              contextProfileDid: mockResolvedDid,
              isOwnProfile: true,
              sort: 'latest',
            },
          ],
        ])
        expect(mockProfileCard.mock.calls.map(([p]) => p)).toEqual([
          {
            profile: profile1,
            noBorder: true,
            position: 1,
            contextProfileDid: mockResolvedDid,
          },
          {
            profile: profile2,
            noBorder: false,
            position: 2,
            contextProfileDid: mockResolvedDid,
          },
        ])
        const seen = latest(mockList).onItemSeen as (p: unknown) => void
        seen(profile2)
        seen(profile2)
        seen(profile4)
        expect(mockMetric.mock.calls.at(-1)).toEqual([
          'profileCard:seen',
          {
            profileDid: profile2.did,
            position: 2,
            contextProfileDid: mockResolvedDid,
            sort: 'latest',
          },
        ])
        expect(mockMetric.mock.calls.length).toBe(2)
        mockData = {
          pages: [
            {[itemKey]: [profile1]},
            {[itemKey]: [profile2]},
            {[itemKey]: [profile3]},
          ],
        }
        await tree.rerenderAsync(render())
        expect(mockMetric.mock.calls.at(-1)).toEqual([
          metricPrefix + ':paginate',
          {
            contextProfileDid: mockResolvedDid,
            itemCount: 3,
            page: 3,
            sort: 'latest',
          },
        ])
        const seen2 = latest(mockList).onItemSeen as (p: unknown) => void
        seen2(profile3)
        expect(mockMetric.mock.calls.at(-1)).toEqual([
          'profileCard:seen',
          {
            profileDid: profile3.did,
            position: 3,
            contextProfileDid: mockResolvedDid,
            sort: 'latest',
          },
        ])
        mockData = {
          pages: [
            {[itemKey]: [profile1]},
            {[itemKey]: [profile2]},
            {[itemKey]: [profile3, profile4]},
          ],
        }
        await tree.rerenderAsync(render())
        ;(latest(mockList).onItemSeen as (p: unknown) => void)(profile4)
        expect(mockMetric.mock.calls.length).toBe(4)
        mockResolvedDid = 'did:plc:other'
        mockFeatureSort = false
        await tree.rerenderAsync(render())
        expect(mockQuery).toHaveBeenCalledWith(mockResolvedDid, {sort: 'top'})
        expect(mockMetric.mock.calls.at(-1)).toEqual([
          metricPrefix + ':view',
          {
            contextProfileDid: mockResolvedDid,
            isOwnProfile: false,
            sort: 'top',
          },
        ])
        ;(latest(mockList).onItemSeen as (p: unknown) => void)(profile4)
        expect(mockMetric.mock.calls.at(-1)).toEqual([
          'profileCard:seen',
          {
            profileDid: profile4.did,
            position: 4,
            contextProfileDid: mockResolvedDid,
            sort: 'top',
          },
        ])
        // The original React Compiler evaluates the gate until the features object changes.
        mockAnalytics.features = {...mockFeatures}
        await tree.rerenderAsync(render())
        expect(mockMetric.mock.calls.at(-1)).toEqual([
          metricPrefix + ':view',
          {
            contextProfileDid: mockResolvedDid,
            isOwnProfile: false,
            sort: undefined,
          },
        ])
        ;(latest(mockList).onItemSeen as (p: unknown) => void)(profile2)
        expect(mockMetric.mock.calls.at(-1)).toEqual([
          'profileCard:seen',
          {
            profileDid: profile2.did,
            position: 2,
            contextProfileDid: mockResolvedDid,
            sort: undefined,
          },
        ])
        await tree.unmountAsync()
      },
    )

    test.each(['followers', 'follows'] as const)(
      '%s preserves unresolved sort, raw callback metadata and paging guard',
      async kind => {
        i18n.loadAndActivate({locale: 'en', messages: en})
        const itemKey = kind === 'followers' ? 'followers' : 'follows'
        const Screen = kind === 'followers' ? Followers : Follows
        mockData = {pages: [{[itemKey]: [profile1]}]}
        const render = () => (
          <I18nProvider i18n={i18n}>
            <Screen name="owner.test" />
          </I18nProvider>
        )
        const tree = await renderAsync(render())
        expect(mockQuery).toHaveBeenCalledWith(undefined, {sort: 'latest'})
        expect(mockMetric).not.toHaveBeenCalled()
        ;(latest(mockList).onItemSeen as (p: unknown) => void)(profile1)
        expect(mockMetric.mock.calls.at(-1)).toEqual([
          'profileCard:seen',
          {profileDid: profile1.did, position: 1, sort: 'latest'},
        ])
        expect(mockMetric.mock.calls.at(-1)?.[1]).not.toHaveProperty(
          'contextProfileDid',
        )
        expect(latest(mockList).onEndReachedThreshold).toBe(4)
        expect(latest(mockList).desktopFixedHeight).toBe(true)
        expect(latest(mockFooter).onRetry).toBe(mockFetch)
        const raw = {message: {raw: true}, RE_EXN_ID: 'spoof'}
        // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Preserve raw JS catch.
        mockRefetch.mockRejectedValueOnce(raw)
        const refresh = latest(mockList).onRefresh as () => unknown
        await act(async () => {
          expect(refresh()).toBeUndefined()
          await Promise.resolve()
        })
        expect(latest(mockList).refreshing).toBe(false)
        expect(mockLog.mock.calls.at(-1)?.[0]).toBe('Failed to refresh ' + kind)
        const key = kind === 'followers' ? 'message' : 'error'
        expect((mockLog.mock.calls.at(-1)?.[1] as P)[key]).toBe(raw)
        // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Preserve raw JS catch.
        mockFetch.mockRejectedValueOnce(raw)
        const next = latest(mockList).onEndReached as () => unknown
        await act(async () => {
          expect(next()).toBeUndefined()
          await Promise.resolve()
        })
        expect(mockLog.mock.calls.at(-1)?.[0]).toBe(
          'Failed to load more ' + kind,
        )
        expect((mockLog.mock.calls.at(-1)?.[1] as P)[key]).toBe(raw)
        mockFetch.mockClear()
        mockResolveError = {message: 'resolve'}
        await tree.rerenderAsync(render())
        await act(async () => {
          ;(latest(mockList).onEndReached as () => void)()
          await Promise.resolve()
        })
        expect(mockFetch).toHaveBeenCalledTimes(1)
        mockFetch.mockClear()
        mockError = {message: 'query'}
        await tree.rerenderAsync(render())
        await act(async () => {
          ;(latest(mockList).onEndReached as () => void)()
          await Promise.resolve()
        })
        expect(mockFetch).not.toHaveBeenCalled()
        await tree.unmountAsync()
      },
    )

    test('follower promo mirrors actual native gate, exact navigation/dismiss and empty action', async () => {
      i18n.loadAndActivate({locale: 'en', messages: en})
      mockResolvedDid = 'did:plc:owner'
      mockCurrentAccount = {did: 'did:plc:owner'}
      const render = () => (
        <I18nProvider i18n={i18n}>
          <Followers name="owner.test" />
        </I18nProvider>
      )
      const tree = await renderAsync(render())
      expect(tree.getByText('followers promo')).toBeTruthy()
      expect(tree.getByText('No followers yet')).toBeTruthy()
      const promo = latest(mockPromo)
      ;(promo.onPress as () => void)()
      ;(promo.onDismiss as () => void)()
      expect(mockTrace).toEqual([['navigate', 'FindContactsSettings']])
      expect(mockDismiss).toHaveBeenCalledWith(true)
      const button = latest(mockPlaceholder).emptyStateButton as P
      expect(button).toMatchObject({
        label: 'Go back',
        text: 'Go back',
        color: 'secondary',
        size: 'small',
      })
      ;(button.onPress as () => void)()
      expect(mockTrace.at(-1)).toEqual(['goBack'])
      mockPromoDismissed = true
      await tree.rerenderAsync(render())
      expect(tree.queryByText('followers promo')).toBeNull()
      mockPromoDismissed = false
      mockContactsDisabled = true
      await tree.rerenderAsync(render())
      expect(tree.queryByText('followers promo')).toBeNull()
      mockContactsDisabled = false
      mockContactsAllowed = false
      await tree.rerenderAsync(render())
      expect(tree.queryByText('followers promo')).toBeNull()
      mockContactsAllowed = true
      mockNative = false
      await tree.rerenderAsync(render())
      expect(tree.queryByText('followers promo')).toBeNull()
      await tree.unmountAsync()
    })

    test('follows suggested accounts native/web action and nonempty NUX', async () => {
      i18n.loadAndActivate({locale: 'en', messages: en})
      mockResolvedDid = 'did:plc:owner'
      mockCurrentAccount = {did: 'did:plc:owner'}
      const render = () => (
        <I18nProvider i18n={i18n}>
          <Follows name="owner.test" />
        </I18nProvider>
      )
      const tree = await renderAsync(render())
      expect(tree.getByText('You are not following anyone yet')).toBeTruthy()
      const button = latest(mockPlaceholder).emptyStateButton as P
      expect(button).toMatchObject({
        label: 'See suggested accounts',
        text: 'See suggested accounts',
        size: 'tiny',
        color: 'primary',
      })
      ;(button.onPress as () => void)()
      expect(mockTrace).toEqual([['dispatch', mockAction], ['popToTop']])
      mockTrace.length = 0
      mockWeb = true
      ;(button.onPress as () => void)()
      expect(mockTrace).toEqual([['navigate', 'Search', {}]])
      mockData = {pages: [{follows: [profile1]}]}
      await tree.rerenderAsync(render())
      expect(tree.getByText('contacts nux')).toBeTruthy()
      expect(mockNux).toHaveBeenCalled()
      await tree.unmountAsync()
    })
  },
)
