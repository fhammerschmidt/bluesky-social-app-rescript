import {RichText} from '@bsky/sdk/richtext'

import {DISCOVER_FEED_URI, KNOWN_SHUTDOWN_FEEDS} from '#/lib/constants'
import {
  type FeedPostSlice,
  type FeedPostSliceItem,
} from '#/state/queries/LegacyPostFeedQuery'
import {
  plan as planV2,
  type PlanFollowingV2Input,
} from '#/features/followingV2/home/followingV2PostFeedRows'
import {type FeedPage as FollowingV2Page} from '#/features/followingV2/home/queries/postFeed'
import {type PlanInput, planLegacy} from './postFeedRows'

// The existing post-feed query tests stub these hook dependencies; the planner
// uses the real findGaps implementation and never runs the query hooks.
jest.mock('#/state/preferences/LanguagePreferences', () => ({
  getAppLanguageAsContentLanguage: () => '',
  getContentLanguages: () => [],
}))
jest.mock('#/state/preferences/FeedTuners', () => ({useFeedTuners: () => []}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => undefined,
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: undefined}),
}))
jest.mock('#/state/session', () => ({
  useAppviewClient: () => undefined,
  useSession: () => ({hasSession: true}),
}))
jest.mock('#/view/com/posts/PostFeedErrorMessage', () => ({
  KnownError: {FeedSignedInOnly: 'FeedSignedInOnly'},
}))

const item = (index: number, blocked = false) =>
  ({
    _reactKey: `item-${index}`,
    uri: `at://post/${index}`,
    post: {
      author: {did: blocked ? 'did:blocked' : 'did:ok'},
      embed: {$type: 'app.bsky.embed.video#view'},
    },
  }) as unknown as FeedPostSliceItem
const slice = (index: number, blocked = false) =>
  ({
    _isFeedPostSlice: true,
    _reactKey: `slice-${index}`,
    isIncompleteThread: false,
    isFallbackMarker: false,
    items: [item(index, blocked)],
    feedPostUri: `at://post/${index}`,
    feedContext: undefined,
    reqId: `req-${index}`,
  }) as FeedPostSlice
const page = (
  slices: FeedPostSlice[],
  options: Partial<FollowingV2Page> = {},
) => ({slices, cursor: undefined, ...options}) as FollowingV2Page
const slices = Array.from({length: 8}, (_, i) => slice(i, i === 2))
const pages = [page(slices.slice(0, 4)), page(slices.slice(4))]
const gappedPages = [
  page([slice(0)], {cursor: 'gap-a', since: 'start-b', startCursor: 'start-a'}),
  page([], {cursor: 'gap-b', since: 'start-c', startCursor: 'start-b'}),
  page([slice(2)], {cursor: 'gap-c', since: 'start-d', startCursor: 'start-c'}),
  page([slice(3)], {startCursor: 'gap-c'}),
]
const description = new RichText({text: 'description'})
const refreshError = new Error('original refresh failure')
const base: PlanInput = {
  description: undefined,
  isFetched: true,
  isError: false,
  isEmpty: false,
  lastFetchedAt: 12.5,
  data: {pages},
  feed: 'following',
  feedType: 'following',
  feedUriOrActorDid: undefined,
  feedTab: undefined,
  hasSession: true,
  showProgressInterstitial: false,
  trendingVideoDisabled: false,
  videoGridColumns: 2,
  isVideoFeed: false,
  areVideoFeedsEnabled: true,
  hasPressedShowLessUris: new Set(['at://post/4']),
  ageAssuranceBannerState: {visible: true},
  isCurrentFeedAtStartupSelected: true,
  blockedOrMutedAuthors: ['did:blocked'],
  trendingIndices: {topics: 1, videos: 3, accounts: 5},
}
const setFeed = (feed: string) => {
  const [feedType, feedUriOrActorDid, feedTab] = feed.split('|')
  return {feed, feedType, feedUriOrActorDid, feedTab}
}
const v2 = (
  common: PlanInput,
  options: Partial<PlanFollowingV2Input> = {},
): PlanFollowingV2Input => ({
  common,
  isAnchored: false,
  isRetryingError: false,
  refreshError: undefined,
  ...options,
})
const kinds = (rows: ReturnType<typeof planV2>) => rows.map(row => row.type)
const decorated = (rows: ReturnType<typeof planV2>) =>
  rows
    .filter(
      row =>
        row.type.startsWith('interstitial') ||
        [
          'composerPrompt',
          'ageAssuranceBanner',
          'liveEventFeedsAndTrendingBanner',
        ].includes(row.type),
    )
    .map(row => row.key)

describe('feed list phases', () => {
  test('distinguishes loading, empty and failed queries from data restored before v2 moderation', () => {
    const opts = {...base, description}
    expect(kinds(planLegacy({...opts, isFetched: false}))).toEqual([
      'description',
      'loading',
    ])
    expect(
      kinds(planLegacy({...opts, isFetched: false, isVideoFeed: true})),
    ).toEqual(['description', 'videoGridRowPlaceholder'])
    expect(kinds(planLegacy({...opts, isEmpty: true, isError: true}))).toEqual([
      'description',
      'error',
    ])
    expect(kinds(planLegacy({...opts, isEmpty: true, isError: false}))).toEqual(
      ['description', 'empty'],
    )
    expect(kinds(planLegacy({...opts, data: undefined}))).toEqual([
      'description',
    ])
    expect(kinds(planV2(v2({...opts, data: undefined})))).toEqual([
      'description',
      'loading',
    ])
    expect(kinds(planV2(v2({...opts, data: null, isEmpty: true})))).toEqual([
      'description',
      'loading',
    ])
    expect(
      kinds(
        planV2(v2({...opts, data: undefined, isEmpty: true, isError: true})),
      ),
    ).toEqual(['description', 'error'])
    expect(
      kinds(
        planV2(
          v2(
            {...opts, isEmpty: true, isError: true},
            {isRetryingError: true, refreshError},
          ),
        ),
      ),
    ).toEqual(['description', 'loading'])
    const failed = planV2(v2({...opts, isError: true}, {refreshError}))
    expect(failed[0]).toStrictEqual({
      type: 'refreshError',
      key: 'refreshError',
      error: refreshError,
    })
    if (failed[0].type === 'refreshError')
      expect(failed[0].error).toBe(refreshError)
    expect(Reflect.ownKeys(failed[1])).toEqual(['key', 'type', 'value'])
    if (failed[1].type === 'description')
      expect(failed[1].value).toBe(description)
    expect(failed.at(-1)).toStrictEqual({
      type: 'loadMoreError',
      key: 'loadMoreError',
    })
    expect(
      kinds(
        planLegacy({
          ...opts,
          ...setFeed(`feedgen|${KNOWN_SHUTDOWN_FEEDS[0]}`),
          isFetched: false,
        }),
      ),
    ).toEqual(['description', 'feedShutdownMsg', 'loading'])
    expect(
      kinds(
        planLegacy({
          ...opts,
          description: new RichText({text: ''}),
          isFetched: false,
        }),
      ),
    ).toEqual(['loading'])
  })
  test('preserves independent following, discover, and profile interstitial placement', () => {
    expect(decorated(planLegacy(base))).toEqual(['composerPrompt-0'])
    expect(decorated(planV2(v2(base)))).toEqual(['composerPrompt-0'])
    expect(decorated(planV2(v2(base, {isAnchored: true})))).toEqual([])
    expect(
      decorated(
        planLegacy({
          ...base,
          ...setFeed('author|did:person|posts_and_author_threads'),
        }),
      ),
    ).toEqual(['interstitial-5-12.5'])
    // Other feeds honor startup selection, independently of banner visibility.
    expect(
      decorated(
        planLegacy({
          ...base,
          ...setFeed('author|did:person|likes'),
          ageAssuranceBannerState: {visible: false},
        }),
      ),
    ).toEqual(['ageAssuranceBanner-0'])
    const discover = {...base, ...setFeed(`feedgen|${DISCOVER_FEED_URI}`)}
    expect(decorated(planLegacy(discover))).toEqual([
      'ageAssuranceBanner-0',
      'liveEventFeedsAndTrendingBanner-0',
      'composerPrompt-0',
      'interstitialFeedTrendingTopics-1',
      'interstitial-3-12.5',
      'interstitial-5-12.5',
    ])
    const collision = {
      ...discover,
      trendingIndices: {topics: 2, videos: 3, accounts: 3},
      showProgressInterstitial: true,
    }
    // The topic still appears where the blocked post is suppressed, and a
    // disabled video occupying the accounts slot does not fall through.
    expect(
      decorated(planV2(v2({...collision, trendingVideoDisabled: true}))),
    ).toEqual([
      'interstitial-0-12.5',
      'liveEventFeedsAndTrendingBanner-0',
      'composerPrompt-0',
      'interstitialFeedTrendingTopics-2',
    ])
    expect(decorated(planLegacy({...discover, hasSession: false}))).toEqual([])
    expect(decorated(planLegacy({...discover, isVideoFeed: true}))).toEqual([])
    const unselected = planLegacy({
      ...discover,
      isCurrentFeedAtStartupSelected: false,
    })
    expect(decorated(unselected)).not.toContain('ageAssuranceBanner-0')
    const visible = planLegacy(discover)
    expect(visible.find(row => row.key === 'item-2')).toBeUndefined()
    expect(visible.find(row => row.key === 'item-4')?.type).toBe(
      'showLessFollowup',
    )
  })
  test('uses the real v2 gap algorithm, collapsing neighboring gaps and keeping stable keys when filled', () => {
    const gapRows = (
      data: PlanInput['data'],
      anchored: boolean,
      video = false,
    ) =>
      planV2(
        v2({...base, data, isVideoFeed: video}, {isAnchored: anchored}),
      ).filter(row => row.type === 'gap')
    expect(gapRows({pages: gappedPages}, true)).toStrictEqual([
      {type: 'gap', key: 'gap-gap-a', cursor: 'gap-a', isOpen: true},
      {type: 'gap', key: 'gap-gap-c', cursor: 'gap-c', isOpen: false},
    ])
    expect(gapRows({pages: gappedPages}, false)).toEqual([])
    expect(gapRows({pages: gappedPages}, true, true)).toEqual([])
    expect(gapRows({pages: gappedPages.slice(0, 1)}, true)).toEqual([])
    expect(
      gapRows(
        {pages: [{...gappedPages[0], cursor: ''}, ...gappedPages.slice(1)]},
        true,
      ),
    ).toStrictEqual([
      {type: 'gap', key: 'gap-gap-c', cursor: 'gap-c', isOpen: false},
    ])
    const filled = [
      gappedPages[0],
      {...gappedPages[1], startCursor: 'gap-a'},
      ...gappedPages.slice(2),
    ]
    expect(gapRows({pages: filled}, true)[0]).toStrictEqual({
      type: 'gap',
      key: 'gap-gap-a',
      cursor: 'gap-a',
      isOpen: false,
    })
  })
  test('preserves original lazy reads of nested banner, trending, page and cursor properties', () => {
    const trace: string[] = []
    const observe = <T extends object>(value: T, label: string): T =>
      new Proxy(value, {
        get(target, key, receiver) {
          trace.push(`${label}.${String(key)}`)
          return Reflect.get(target, key, receiver)
        },
      })
    const data = observe(
      {pages: gappedPages.map((p, i) => observe(p, `page${i}`))},
      'data',
    )
    const opts = {
      ...base,
      ...setFeed(`feedgen|${DISCOVER_FEED_URI}`),
      data,
      ageAssuranceBannerState: observe({visible: true}, 'banner'),
      trendingIndices: observe({topics: 1, videos: 2, accounts: 3}, 'trending'),
      description: observe(description, 'description'),
    }
    planV2(v2(opts))
    expect(trace.splice(0)).toStrictEqual(
      'data.pages page0.slices banner.visible page1.slices page2.slices trending.topics page3.slices trending.topics trending.videos description.text description.unicodeText'.split(
        ' ',
      ),
    )
    planV2(v2(opts, {isAnchored: true}))
    expect(trace.splice(0)).toStrictEqual(
      'data.pages page0.slices page0.since page0.cursor page0.cursor page0.since page1.startCursor page0.since page1.slices page1.since page1.cursor page1.cursor page1.since page2.startCursor page1.since page2.slices page2.since page2.cursor page2.cursor page2.since page3.startCursor page2.since page3.slices data.pages page0.slices banner.visible page0.cursor page0.cursor page0.cursor page1.slices page2.slices trending.topics page2.cursor page2.cursor page2.cursor page3.slices trending.topics trending.videos description.text description.unicodeText'.split(
        ' ',
      ),
    )
  })
})
