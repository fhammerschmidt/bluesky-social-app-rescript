import {type Client} from '@atproto/lex'
import {QueryClient} from '@tanstack/react-query'

import {
  createGroupedNotificationsFixture,
  VIEWER_DID,
} from '#/state/queries/notifications/grouped/__fixtures__'
import {
  createGroupedNotificationsQueryKey,
  getGroupedNotificationsTop,
  loadGroupedNotificationsPage,
  peekGroupedNotifications,
  refreshGroupedNotifications,
} from '#/state/queries/notifications/grouped/GroupedNotificationQueries'
import {isRefreshPillVisible} from '#/screens/Notifications/notificationUnreadPolicy'

it('peeks against raw group timestamps and refreshes the first cached page', async () => {
  const fixture = createGroupedNotificationsFixture(
    new Date('2026-10-08T12:00:00.000Z'),
  )
  const group = fixture.groups[0]
  const dropped = {...fixture, groups: [group], relatedViews: []}
  const call = jest.fn((_method: unknown, _params: Record<string, unknown>) =>
    Promise.resolve(dropped),
  )
  const client = {call} as unknown as Client
  const queryClient = new QueryClient({
    defaultOptions: {
      queries: {retry: false, gcTime: Infinity, structuralSharing: false},
    },
  })
  const clock = jest.spyOn(Date, 'now')
  try {
    clock.mockReturnValue(1000)
    const loaded = await loadGroupedNotificationsPage(
      client,
      'all',
      VIEWER_DID,
      {pageParam: undefined},
    )
    expect(Object.keys(call.mock.calls[0][1])).toEqual([
      'feed',
      'limit',
      'cursor',
    ])
    expect(loaded.notifications).toEqual([])
    expect(loaded.newestAt).toBe(Date.parse(group.indexedAt))
    const args = {feed: 'all'} as const
    const key = createGroupedNotificationsQueryKey(args)
    expect(key).toEqual(['grouped-notifications', args, {}])
    expect(key[1]).toBe(args)
    const refetch = jest.fn(() =>
      Promise.resolve({pages: [loaded], pageParams: [undefined]}),
    )
    queryClient.setQueryDefaults(key, {queryFn: refetch})
    queryClient.setQueryData(key, {
      pages: [loaded, {...loaded, cursor: 'more'}],
      pageParams: [undefined, 'more'],
    })
    const top = getGroupedNotificationsTop(queryClient, 'all')
    expect(top).toBe(loaded)
    clock.mockReturnValue(2000)
    const peek = await peekGroupedNotifications(client, 'all')
    expect(Object.keys(call.mock.calls[1][1])).toEqual(['feed', 'limit'])
    expect(peek.newestAt).toBe(loaded.newestAt)
    expect(
      isRefreshPillVisible({
        feed: 'all',
        isActive: true,
        check: undefined,
        peek,
        top,
        isFetchingTop: false,
      }),
    ).toBe(false)
    const newer = {
      ...group,
      indexedAt: new Date(
        Date.parse(group.indexedAt) + 1000,
      ).toISOString() as typeof group.indexedAt,
    }
    call.mockResolvedValueOnce({...dropped, groups: [newer]})
    const nextPeek = await peekGroupedNotifications(client, 'all')
    expect(
      isRefreshPillVisible({
        feed: 'all',
        isActive: true,
        check: undefined,
        peek: nextPeek,
        top,
        isFetchingTop: false,
      }),
    ).toBe(true)
    const invalidate = queryClient.invalidateQueries.bind(queryClient)
    const spy = jest
      .spyOn(queryClient, 'invalidateQueries')
      .mockImplementation(filters => {
        expect(queryClient.getQueryData(key)).toEqual({
          pages: [loaded],
          pageParams: [undefined],
        })
        return invalidate(filters)
      })
    await expect(
      refreshGroupedNotifications(queryClient, 'all'),
    ).resolves.toBeUndefined()
    expect(spy).toHaveBeenCalledWith({queryKey: key, refetchType: 'all'})
    expect(refetch).toHaveBeenCalledTimes(1)
  } finally {
    clock.mockRestore()
    queryClient.clear()
  }
})
