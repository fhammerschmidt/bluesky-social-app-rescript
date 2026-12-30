import {AppState} from 'react-native'
import {act, renderHook} from '@testing-library/react-native'

import {app} from '#/lexicons'
import {type Notification} from '../types'
import {
  Provider,
  useLastUnreadCheck,
  useUnreadNotifications,
  useUnreadNotificationsApi,
} from '../unread'

const mockClient = {call: jest.fn()}
const mockFetch = jest.fn()
const mockPostMessage = jest.fn()
const mockResetBadge = jest.fn(() => Promise.resolve())
let mockListener: ((event: MessageEvent) => void) | undefined

jest.mock('#/state/session', () => ({
  useAppviewClient: () => mockClient,
  useSession: () => ({hasSession: true}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => undefined,
}))
jest.mock('#/lib/notifications/notifications', () => ({
  resetBadgeCount: () => mockResetBadge(),
}))
jest.mock('#/lib/broadcast/BroadcastChannel', () => ({
  __esModule: true,
  default: class {
    postMessage(data: unknown) {
      mockPostMessage(data)
    }
    addEventListener(_type: string, listener: (event: MessageEvent) => void) {
      mockListener = listener
    }
    removeEventListener(
      _type: string,
      listener: (event: MessageEvent) => void,
    ) {
      if (mockListener === listener) mockListener = undefined
    }
  },
}))
jest.mock('../notificationQueryUtil', () => ({
  ...jest.requireActual('../notificationQueryUtil'),
  fetchUnreadCheckPage: (input: unknown) => mockFetch(input),
}))

it('discards a stale unread fetch after marking read, then polls and respects a full badge', async () => {
  jest.useFakeTimers()
  const descriptor = Object.getOwnPropertyDescriptor(AppState, 'currentState')
  Object.defineProperty(AppState, 'currentState', {
    configurable: true,
    value: 'active',
  })
  const now = new Date('2026-10-09T12:00:00Z')
  jest.setSystemTime(now)
  const notification: Notification = {
    uri: 'at://did:plc:a/app.bsky.feed.post/a',
    cid: 'cid',
    author: {did: 'did:plc:a', handle: 'a.test'},
    reason: 'like',
    record: {},
    indexedAt: '2026-10-09T11:59:00Z',
    isRead: false,
  }
  let resolveFirst!: (result: {notifications: Notification[]}) => void
  mockFetch
    .mockReturnValueOnce(
      new Promise(resolve => {
        resolveFirst = resolve
      }),
    )
    .mockResolvedValue({notifications: [notification]})
  mockClient.call.mockResolvedValue({})

  const hook = renderHook(
    () => ({
      badge: useUnreadNotifications(),
      check: useLastUnreadCheck(),
      api: useUnreadNotificationsApi(),
    }),
    {wrapper: Provider},
  )
  try {
    expect(mockFetch).toHaveBeenCalledTimes(1)
    jest.setSystemTime(new Date(now.getTime() + 1000))
    await act(async () => {
      await hook.result.current.api.markAllRead({seenAt: now})
    })
    expect(mockClient.call).toHaveBeenCalledWith(
      app.bsky.notification.updateSeen,
      {seenAt: now.toISOString()},
    )
    expect(mockResetBadge).toHaveBeenCalledTimes(1)
    await act(async () => {
      resolveFirst({notifications: [notification]})
      await Promise.resolve()
    })
    expect(hook.result.current.badge).toBe('')
    expect(hook.result.current.check).toBeUndefined()
    await act(async () => jest.advanceTimersByTimeAsync(30_000))
    expect(mockFetch).toHaveBeenCalledTimes(2)
    expect(hook.result.current.badge).toBe('1')
    expect(hook.result.current.check?.newestUnreadAt.all).toBe(
      Date.parse(notification.indexedAt),
    )
    expect(mockPostMessage).toHaveBeenLastCalledWith({event: '1'})

    act(() => mockListener?.({data: {event: '30+'}} as MessageEvent))
    expect(hook.result.current.badge).toBe('30+')
    await act(async () => jest.advanceTimersByTimeAsync(30_000))
    expect(mockFetch).toHaveBeenCalledTimes(2)
  } finally {
    hook.unmount()
    expect(mockListener).toBeUndefined()
    if (descriptor) Object.defineProperty(AppState, 'currentState', descriptor)
    jest.useRealTimers()
  }
})
