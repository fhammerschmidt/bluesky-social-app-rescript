import {i18n} from '@lingui/core'

import {type SavedFeedItem} from '#/state/queries/feedQueries'
import {type app} from '#/lexicons'
import {build, type Input} from '../feedsListSlices'
const extra = Symbol('SDK fields')
const generator = (name: string) =>
  ({
    uri: `at://did:plc:a/app.bsky.feed.generator/${name}`,
    displayName: name,
    [extra]: name,
  }) as unknown as app.bsky.feed.defs.GeneratorView
const f1 = generator('one'),
  f2 = generator('two')
const saved = (
  id: string,
  type: 'feed' | 'list' | 'timeline',
  pinned: boolean,
) =>
  ({
    type,
    config: {
      id,
      type,
      pinned,
      value: type === 'timeline' ? 'following' : f1.uri,
      [extra]: id,
    },
    view:
      type === 'timeline'
        ? undefined
        : type === 'feed'
          ? f1
          : {uri: 'at://did:plc:a/app.bsky.graph.list/list', name: 'list'},
    [extra]: id,
  }) as SavedFeedItem
const mixed = [
  saved('u', 'feed', false),
  saved('l', 'list', true),
  saved('t', 'timeline', true),
  saved('p', 'feed', true),
  saved('u', 'feed', false),
]
const noTimeline = [saved('l', 'list', false), saved('p', 'feed', true)]
const defaultInput: Input = {
  hasSession: true,
  savedFeeds: undefined,
  isSavedFeedsPlaceholder: false,
  savedFeedsError: null,
  popularFeeds: undefined,
  isPopularFeedsFetching: false,
  popularFeedsError: null,
  isPopularFeedsFetchingNextPage: false,
  searchResults: undefined,
  isSearchPending: false,
  searchError: null,
  isUserSearching: false,
}
function outcome(fn: typeof build, input: Input) {
  try {
    return {value: fn(input)}
  } catch (error) {
    if (error instanceof Error)
      return {name: error.name, message: error.message}
    throw error
  }
}
it('distinguishes unresolved saved feeds from real empty results and discover visibility', () => {
  i18n.loadAndActivate({locale: 'en', messages: {}})
  const cold = build({
    ...defaultInput,
    isSavedFeedsPlaceholder: true,
    savedFeeds: {count: 0, feeds: []},
  })
  expect(cold.map(x => x.type)).toEqual([
    'savedFeedsHeader',
    ...Array(8).fill('savedFeedPlaceholder'),
  ])
  const cached = build({
    ...defaultInput,
    isSavedFeedsPlaceholder: true,
    savedFeeds: {count: 3, feeds: []},
  })
  expect(cached.map(x => x.key)).toEqual([
    'savedFeedsHeader',
    'savedFeedPlaceholder0',
    'savedFeedPlaceholder1',
    'savedFeedPlaceholder2',
    'popularFeedsHeader',
    'popularFeedsNoResults',
  ])
  expect(
    build({...defaultInput, savedFeeds: {count: 0, feeds: []}}).map(
      x => x.type,
    ),
  ).toEqual([
    'savedFeedsHeader',
    'savedFeedNoResults',
    'popularFeedsHeader',
    'popularFeedsNoResults',
  ])
  expect(
    build({
      ...defaultInput,
      hasSession: false,
      isSavedFeedsPlaceholder: true,
      isPopularFeedsFetching: true,
    }).map(x => x.type),
  ).toEqual(['popularFeedsHeader', 'popularFeedsLoading'])
  expect(() =>
    build({
      ...defaultInput,
      isSavedFeedsPlaceholder: true,
      savedFeeds: {count: -1, feeds: []},
    }),
  ).toThrow(RangeError)
})
it('keeps pinned then unpinned ordering, duplicate IDs, and raw SDK record identity', () => {
  const slices = build({
    ...defaultInput,
    savedFeeds: {count: mixed.length, feeds: mixed},
    popularFeeds: {pageParams: [undefined], pages: [{feeds: [f2, f2, f1]}]},
    isPopularFeedsFetchingNextPage: true,
  })
  const rows = slices.filter(x => x.type === 'savedFeed')
  expect(rows.map(x => x.savedFeed.config.id)).toEqual([
    'l',
    't',
    'p',
    'u',
    'u',
  ])
  const expected = [mixed[1], mixed[2], mixed[3], mixed[0], mixed[4]]
  rows.forEach((row, i) => expect(row.savedFeed).toBe(expected[i]))
  expect(rows[1].key).toBe('savedFeed:undefined:t')
  const popular = slices.filter(x => x.type === 'popularFeed')
  expect(popular.map(x => x.feedUri)).toEqual([f2.uri, f2.uri, f1.uri])
  expect(popular[0].feed).toBe(f2)
  expect(popular[1].feed).toBe(f2)
  expect(slices.at(-1)?.type).toBe('popularFeedsLoadingMore')
  expect(
    build({
      ...defaultInput,
      savedFeeds: {count: noTimeline.length, feeds: noTimeline},
    }).map(x => x.type),
  ).toContain('noFollowingFeed')
})
it('does not conflate active search, empty search, existing browse results, pagination or errors', () => {
  const browsing = {
    ...defaultInput,
    hasSession: false,
    popularFeeds: {pageParams: [undefined], pages: [{feeds: [f1]}]},
    isPopularFeedsFetching: true,
    isPopularFeedsFetchingNextPage: true,
  }
  expect(build(browsing).map(x => x.type)).toEqual([
    'popularFeedsHeader',
    'popularFeed',
    'popularFeedsLoadingMore',
  ])
  expect(
    build({
      ...browsing,
      isUserSearching: true,
      isSearchPending: true,
      searchResults: [f2],
    }).map(x => x.type),
  ).toEqual(['popularFeedsHeader', 'popularFeedsLoading'])
  expect(
    build({...browsing, isUserSearching: true, searchResults: []}).map(
      x => x.type,
    ),
  ).toEqual(['popularFeedsHeader', 'popularFeedsNoResults'])
  const found = build({...browsing, isUserSearching: true, searchResults: [f2]})
  expect(found).toEqual([
    {type: 'popularFeedsHeader', key: 'popularFeedsHeader'},
    {
      type: 'popularFeed',
      key: 'popularFeed:' + f2.uri,
      feedUri: f2.uri,
      feed: f2,
    },
  ])
  expect(
    build({
      ...browsing,
      popularFeedsError: new Error('popular failure'),
      searchError: new Error('search failure'),
    }),
  ).toEqual([
    {type: 'popularFeedsHeader', key: 'popularFeedsHeader'},
    {type: 'error', key: 'popularFeedsError', error: 'popular failure'},
  ])
})
function traced(
  fn: typeof build,
  mode: 'items' | 'placeholder' | 'pages' | 'error' | 'count' | 'search',
) {
  const trace: string[] = []
  const row = {
    type: 'feed',
    get config() {
      trace.push('config')
      return saved('p', 'feed', true).config
    },
    get view() {
      trace.push('view')
      return {
        get uri() {
          trace.push('uri')
          return f1.uri
        },
      }
    },
  } as SavedFeedItem
  const list = [row, saved('t', 'timeline', true)]
  let pageReads = 0
  const input: Input = {
    ...defaultInput,
    isSavedFeedsPlaceholder: mode === 'placeholder' || mode === 'count',
    savedFeeds: {
      get count() {
        trace.push('count')
        return mode === 'placeholder' ? 2 : mode === 'count' ? 0 : 2
      },
      get feeds() {
        trace.push('feeds')
        return mode === 'placeholder' || mode === 'count' ? [] : list
      },
    },
    popularFeeds: {
      pageParams: [],
      get pages() {
        trace.push('pages')
        pageReads++
        return mode === 'pages' && pageReads === 3
          ? (undefined as never)
          : [
              {
                feeds: [
                  {
                    ...f1,
                    get uri() {
                      trace.push('popular uri')
                      return f1.uri
                    },
                  },
                ],
              },
            ]
      },
    },
    isPopularFeedsFetching: true,
    isPopularFeedsFetchingNextPage: true,
  }
  if (mode === 'error') {
    input.popularFeedsError = {
      toString() {
        trace.push('popular toString')
        return undefined
      },
    } as unknown as Error
    input.searchError = {
      toString() {
        trace.push('search toString')
        return 'Error: custom'
      },
    } as Error
  }
  if (mode === 'search') {
    input.isUserSearching = true
    input.searchResults = [f2]
  }
  const result = outcome(fn, input)
  return {result, trace: trace.slice()}
}
it('preserves nested getter order and the actual optional error method receiver', () => {
  const baseTrace = [
    'feeds',
    'feeds',
    'feeds',
    'config',
    'view',
    'uri',
    'config',
    'feeds',
    'config',
  ]
  expect(traced(build, 'items').trace).toEqual([
    ...baseTrace,
    'pages',
    'popular uri',
    'pages',
    'popular uri',
    'pages',
    'popular uri',
  ])
  expect(traced(build, 'placeholder').trace).toEqual([
    'count',
    'feeds',
    'count',
    'count',
    'pages',
    'popular uri',
    'pages',
    'popular uri',
    'pages',
    'popular uri',
  ])
  expect(traced(build, 'count').trace).toEqual(['count', 'feeds', 'count'])
  const pages = traced(build, 'pages')
  expect(pages.trace).toEqual([
    ...baseTrace,
    'pages',
    'popular uri',
    'pages',
    'popular uri',
    'pages',
  ])
  expect(pages.result.value?.map(x => x.type)).toEqual([
    'savedFeedsHeader',
    'savedFeed',
    'savedFeed',
    'popularFeedsHeader',
    'popularFeedsLoadingMore',
  ])
  const error = traced(build, 'error')
  expect(error.trace).toEqual([
    ...baseTrace,
    'popular toString',
    'search toString',
  ])
  expect(error.result.value?.at(-1)).toEqual({
    type: 'error',
    key: 'popularFeedsError',
    error: 'custom',
  })
  expect(traced(build, 'search').trace).toEqual(baseTrace)
})
