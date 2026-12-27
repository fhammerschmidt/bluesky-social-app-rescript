import {QueryClient} from '@tanstack/react-query'
import {act, renderHook} from '@testing-library/react-native'

import type * as ProfileShadowModule from '#/state/cache/profileShadow'
import {type app} from '#/lexicons'

// Only unrelated delegates are stubbed. Actor-search and both list-member
// family walkers, blocked/muted accounts, profile reads, grouped notifications and group-chat members/requests read
// the actual TanStack Query cache below.
const empty = {findAllProfilesInQueryData: () => []}
for (const path of [
  '#/state/queries/explore-feed-previews',
  '#/state/queries/findContactsQueries',
  '#/state/queries/messages/conversationQueries',
  '#/state/queries/messages/listConversations',
  '#/state/queries/LegacyPostFeedCache',
  '#/state/queries/QuoteQueryCache',
  '#/state/queries/search-posts-v2',
  '#/state/queries/suggestedFollowsQueries',
  '#/state/queries/trending/useGetSuggestedOnboardingUsersQuery',
  '#/state/queries/trending/useGetSuggestedUsersForDiscoverQuery',
  '#/state/queries/trending/useGetSuggestedUsersForExploreQuery',
  '#/state/queries/trending/useGetSuggestedUsersForSeeMoreQuery',
  '#/state/queries/usePostThread/queryCache',
  '#/screens/Atmosphere/ActivityList/useActivityListQuery',
  '#/screens/Atmosphere/ActivityTab/data/useActivityFeedQuery',
  '#/screens/Atmosphere/ActivityTab/data/useRecommendedPublicationsQuery',
])
  jest.doMock(path, () => empty)
// Cache traversal doesn't mount query hooks or initialize unrelated native UI.
jest.mock(
  '#/state/queries/notifications/grouped/GroupedNotificationHooks',
  () => ({}),
)
jest.mock('#/state/session', () => ({useAppviewClient: jest.fn()}))
const shadow =
  require('#/state/cache/profileShadow') as typeof ProfileShadowModule

test('real mixed actor-search, lists, blocked/muted accounts, profiles and grouped notification cache families receive one batched shadow update by raw object identity', () => {
  const client = new QueryClient()
  const did = 'did:plc:abcdefghijklmnopqrstuvwx'
  const following = 'at://did:plc:me/app.bsky.graph.follow/follow'
  const profile = (handle: string, actor = did) =>
    ({did: actor, handle, viewer: {}}) as app.bsky.actor.defs.ProfileView
  const listKey = [
    'list-members',
    'at://did:plc:creator/app.bsky.graph.list/list',
  ]
  const allKey = ['list-members-all', listKey[1]]
  const actorKey = ['actor-search', 'search', 25]
  client.setQueryData(listKey, {
    pages: [{list: {creator: profile('list.test')}, items: []}],
    pageParams: [undefined],
  })
  client.setQueryData(allKey, [{subject: profile('all.test')}])
  client.setQueryData(actorKey, {
    pages: [
      {
        actors: [
          profile('actor.test'),
          profile('other.test', 'did:plc:zzzzzzzzzzzzzzzzzzzzzzzz'),
        ],
      },
    ],
    pageParams: [undefined],
  })
  const groupedKey = ['grouped-notifications', {feed: 'all'}, {}]
  const groupActorsKey = ['group-actors', {notificationId: 'n'}, {}]
  client.setQueryData(groupedKey, {
    pages: [
      {
        notifications: [
          {
            type: 'follow',
            id: 'n',
            isRead: false,
            indexedAt: '2026-10-08T12:00:00.000Z',
            count: 2,
            actorDids: [did],
            actors: [profile('notification.test')],
          },
        ],
      },
    ],
    pageParams: [undefined],
  })
  client.setQueryData(groupActorsKey, {
    pages: [{dids: [did], profiles: [profile('show-more.test')]}],
    pageParams: [[did]],
  })
  const groupMembersKey = ['listConvoMembers', {convoId: 'group'}, {}]
  const convoRequestsKey = ['convo-request-list', 10]
  client.setQueryData(groupMembersKey, [profile('member.test')])
  client.setQueryData(convoRequestsKey, {
    pages: [
      {
        requests: [
          {
            $type: 'chat.bsky.convo.defs#convoView',
            members: [profile('incoming.test')],
          },
          {
            $type: 'chat.bsky.group.defs#joinRequestConvoView',
            owner: profile('outgoing.test'),
          },
        ],
      },
    ],
    pageParams: [undefined],
  })
  const singleProfileKey = ['profile', did]
  const manyProfilesKey = ['profiles', [did]]
  client.setQueryData(singleProfileKey, profile('single.test'))
  client.setQueryData(manyProfilesKey, {profiles: [profile('many.test')]})
  const singleProfile =
    client.getQueryData<app.bsky.actor.defs.ProfileView>(singleProfileKey)!
  const manyProfile = client.getQueryData<{
    profiles: app.bsky.actor.defs.ProfileView[]
  }>(manyProfilesKey)!.profiles[0]
  function related<T>(
    key: string[],
    page: T,
    get: (page: T) => app.bsky.actor.defs.ProfileView,
  ) {
    client.setQueryData(key, {pages: [page], pageParams: [undefined]})
    return get(client.getQueryData<{pages: T[]}>(key)!.pages[0])
  }
  const postUri = 'at://did:plc:creator/app.bsky.feed.post/post'
  const relatedProfiles = [
    related(
      ['profile-follows', did, 'latest'],
      {follows: [profile('follows.test')]},
      page => page.follows[0],
    ),
    related(
      ['profile-followers', did, 'latest'],
      {followers: [profile('followers.test')]},
      page => page.followers[0],
    ),
    related(
      ['profile-known-followers', did],
      {followers: [profile('known.test')]},
      page => page.followers[0],
    ),
    related(
      ['liked-by', postUri],
      {likes: [{actor: profile('liked.test')}]},
      page => page.likes[0].actor,
    ),
    related(
      ['post-reposted-by', postUri],
      {repostedBy: [profile('reposted.test')]},
      page => page.repostedBy[0],
    ),
    related(
      ['activity-subscriptions'],
      {subscriptions: [profile('subscribed.test')]},
      page => page.subscriptions[0],
    ),
  ]
  const blockedKey = ['my-blocked-accounts']
  const mutedKey = ['my-muted-accounts']
  client.setQueryData(blockedKey, {
    pages: [{blocks: [profile('blocked.test')]}],
    pageParams: [undefined],
  })
  client.setQueryData(mutedKey, {
    pages: [{mutes: [profile('muted.test')]}],
    pageParams: [undefined],
  })
  const blockedProfile = client.getQueryData<{
    pages: Array<{blocks: app.bsky.actor.defs.ProfileView[]}>
  }>(blockedKey)!.pages[0].blocks[0]
  const mutedProfile = client.getQueryData<{
    pages: Array<{mutes: app.bsky.actor.defs.ProfileView[]}>
  }>(mutedKey)!.pages[0].mutes[0]
  const groupMember =
    client.getQueryData<app.bsky.actor.defs.ProfileView[]>(groupMembersKey)![0]
  const [incoming, outgoing] = client.getQueryData<{
    pages: Array<{
      requests: Array<{
        members?: app.bsky.actor.defs.ProfileView[]
        owner?: app.bsky.actor.defs.ProfileView
      }>
    }>
  }>(convoRequestsKey)!.pages[0].requests
  const incomingMember = incoming.members![0]
  const outgoingOwner = outgoing.owner!
  const notificationProfile = client.getQueryData<{
    pages: Array<{
      notifications: Array<{actors: app.bsky.actor.defs.ProfileView[]}>
    }>
  }>(groupedKey)!.pages[0].notifications[0].actors[0]
  const loadedProfile = client.getQueryData<{
    pages: Array<{profiles: app.bsky.actor.defs.ProfileView[]}>
  }>(groupActorsKey)!.pages[0].profiles[0]
  const listProfile = client.getQueryData<{
    pages: Array<{list: {creator: app.bsky.actor.defs.ProfileView}}>
  }>(listKey)!.pages[0].list.creator
  const allProfile =
    client.getQueryData<Array<{subject: app.bsky.actor.defs.ProfileView}>>(
      allKey,
    )![0].subject
  const [actorProfile, unrelated] = client.getQueryData<{
    pages: Array<{actors: app.bsky.actor.defs.ProfileView[]}>
  }>(actorKey)!.pages[0].actors
  const copy = {...actorProfile}
  expect(
    new Set([
      listProfile,
      allProfile,
      actorProfile,
      notificationProfile,
      loadedProfile,
      groupMember,
      incomingMember,
      outgoingOwner,
      blockedProfile,
      mutedProfile,
      singleProfile,
      manyProfile,
      ...relatedProfiles,
    ]).size,
  ).toBe(18)
  const broad = jest.fn()
  const unlisten = shadow.listenProfileShadowUpdate(broad)
  let renders = 0
  const hook = renderHook(() => {
    renders++
    return {
      list: shadow.useProfileShadow(listProfile),
      all: shadow.useProfileShadow(allProfile),
      actor: shadow.useProfileShadow(actorProfile),
      notification: shadow.useProfileShadow(notificationProfile),
      loaded: shadow.useProfileShadow(loadedProfile),
      groupMember: shadow.useProfileShadow(groupMember),
      incomingMember: shadow.useProfileShadow(incomingMember),
      outgoingOwner: shadow.useProfileShadow(outgoingOwner),
      blocked: shadow.useProfileShadow(blockedProfile),
      muted: shadow.useProfileShadow(mutedProfile),
      single: shadow.useProfileShadow(singleProfile),
      many: shadow.useProfileShadow(manyProfile),
      copy: shadow.useProfileShadow(copy),
      unrelated: shadow.useProfileShadow(unrelated),
      apply: shadow.useApplyProfileShadow(),
    }
  })
  const before = renders
  const initialApply = hook.result.current.apply
  expect(hook.result.current.actor.viewer?.following).toBeUndefined()
  act(() => shadow.updateProfileShadow(client, did, {followingUri: following}))
  expect(renders - before).toBe(1)
  expect(hook.result.current.apply).not.toBe(initialApply)
  expect(broad.mock.calls).toEqual([[{did, shadow: {followingUri: following}}]])
  for (const key of [
    'list',
    'all',
    'actor',
    'notification',
    'loaded',
    'groupMember',
    'incomingMember',
    'outgoingOwner',
    'blocked',
    'muted',
    'single',
    'many',
  ] as const)
    expect(hook.result.current[key].viewer?.following).toBe(following)
  for (const raw of [
    listProfile,
    allProfile,
    actorProfile,
    notificationProfile,
    loadedProfile,
    groupMember,
    incomingMember,
    outgoingOwner,
    blockedProfile,
    mutedProfile,
    singleProfile,
    manyProfile,
    ...relatedProfiles,
  ])
    expect(hook.result.current.apply(raw).viewer?.following).toBe(following)
  expect(hook.result.current.copy.viewer?.following).toBeUndefined()
  expect(hook.result.current.unrelated.viewer?.following).toBeUndefined()
  expect(hook.result.current.apply(copy).viewer?.following).toBeUndefined()
  unlisten()
  hook.unmount()
  client.clear()
})

test('optional shadow hook rereads the SDK DID and retains selector identity until an update', () => {
  const client = new QueryClient()
  const profile = {
    did: 'did:plc:a',
    handle: 'a.test',
  } as app.bsky.actor.defs.ProfileView
  let reads = 0
  Object.defineProperty(profile, 'did', {
    get() {
      reads++
      return 'did:plc:a'
    },
  })
  const hook = renderHook(
    ({show}: {show: boolean}) => ({
      profile: shadow.useMaybeProfileShadow(show ? profile : undefined),
      apply: shadow.useApplyProfileShadow(),
    }),
    {initialProps: {show: true}},
  )
  const initial = hook.result.current.apply
  expect(hook.result.current.profile).toBe(profile)
  const before = reads
  hook.rerender({show: true})
  expect(reads).toBeGreaterThan(before)
  expect(hook.result.current.apply).toBe(initial)
  act(() => shadow.updateProfileShadow(client, 'did:plc:other', {muted: true}))
  expect(hook.result.current.apply).not.toBe(initial)
  hook.rerender({show: false})
  expect(hook.result.current.profile).toBeUndefined()
  hook.unmount()
  client.clear()
})

test('author filter listens to newly tracked DIDs and retains author insertion order', () => {
  const client = new QueryClient()
  const dataFor = (did: string) =>
    [{slices: [{items: [{post: {author: {did}}}]}]}] as unknown as Parameters<
      typeof shadow.usePostAuthorShadowFilter
    >[0]
  const first = dataFor('did:plc:a'),
    second = dataFor('did:plc:b')
  shadow.updateProfileShadow(client, 'did:plc:a', {muted: true})
  const hook = renderHook(
    ({data}: {data: typeof first}) => shadow.usePostAuthorShadowFilter(data),
    {initialProps: {data: first}},
  )
  expect(hook.result.current).toEqual([])
  const empty = hook.result.current
  hook.rerender({data: first})
  expect(hook.result.current).toBe(empty)
  act(() => shadow.updateProfileShadow(client, 'did:plc:a', {muted: true}))
  expect(hook.result.current).toEqual(['did:plc:a'])
  hook.rerender({data: second})
  act(() => shadow.updateProfileShadow(client, 'did:plc:b', {blockingUri: 'x'}))
  expect(hook.result.current).toEqual(['did:plc:a', 'did:plc:b'])
  act(() => shadow.updateProfileShadow(client, 'did:plc:a', {muted: false}))
  expect(hook.result.current).toEqual(['did:plc:b'])
  act(() => shadow.updateProfileShadow(client, 'did:plc:a', {muted: true}))
  expect(hook.result.current).toEqual(['did:plc:a', 'did:plc:b'])
  act(() =>
    shadow.updateProfileShadow(client, 'did:plc:b', {blockingUri: undefined}),
  )
  expect(hook.result.current).toEqual(['did:plc:a', 'did:plc:b'])
  hook.unmount()
  client.clear()
})
