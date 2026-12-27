import {createElement, type ReactNode} from 'react'
import {act, renderHook} from '@testing-library/react-native'

import {BSKY_FEEDGEN_DIDS, PROD_FEEDS} from '#/lib/constants'
import {type app} from '#/lexicons'
import * as feedback from './FeedFeedback'

type Interaction = app.bsky.feed.defs.Interaction
const uri = 'at://did:plc:author/app.bsky.feed.post/1' as NonNullable<
  Interaction['item']
>
const mockTrace: unknown[][] = []
let mockClient: unknown
let mockRequest: unknown
const mockAnalytics = {
  logger: {
    useChild: () => ({debug: () => {}}),
    Context: {FeedFeedback: 'feed'},
  },
  metric: () => {},
}
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/state/session', () => ({
  useFirstPartyProxyClient: () => mockClient,
  useThirdPartyProxyClient: () => mockClient,
  useIsCurrentSessionClient: () => () => true,
}))
jest.mock('#/view/com/posts/postFeedRows', () => ({
  getItemsForFeedback: () => [],
}))
jest.mock('#/state/queries/feedQueries', () => ({
  isFeedSourceFeedInfo: () => true,
}))

// Model real observable JavaScript property access without a getter per fixture field.
function traced<T extends object>(values: T): T {
  const result = {} as T
  for (const key of Reflect.ownKeys(values) as (keyof T)[]) {
    Object.defineProperty(result, key, {
      enumerable: true,
      get() {
        mockTrace.push(['read', key])
        return values[key]
      },
    })
  }
  return result
}
const rawPayload = Object.defineProperty(
  {type: 'save' as const},
  'BS_PRIVATE_NESTED_SOME_NONE',
  {
    get() {
      throw Error('must not inspect native payload')
    },
  },
)
const rawSymbol = Symbol('extra')

beforeEach(() => {
  mockTrace.length = 0
  mockRequest = undefined
  jest.useFakeTimers()
})
afterEach(() => jest.useRealTimers())

test('preserves queue getters, SDK receiver, raw payload/symbol and dedup', () => {
  const client = {
    get call() {
      mockTrace.push(['call-getter'])
      return function (this: unknown, _method: unknown, body: unknown) {
        mockTrace.push(['call', this === client])
        mockRequest = body
        return Promise.resolve()
      }
    },
  }
  mockClient = client
  const props = traced({
    feedUri: PROD_FEEDS[0].slice('feedgen|'.length),
    feedDid: BSKY_FEEDGEN_DIDS[0],
    enabled: true,
    viewContext: 'feed' as const,
  })
  const interaction = traced({
    item: uri,
    event: 'app.bsky.feed.defs#interactionSeen',
    feedContext: undefined,
    reqId: 'r',
    payload: rawPayload,
    viewContext: 'old',
    [rawSymbol]: rawPayload,
  }) as Interaction
  Object.defineProperty(interaction, 'hidden', {
    get() {
      throw Error('must not read hidden property')
    },
  })
  const {result, unmount} = renderHook(() =>
    feedback.useFeedFeedbackCore(props),
  )
  act(() => {
    expect(result.current.sendInteraction(interaction)).toBeUndefined()
    result.current.sendInteraction(interaction)
    jest.advanceTimersByTime(10000)
  })
  const body = mockRequest as {interactions: Record<string | symbol, unknown>[]}
  expect(body.interactions).toHaveLength(1)
  const record = body.interactions[0]
  expect(record.payload).toBe(rawPayload)
  expect(record[rawSymbol]).toBe(rawPayload)
  expect(record.viewContext).toBe('feed')
  expect(Reflect.ownKeys(record)).toEqual([
    'item',
    'event',
    'feedContext',
    'reqId',
    'payload',
    'viewContext',
    rawSymbol,
  ])
  expect(mockTrace.slice(0, 4)).toEqual(
    ['feedUri', 'feedDid', 'enabled', 'viewContext'].map(key => ['read', key]),
  )
  expect(mockTrace.filter(event => event[0] === 'call')).toEqual([
    ['call', true],
  ])
  expect(mockTrace.findIndex(event => event[0] === 'call-getter')).toBeLessThan(
    mockTrace.findIndex(event => event[1] === rawSymbol),
  )
  unmount()
})

test('preserves provider callback receiver, void result, raw payload and watch attribution', () => {
  const calls: Interaction[] = []
  const watch = jest.fn()
  const state = traced({
    enabled: true,
    onItemSeen: () => {},
    sendInteraction: function (this: unknown, item: Interaction) {
      mockTrace.push(['send', this === state])
      calls.push(item)
      return 123
    },
    sendVideoWatch: watch,
    feedDescriptor: 'following' as const,
    feedSourceInfo: undefined,
  })
  const item = traced({
    uri,
    authorDid: 'did:plc:author',
    feedContext: 'ctx',
    reqId: 'r',
    via: undefined,
  })
  function Wrapper({children}: {children: ReactNode}) {
    return createElement(
      feedback.FeedFeedbackProvider,
      {value: state},
      createElement(feedback.FeedItemProvider, {value: item}, children),
    )
  }
  const {result, unmount} = renderHook(
    () => ({
      controls: feedback.useFeedItemFeedback(),
      watch: feedback.useVideoWatchBinding(),
    }),
    {wrapper: Wrapper},
  )
  expect(result.current.controls.item).toBe(item)
  expect(result.current.watch.sendVideoWatch).toBe(watch)
  expect(
    result.current.controls.send('app.bsky.feed.defs#interactionLike'),
  ).toBeUndefined()
  expect(result.current.controls.sendUnspecced(rawPayload)).toBeUndefined()
  expect(calls[1].payload).toBe(rawPayload)
  expect(mockTrace.slice(0, 2)).toEqual([
    ['read', 'sendInteraction'],
    ['read', 'feedDescriptor'],
  ])
  expect(mockTrace.filter(event => event[0] === 'send')).toEqual([
    ['send', false],
    ['send', false],
  ])
  expect(Object.keys(result.current.watch)).toEqual([
    'sendVideoWatch',
    'attribution',
  ])
  expect(result.current.watch.attribution).toEqual({
    item: uri,
    feedContext: 'ctx',
    reqId: 'r',
  })
  unmount()
})

test('unspecced payload and actual repost discriminator preserve raw property reads', () => {
  const result = feedback.unspeccedInteraction(
    traced({
      item: uri,
      feedContext: undefined,
      reqId: undefined,
      payload: rawPayload,
    }),
  )
  expect(result.payload).toBe(rawPayload)
  expect(mockTrace).toEqual(
    ['item', 'feedContext', 'reqId', 'payload'].map(key => ['read', key]),
  )
  mockTrace.length = 0
  const reason = traced({
    $type: 'app.bsky.feed.defs#reasonRepost',
    uri: 'at://did:plc:author/app.bsky.feed.repost/2',
    cid: 'cid',
  })
  expect(feedback.repostVia(reason)).toEqual({
    uri: 'at://did:plc:author/app.bsky.feed.repost/2',
    cid: 'cid',
  })
  expect(mockTrace).toEqual(
    ['$type', 'uri', 'cid', 'uri', 'cid'].map(key => ['read', key]),
  )
})
