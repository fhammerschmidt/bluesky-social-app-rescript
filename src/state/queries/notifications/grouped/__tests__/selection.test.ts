import {InfiniteQueryObserver, QueryClient} from '@tanstack/react-query'

import {type LoadedGroupedNotificationsPage} from '#/state/queries/notifications/grouped'
import {
  createGroupedNotificationsFixture,
  VIEWER_DID,
} from '#/state/queries/notifications/grouped/__fixtures__'
import {getNextCursor} from '#/state/queries/notifications/grouped/cursor'
import {selectNotifications} from '#/state/queries/notifications/grouped/GroupedNotificationSelect'
import {hydratePage} from '#/state/queries/notifications/grouped/hydrate'
import {type NotificationView} from '#/state/queries/notifications/grouped/types'
import {type com} from '#/lexicons'

it('deduplicates outside the page cache and paginates from raw hydrated rows', () => {
  const now = new Date('2026-10-08T12:00:00.000Z')
  const fixture = hydratePage(createGroupedNotificationsFixture(now), {
    viewerDid: VIEWER_DID,
  })
  const verified = fixture.notifications.find(
    notification => notification.type === 'verified',
  )
  if (!verified) throw new Error('Missing fixture notification')
  const first = {
    ...verified,
    id: 'overlap',
    actor: {...verified.actor, displayName: 'First'},
  }
  const second = {
    ...verified,
    id: 'overlap',
    actor: {...verified.actor, displayName: 'Second'},
  }
  const hidden: NotificationView = {
    ...verified,
    id: 'hidden',
    actor: {
      ...verified.actor,
      labels: [
        {
          src: 'did:plc:labeler',
          uri: verified.actor.did,
          val: '!hide',
          cts: now.toISOString() as com.atproto.label.defs.Label['cts'],
        },
      ],
    },
  }
  const page = (
    notifications: NotificationView[],
    cursor: string,
  ): LoadedGroupedNotificationsPage => ({
    notifications,
    cursor,
    seenAt: undefined,
    newestAt: now.getTime(),
    requestedAt: now.getTime(),
  })
  const key = ['grouped-notifications', {feed: 'all'}]
  // Avoid structural sharing replacing a page during the controlled cache move.
  const client = new QueryClient({
    defaultOptions: {queries: {gcTime: Infinity, structuralSharing: false}},
  })
  const args = {
    moderationOpts: undefined,
    hiddenReplyUris: new Set<string>(),
    seenAtMs: undefined,
  }
  const queryFn = jest.fn((): Promise<LoadedGroupedNotificationsPage> =>
    Promise.reject(new Error('Unexpected request')),
  )
  const setPages = (pages: LoadedGroupedNotificationsPage[]) =>
    client.setQueryData(key, {pages, pageParams: pages.map(() => undefined)})
  setPages([page([first], 'one'), page([second, hidden], 'two')])
  const observer = new InfiniteQueryObserver(client, {
    queryKey: key,
    enabled: false,
    queryFn,
    initialPageParam: undefined as string | undefined,
    getNextPageParam: (_last, pages) => getNextCursor(pages),
    select: data => selectNotifications(data, args),
  })
  const unsubscribe = observer.subscribe(() => {})
  try {
    const result = () => observer.getCurrentResult()
    expect(result().data?.pages.map(p => p.notifications)).toEqual([
      [first],
      [],
    ])
    const cachedPage = client.getQueryData<{
      pages: LoadedGroupedNotificationsPage[]
    }>(key)?.pages[1]
    if (!cachedPage) throw new Error('Page missing from cache')
    setPages([cachedPage])
    expect(
      client.getQueryData<{pages: LoadedGroupedNotificationsPage[]}>(key)
        ?.pages[0],
    ).toBe(cachedPage)
    expect(result().data?.pages[0].notifications[0]).toBe(second)
    setPages(Array.from({length: 5}, (_, i) => page([hidden], `hidden-${i}`)))
    expect(result().data?.pages.every(p => p.notifications.length === 0)).toBe(
      true,
    )
    expect(result().hasNextPage).toBe(true)
    setPages(Array.from({length: 5}, (_, i) => page([], `empty-${i}`)))
    expect(result().hasNextPage).toBe(false)
    expect(queryFn).not.toHaveBeenCalled()
  } finally {
    unsubscribe()
    client.clear()
  }
})
