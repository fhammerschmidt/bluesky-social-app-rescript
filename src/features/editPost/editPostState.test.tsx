import {act, renderHook} from '@testing-library/react-native'

import {type app} from '#/lexicons'
import {markEditUnconfirmed} from './unconfirmedEdits'
import {useEditPostState} from './useEditPostState'

const now = Date.parse('2026-12-24T12:00:00Z')
const mockAccount = {did: 'did:plc:user', service: 'https://bsky.social'}
let mockCreatedAt: string | undefined
const mockQuery = jest.fn()
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (opts: unknown) => {
    mockQuery(opts)
    return {data: {createdAt: mockCreatedAt}}
  },
}))
jest.mock('#/env', () => ({IS_DEV: false}))

function post(uri: string, age: number) {
  return {
    uri,
    author: {did: mockAccount.did},
    indexedAt: new Date(now - age).toISOString(),
  } as app.bsky.feed.defs.PostView
}

beforeEach(() => {
  jest.useFakeTimers()
  jest.setSystemTime(now)
  mockCreatedAt = undefined
  mockQuery.mockClear()
})
afterEach(() => jest.useRealTimers())

it('expires exactly at the edit deadline and clears its timer', () => {
  const value = post('at://did:plc:user/app.bsky.feed.post/deadline', 298_000)
  const hook = renderHook(() => useEditPostState(value))
  expect(hook.result.current).toEqual({
    status: 'available',
    timeRemaining: 2_000,
  })
  act(() => jest.advanceTimersByTime(1_000))
  expect(hook.result.current).toEqual({
    status: 'available',
    timeRemaining: 1_000,
  })
  act(() => jest.advanceTimersByTime(1_000))
  expect(hook.result.current).toEqual({status: 'unavailable'})
  expect(jest.getTimerCount()).toBe(0)
  hook.unmount()
})

it('notifies all mounted consumers of an unconfirmed edit and stops their queries', () => {
  const value = post('at://did:plc:user/app.bsky.feed.post/unconfirmed', 0)
  const first = renderHook(() => useEditPostState(value))
  const second = renderHook(() => useEditPostState(value))
  expect(first.result.current.status).toBe('available')
  expect(second.result.current.status).toBe('available')
  act(() => markEditUnconfirmed(value.uri))
  expect(first.result.current).toEqual({status: 'unavailable'})
  expect(second.result.current).toEqual({status: 'unavailable'})
  expect(mockQuery).toHaveBeenLastCalledWith({did: undefined})
  expect(jest.getTimerCount()).toBe(0)
  first.unmount()
  second.unmount()
})
