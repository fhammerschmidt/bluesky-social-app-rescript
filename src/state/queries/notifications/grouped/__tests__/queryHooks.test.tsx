import {type DidString} from '@atproto/syntax'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {
  createGroupActorsQueryKey,
  createGroupedNotificationsQueryKey,
  useGroupActorsQuery,
  useGroupedNotificationsQuery,
} from '#/state/queries/notifications/grouped'
import {
  createGroupedNotificationsFixture,
  VIEWER_DID,
} from '#/state/queries/notifications/grouped/__fixtures__'
import {hydratePage} from '#/state/queries/notifications/grouped/hydrate'
import {type ActorGroup} from '#/state/queries/notifications/grouped/types'
import {app} from '#/lexicons'

const mockViewerDid = VIEWER_DID
const mockClient = {call: jest.fn()}
let mockModerationOpts: ModerationOpts | undefined
const mockHidden = new Set<string>()

jest.mock('#/state/session', () => ({
  useAppviewClient: () => mockClient,
  useSession: () => ({currentAccount: {did: mockViewerDid}}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModerationOpts,
}))
jest.mock('#/state/threadgateHiddenReplies', () => ({
  useThreadgateHiddenReplyUris: () => ({uris: mockHidden}),
}))

it('waits for moderation and loads additional actors only on demand', async () => {
  const fixture = createGroupedNotificationsFixture(
    new Date('2026-10-08T12:00:00.000Z'),
  )
  const follow = hydratePage(fixture, {
    viewerDid: VIEWER_DID,
  }).notifications.find(notification => notification.type === 'follow')
  if (!follow) throw new Error('Missing follow fixture')

  const actor = follow.actors[0]
  const unresolved: DidString = 'did:plc:additional'
  const extra = {...actor, did: unresolved}
  const group: ActorGroup = {
    actors: [actor],
    actorDids: [actor.did, unresolved],
  }
  mockModerationOpts = undefined
  mockClient.call.mockImplementation((method, params) => {
    if (method === app.bsky.actor.getProfiles) {
      expect(params).toEqual({actors: [unresolved]})
      return Promise.resolve({profiles: [extra]})
    }
    expect(method).toBe(app.bsky.notification.getGroupedNotifications)
    expect(params).toEqual({feed: 'all', limit: 30, cursor: undefined})
    return Promise.resolve({
      ...fixture,
      groups: [fixture.groups[0]],
      relatedViews: [],
      cursor: undefined,
    })
  })

  const queryClient = new QueryClient({
    defaultOptions: {
      queries: {retry: false, gcTime: Infinity, structuralSharing: false},
    },
  })
  const wrapper = ({children}: React.PropsWithChildren) => (
    <QueryClientProvider client={queryClient}>{children}</QueryClientProvider>
  )
  const hook = renderHook(
    () => ({
      feed: useGroupedNotificationsQuery({feed: 'all'}),
      actors: useGroupActorsQuery({notificationId: 'n', group}),
    }),
    {wrapper},
  )
  try {
    expect(mockClient.call).not.toHaveBeenCalled()
    expect(hook.result.current.actors.hasMore).toBe(true)
    mockModerationOpts = {
      userDid: VIEWER_DID,
      prefs: {
        adultContentEnabled: false,
        labels: {},
        labelers: [],
        mutedWords: [],
        hiddenPosts: [],
      },
      labelDefs: {},
    }
    hook.rerender({})
    await waitFor(() => expect(hook.result.current.feed.isSuccess).toBe(true))
    expect(mockClient.call).toHaveBeenCalledTimes(1)
    expect(hook.result.current.feed.data?.pages[0].notifications).toEqual([])
    expect(
      queryClient.getQueryData(
        createGroupedNotificationsQueryKey({feed: 'all'}),
      ),
    ).toBeDefined()
    await act(async () => {
      await hook.result.current.actors.fetchNextPage()
    })
    await waitFor(() =>
      expect(hook.result.current.actors.actors).toEqual([extra]),
    )
    expect(hook.result.current.actors.actors[0]).toBe(extra)
    expect(hook.result.current.actors.hasMore).toBe(false)
    expect(
      queryClient.getQueryData(
        createGroupActorsQueryKey({notificationId: 'n'}),
      ),
    ).toBeDefined()
    expect(mockClient.call).toHaveBeenCalledTimes(2)
  } finally {
    hook.unmount()
    queryClient.clear()
  }
})
