import {type PropsWithChildren} from 'react'
import {getPreferences, updateLiveEventPreferences} from '@bsky/sdk'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook} from '@testing-library/react-native'

import * as port from './LiveEventPreferences'
import {type LiveEventPreferencesAction as Action} from './LiveEventPreferences'
import {type LiveEventFeed} from './types'

type Module = typeof port
const mockQueryKey = ['getPreferences', {}, {persistedVersion: 1}] as const
const mockCall = jest.fn<Promise<unknown>, [unknown, ...unknown[]]>()
const mockClient = {call: mockCall}
const mockMetric = jest.fn()
const mockError = jest.fn((_message: string, _details: {action: Action}) => {})
const mockAx = {metric: mockMetric, logger: {error: mockError}}
let mockDev = false
let mockWeb = false
const extra = Symbol('query-extra')
const mockRefetch = jest.fn()
let mockRawQuery: Record<string | symbol, unknown>
jest.mock('#/state/session', () => ({usePdsClient: () => mockClient}))
jest.mock('#/state/queries/preferences', () => ({
  get preferencesQueryKey() {
    return mockQueryKey
  },
  usePreferencesQuery: () => mockRawQuery,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/env', () => ({
  get IS_DEV() {
    return mockDev
  },
  get IS_WEB() {
    return mockWeb
  },
}))

const feed: LiveEventFeed = {
  id: 'feed',
  title: 'Feed',
  preview: false,
  url: 'https://bsky.app/profile/alice.example/feed/f',
  layouts: {
    wide: {
      title: 'Wide',
      image: 'wide',
      blurhash: 'hash',
      overlayColor: '#123',
      textColor: '#fff',
    },
    compact: {
      title: 'Compact',
      image: 'compact',
      blurhash: 'hash',
      overlayColor: '#123',
      textColor: '#fff',
    },
  },
}
function deferred() {
  let resolve!: () => void
  const promise = new Promise<void>(r => {
    resolve = r
  })
  return {promise, resolve}
}
function queryHarness() {
  const client = new QueryClient({defaultOptions: {mutations: {retry: false}}})
  const Wrapper = ({children}: PropsWithChildren) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  return {client, Wrapper}
}
function reset() {
  jest.clearAllMocks()
  mockCall.mockReset()
  mockDev = false
  mockWeb = false
  mockRawQuery = {
    data: undefined,
    isLoading: false,
    refetch: mockRefetch,
    [extra]: true,
  }
}
beforeEach(reset)

function mockPds(prefs: {hideAllFeeds: boolean; hiddenFeedIds: string[]}) {
  mockCall.mockImplementation((method, ...args) => {
    if (method === updateLiveEventPreferences) {
      expect(args).toHaveLength(1)
      return Promise.resolve(undefined)
    }
    if (method === getPreferences) {
      expect(args).toHaveLength(0)
      return Promise.resolve({liveEventPreferences: prefs})
    }
    return Promise.reject(new Error('Unexpected SDK method'))
  })
}

async function runSuccess(M: Module) {
  reset()
  const cases: {
    action: Action
    feed?: LiveEventFeed
    prefs: {hideAllFeeds: boolean; hiddenFeedIds: string[]}
    expectedMetric?: string
    undo: Action | null
  }[] = [
    {
      action: {type: 'hideFeed', id: 'feed'},
      feed,
      prefs: {hideAllFeeds: false, hiddenFeedIds: ['feed']},
      expectedMetric: 'liveEvents:feedBanner:hide',
      undo: {type: 'unhideFeed', id: 'feed', __canUndo: false},
    },
    {
      action: {type: 'unhideFeed', id: 'feed', __canUndo: false},
      feed,
      prefs: {hideAllFeeds: false, hiddenFeedIds: []},
      expectedMetric: 'liveEvents:feedBanner:unhide',
      undo: null,
    },
    {
      action: {type: 'hideFeed', id: 'feed', __canUndo: undefined},
      feed,
      prefs: {hideAllFeeds: false, hiddenFeedIds: ['feed']},
      expectedMetric: 'liveEvents:feedBanner:hide',
      undo: {type: 'unhideFeed', id: 'feed', __canUndo: false},
    },
    {
      action: {type: 'toggleHideAllFeeds'},
      prefs: {hideAllFeeds: true, hiddenFeedIds: []},
      expectedMetric: 'liveEvents:hideAllFeedBanners',
      undo: {type: 'toggleHideAllFeeds', __canUndo: false},
    },
    {
      action: {type: 'toggleHideAllFeeds', __canUndo: false},
      prefs: {hideAllFeeds: false, hiddenFeedIds: []},
      expectedMetric: 'liveEvents:unhideAllFeedBanners',
      undo: null,
    },
    {
      action: {type: 'hideFeed', id: 'feed'},
      prefs: {hideAllFeeds: false, hiddenFeedIds: ['feed']},
      undo: {type: 'unhideFeed', id: 'feed', __canUndo: false},
    },
  ]
  for (const item of cases) {
    mockCall.mockClear()
    mockMetric.mockClear()
    mockError.mockClear()
    mockPds(item.prefs)
    const {client, Wrapper} = queryHarness()
    const invalidation = deferred()
    const invalidate = jest
      .spyOn(client, 'invalidateQueries')
      .mockReturnValue(invalidation.promise)
    const callbackGate = deferred()
    // Void callbacks may return a Promise in JS; original onSettled discards it.
    const success = jest.fn(
      (_result: {undoAction: Action | null}) => callbackGate.promise,
    )
    const {result, unmount} = renderHook(
      () =>
        M.useUpdateLiveEventPreferences({
          feed: item.feed,
          metricContext: 'discover',
          // oxlint-disable-next-line typescript/no-misused-promises -- Verify that JS void callback returns are not awaited.
          onUpdateSuccess: success,
        }),
      {wrapper: Wrapper},
    )
    let resolved = false
    const action = Object.assign(item.action, {[Symbol('opaque')]: true})
    const execution = result.current.mutateAsync(action).then(value => {
      resolved = true
      return value
    })
    await act(async () => {
      // Both invalidation and success callback remain pending; the mutation
      // itself must settle before either is released.
      for (let i = 0; i < 30 && !resolved; i++) await Promise.resolve()
    })
    expect(resolved).toBe(true)
    expect(await execution).toBe(item.prefs)
    expect(mockCall.mock.calls[0][0]).toBe(updateLiveEventPreferences)
    expect(mockCall.mock.calls[0][1] === action).toBe(true)
    expect(mockCall.mock.calls[1]).toEqual([getPreferences])
    expect(invalidate.mock.calls).toEqual([[{queryKey: mockQueryKey}]])
    expect(success.mock.calls).toStrictEqual([[{undoAction: item.undo}]])
    if (item.expectedMetric) {
      expect(mockMetric.mock.calls).toEqual([
        [
          item.expectedMetric,
          item.action.type === 'toggleHideAllFeeds'
            ? {context: 'discover'}
            : {context: 'discover', feed: feed.url},
        ],
      ])
      expect(mockError).not.toHaveBeenCalled()
    } else {
      expect(mockMetric).not.toHaveBeenCalled()
      expect(mockError.mock.calls[0][1].action === action).toBe(true)
    }
    invalidation.resolve()
    callbackGate.resolve()
    unmount()
    client.clear()
  }
}
it('preserves actual useMutation SDK calls, undo shape, metrics and fire-and-forget ordering', async () => {
  await runSuccess(port)
})

async function runFailure(M: Module) {
  reset()
  const cases = [
    {stage: 0, reason: {unexpected: true}},
    {stage: 1, reason: 'raw rejection'},
  ]
  for (const {stage, reason} of cases) {
    mockCall.mockReset()
    mockMetric.mockClear()
    const {client, Wrapper} = queryHarness()
    const invalidate = jest.spyOn(client, 'invalidateQueries')
    const success = jest.fn()
    if (stage === 1) mockCall.mockResolvedValueOnce(undefined)
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- native SDK may reject with arbitrary JS values
    mockCall.mockRejectedValueOnce(reason)
    const {result, unmount} = renderHook(
      () =>
        M.useUpdateLiveEventPreferences({
          feed,
          metricContext: 'sidebar',
          onUpdateSuccess: success,
        }),
      {wrapper: Wrapper},
    )
    await act(async () => {
      await expect(
        result.current.mutateAsync({type: 'hideFeed', id: 'feed'}),
      ).rejects.toBe(reason)
    })
    expect(mockCall).toHaveBeenCalledTimes(stage + 1)
    expect(success).not.toHaveBeenCalled()
    expect(mockMetric).not.toHaveBeenCalled()
    expect(invalidate).not.toHaveBeenCalled()
    unmount()
    client.clear()
  }
}
it('preserves raw SDK rejection identity and skips success effects after either failed call', async () => {
  await runFailure(port)
})

async function runDebugAndQuery(M: Module) {
  reset()
  const prefs = {hideAllFeeds: false, hiddenFeedIds: ['feed']}
  mockRawQuery.data = {liveEventPreferences: prefs}
  const {client, Wrapper} = queryHarness()
  const win: {
    __updateLiveEventPreferences?: (action: Action) => Promise<void>
  } = {}
  const descriptor = Object.getOwnPropertyDescriptor(global, 'window')
  Object.defineProperty(global, 'window', {value: win, configurable: true})
  try {
    const disabled = renderHook(() => M.useLiveEventPreferences(), {
      wrapper: Wrapper,
    })
    expect(disabled.result.current.data).toBe(prefs)
    expect(
      (disabled.result.current as unknown as Record<string | symbol, unknown>)[
        extra
      ],
    ).toBe(true)
    expect(disabled.result.current.refetch).toBe(mockRefetch)
    expect(win.__updateLiveEventPreferences).toBeUndefined()
    disabled.unmount()
    mockRawQuery.data = null
    mockDev = true
    mockWeb = true
    const enabled = renderHook(() => M.useLiveEventPreferences(), {
      wrapper: Wrapper,
    })
    expect(enabled.result.current.data).toStrictEqual({
      hideAllFeeds: false,
      hiddenFeedIds: [],
    })
    expect(win.__updateLiveEventPreferences).toBeDefined()
    const invalidation = deferred()
    const invalidate = jest
      .spyOn(client, 'invalidateQueries')
      .mockReturnValue(invalidation.promise)
    mockPds(prefs)
    const action: Action = {type: 'toggleHideAllFeeds'}
    let done = false
    const execution = win.__updateLiveEventPreferences!(action).then(() => {
      done = true
    })
    await act(async () => {
      for (let i = 0; i < 10; i++) await Promise.resolve()
    })
    expect(mockCall.mock.calls).toEqual([[updateLiveEventPreferences, action]])
    expect(invalidate.mock.calls).toEqual([[{queryKey: mockQueryKey}]])
    expect(done).toBe(false)
    invalidation.resolve()
    await execution
    expect(done).toBe(true)
    enabled.unmount()
  } finally {
    if (descriptor) Object.defineProperty(global, 'window', descriptor)
    else Reflect.deleteProperty(global, 'window')
    client.clear()
  }
}
it('preserves open query result and web-dev debug update waiting for invalidation', async () => {
  await runDebugAndQuery(port)
})
