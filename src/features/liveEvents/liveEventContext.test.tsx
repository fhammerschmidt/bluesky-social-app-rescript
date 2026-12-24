import {type ComponentType} from 'react'
import {Text} from 'react-native'
import {
  act,
  renderAsync,
  renderHook,
  waitFor,
} from '@testing-library/react-native'

import * as port from './LiveEventContext'
import {type LiveEventFeed, type LiveEventsWorkerResponse} from './types'

type ContextModule = typeof port
let mockDevMode = false
let mockTeam = false
let mockDev = false
let mockMutedWords: {value: string; targets: string[]}[] | null = []
let mockHidden: string[] = []
let mockHideAll = false
let mockLoading = false
const mockAppState = jest.fn((_cb: (state: string) => void) => {})
jest.mock('#/storage/hooks/dev-mode', () => ({
  useDevMode: () => [mockDevMode, () => {}],
}))
jest.mock('#/lib/hooks/useIsBskyTeam', () => ({useIsBskyTeam: () => mockTeam}))
jest.mock('#/lib/appState', () => ({
  useOnAppStateChange: (callback: (state: string) => void) =>
    mockAppState(callback),
}))
jest.mock('#/env', () => ({
  get IS_DEV() {
    return mockDev
  },
  LIVE_EVENTS_URL: 'https://example.invalid/live-events',
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({
    data: {moderationPrefs: {mutedWords: mockMutedWords}},
  }),
}))
jest.mock('#/features/liveEvents/LiveEventPreferences', () => ({
  useLiveEventPreferences: () => ({
    data: {hideAllFeeds: mockHideAll, hiddenFeedIds: mockHidden},
    isLoading: mockLoading,
  }),
}))

const layouts = {
  wide: {
    title: 'Wide event',
    overlayColor: '#124578',
    textColor: '#ffffff',
    image: 'wide',
    blurhash: 'wide',
  },
  compact: {
    title: 'Compact event',
    overlayColor: '#876543',
    textColor: '#ddaa33',
    image: 'compact',
    blurhash: 'compact',
  },
}
function feed(id: string, title: string, preview = false): LiveEventFeed {
  return {
    id,
    title,
    preview,
    layouts,
    url: `https://bsky.app/profile/did:plc:example/feed/${id}`,
  }
}
const f1 = feed('preview', 'Preview', true)
const f2 = {
  ...feed('muted', 'Muted'),
  layouts: {...layouts, wide: {...layouts.wide, title: 'Contains spoiler'}},
}
const f3 = feed('safe', 'Safe')
const f4 = feed('second', 'Second')
const opaque = Symbol('worker-private')
const data = {feeds: [f1, f2, f3, f4], revision: 'worker-v2', [opaque]: true}
const fresh = {
  feeds: [feed('fresh', 'Fresh')],
  revision: 'worker-v3',
  [opaque]: true,
}
const mockFetch = jest.spyOn(global, 'fetch')
function response(body: unknown, ok = true): Response {
  return Object.assign(new Response('', {status: ok ? 200 : 500}), {
    json: () => Promise.resolve(body),
  })
}

function reset() {
  mockDevMode = false
  mockTeam = false
  mockDev = false
  mockMutedWords = [{value: 'spoiler', targets: ['content']}]
  mockHidden = []
  mockHideAll = false
  mockLoading = false
  mockFetch.mockReset()
  mockAppState.mockClear()
}
beforeEach(reset)
afterAll(() => mockFetch.mockRestore())

type Snapshot = {
  events: LiveEventsWorkerResponse
  preferenced: LiveEventsWorkerResponse
  uris: string[]
}
function makeProbe(
  M: ContextModule,
  observe: (v: Snapshot) => void,
): ComponentType {
  return function Probe() {
    const events = M.useLiveEvents()
    const preferenced = M.useUserPreferencedLiveEvents()
    const uris = [...M.useActiveLiveEventFeedUris()].sort()
    observe({events, preferenced, uris})
    return <Text>{events.feeds.map(f => f.id).join(',')}</Text>
  }
}
function ids(events: LiveEventsWorkerResponse) {
  return events.feeds.map(f => f.id)
}
async function snapshot(M: ContextModule) {
  let current: Snapshot | undefined
  const Probe = makeProbe(M, v => {
    current = v
  })
  const tree = await renderAsync(
    <M.Provider>
      <Probe />
    </M.Provider>,
  )
  return {tree, read: () => current!}
}
async function run(M: ContextModule) {
  const outside = renderHook(() => M.useLiveEvents())
  expect(outside.result.current).toBe(M.DEFAULT_LIVE_EVENTS)
  outside.unmount()
  const configure = async (
    team: boolean,
    devMode: boolean,
    dev: boolean,
    hidden: string[],
    hideAll: boolean,
    loading: boolean,
  ) => {
    reset()
    mockTeam = team
    mockDevMode = devMode
    mockDev = dev
    mockHidden = hidden
    mockHideAll = hideAll
    mockLoading = loading
    mockFetch.mockResolvedValueOnce(response(data))
    await M.prefetchLiveEvents()
    expect(mockFetch).toHaveBeenCalledWith(
      'https://example.invalid/live-events/config',
    )
    const {tree, read} = await snapshot(M)
    expect(mockFetch).toHaveBeenCalledTimes(1)
    const v = read()
    expect((v.events as typeof data).revision).toBe('worker-v2')
    expect((v.events as typeof data)[opaque]).toBe(true)
    if (!loading) expect((v.preferenced as typeof data)[opaque]).toBe(true)
    await tree.unmountAsync()
    return v
  }
  let v = await configure(false, false, false, [], false, false)
  expect(ids(v.events)).toEqual(['safe'])
  expect(ids(v.preferenced)).toEqual(['safe'])
  expect(v.uris).toEqual(['at://did:plc:example/app.bsky.feed.generator/safe'])
  v = await configure(false, false, false, ['safe'], false, false)
  expect(ids(v.events)).toEqual(['safe'])
  expect(ids(v.preferenced)).toEqual([])
  v = await configure(false, false, false, [], true, false)
  expect(ids(v.preferenced)).toEqual([])
  v = await configure(false, false, false, [], false, true)
  expect(v.preferenced === M.DEFAULT_LIVE_EVENTS).toBe(true)
  v = await configure(false, false, true, [], false, false)
  expect(ids(v.events)).toEqual(['muted'])
  v = await configure(true, false, false, [], false, false)
  expect(ids(v.events)).toEqual(['preview'])
  v = await configure(true, true, false, [], false, false)
  expect(ids(v.events)).toEqual(['preview', 'muted', 'safe', 'second'])
}

it('preserves actual QueryClient prefetch, worker object shape, team/preview/mute and user preference policy', async () => {
  await run(port)
})

async function failuresAndRefetch(M: ContextModule) {
  reset()
  mockFetch.mockResolvedValueOnce(response(data))
  await M.prefetchLiveEvents()
  // Non-success, arbitrary raw rejection, and JSON rejection never replace
  // the existing warmed cache.
  mockFetch.mockResolvedValueOnce(response(null, false))
  await expect(M.prefetchLiveEvents()).resolves.toBeUndefined()
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- fetch can reject with arbitrary JS values
  mockFetch.mockRejectedValueOnce('network unavailable')
  await expect(M.prefetchLiveEvents()).resolves.toBeUndefined()
  mockFetch.mockResolvedValueOnce(
    Object.assign(response(null), {
      json: () => Promise.reject(new Error('bad JSON')),
    }),
  )
  await expect(M.prefetchLiveEvents()).resolves.toBeUndefined()
  const {tree, read} = await snapshot(M)
  expect(ids(read().events)).toEqual(['safe'])
  expect(mockFetch).toHaveBeenCalledTimes(4)
  const callback = mockAppState.mock.calls.at(-1)![0]
  act(() => callback('background'))
  expect(mockFetch).toHaveBeenCalledTimes(4)
  mockFetch.mockResolvedValueOnce(response(fresh))
  act(() => callback('active'))
  await waitFor(() => expect(ids(read().events)).toEqual(['fresh']))
  expect(mockFetch).toHaveBeenCalledTimes(5)
  await tree.unmountAsync()
}
it('preserves swallowed fetch/JSON failures, last good cache, and active app refetch', async () => {
  await failuresAndRefetch(port)
})
