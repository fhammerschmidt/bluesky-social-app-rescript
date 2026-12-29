import {
  type FeedPostSlice,
  type FeedPostSliceItem,
} from '#/state/queries/LegacyPostFeedQuery'
import {type FeedRow} from './LegacyPostFeed'
import {type ImpressionContext, track} from './postFeedImpressions'
import {getPostPosition} from './postFeedRows'

// No analytics or native UI initialization: the actual live-status and schema
// functions run, and all metric and feedback calls go to an in-process sink.
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: undefined}),
  usePdsClient: () => undefined,
}))
jest.mock('#/state/appConfig', () => ({
  useAppConfig: () => ({liveNow: {allow: [], exceptions: []}}),
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => {
    throw Error('unexpected analytics hook')
  },
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useMaybeProfileShadow: () => undefined,
  updateProfileShadow: jest.fn(),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => undefined,
}))
jest.mock('#/state/ShellState', () => ({useTickEveryMinute: jest.fn()}))
jest.mock('#/lib/link-meta/linkMeta', () => ({
  getLinkMeta: jest.fn(),
  LikelyType: {HTML: 'html'},
}))
jest.mock('#/components/Dialog', () => ({useDialogContext: () => undefined}))
jest.mock('#/components/Toast', () => ({show: jest.fn()}))
jest.mock('#/lib/api/UploadBlob', () => ({uploadBlob: jest.fn()}))
jest.mock('#/lib/api/resolve', () => ({imageToThumb: jest.fn()}))

const now = new Date('2026-03-08T06:30:00Z').getTime()
const live = (host = 'twitch.tv', expiresAt = '2026-03-08T07:30:00Z') => ({
  status: 'app.bsky.actor.status#live',
  uri: 'at://did:plc:alice/app.bsky.actor.status/self',
  expiresAt,
  embed: {
    $type: 'app.bsky.embed.external#view',
    external: {uri: `https://${host}/live`, title: 'Live', description: ''},
  },
})
const standard = {
  $type: 'app.bsky.embed.external#view',
  external: {
    uri: 'https://example.test/article',
    title: 'Article',
    description: '',
    associatedRefs: [
      {uri: 'at://did:plc:writer/site.standard.document/example'},
    ],
  },
}
const image = (count: number) => ({
  $type: 'app.bsky.embed.images#view',
  images: Array.from({length: count}, () => ({})),
})
const gallery = (count: number) => ({
  $type: 'app.bsky.embed.gallery#view',
  items: [
    ...Array.from({length: count}, () => ({
      $type: 'app.bsky.embed.gallery#viewImage',
    })),
    {$type: 'app.bsky.embed.gallery#viewVideo'},
  ],
})
const item = (
  id: string,
  embed: unknown,
  actorStatus: unknown = undefined,
  reply: unknown = undefined,
) =>
  ({
    _reactKey: `key-${id}`,
    uri: `at://post/${id}`,
    post: {
      uri: `at://post/${id}`,
      author: {did: 'did:plc:alice', status: actorStatus},
      embed,
    },
    record: {reply},
  }) as unknown as FeedPostSliceItem
const slice = (items: FeedPostSliceItem[], selected: number) =>
  ({
    _isFeedPostSlice: true,
    _reactKey: 'slice-key',
    items,
    feedPostUri: items[selected].uri,
    isFallbackMarker: false,
    isIncompleteThread: false,
    feedContext: undefined,
    reqId: undefined,
  }) as FeedPostSlice
const row = (s: FeedPostSlice, index: number): FeedRow => ({
  type: 'sliceItem',
  key: s.items[index]._reactKey,
  slice: s,
  indexInSlice: index,
  showReplyTo: index === 0,
})
const grid = (items: FeedPostSliceItem[]): FeedRow => ({
  type: 'videoGridRow',
  key: 'grid',
  items,
  sourceFeedUri: 'source',
  feedContexts: [],
  reqIds: [],
})
const interstitial: FeedRow = {type: 'composerPrompt', key: 'prompt'}
const fixture = () => {
  const s = slice(
    [
      item('root', standard, live()),
      item('reply', gallery(5), live(), {parent: 'root'}),
    ],
    1,
  )
  const v = item('video', image(3), live())
  const after = slice([item('later', image(1), live('unknown.test'))], 0)
  return [
    interstitial,
    row(s, 0),
    row(s, 1),
    grid([s.items[1], v]),
    row(after, 0),
  ]
}

type Trace = unknown[][]
type SinkContext = ImpressionContext & {
  feedFeedback: {
    feedDescriptor: ImpressionContext['feedFeedback']['feedDescriptor']
    onItemSeen: (row: FeedRow) => unknown
  }
}
const makeContext = (
  rows: FeedRow[],
  flag: boolean,
  descriptor: ImpressionContext['feedFeedback']['feedDescriptor'],
  trace: Trace,
) => {
  class ObservedSet extends Set<string> {
    constructor(private name: string) {
      super()
    }
    override has(value: string) {
      trace.push(['has', this.name, value])
      return super.has(value)
    }
    override add(value: string) {
      trace.push(['add', this.name, value])
      return super.add(value)
    }
  }
  const features = {
    get PostGalleryEmbedEnable() {
      trace.push(['feature-key'])
      return 'PostGalleryEmbedEnable'
    },
    enabled(this: unknown, key: string) {
      trace.push(['feature-enabled', key, this === features])
      return flag
    },
  }
  const ax = {
    get features() {
      trace.push(['features'])
      return features
    },
    get metric() {
      trace.push(['metric-get'])
      return function (this: unknown, name: string, payload: object) {
        trace.push([
          'metric',
          name,
          payload,
          Reflect.ownKeys(payload),
          this === ax,
        ])
        return 'ignored'
      }
    },
  }
  const feedFeedback = {
    get feedDescriptor() {
      trace.push(['descriptor'])
      return descriptor
    },
    onItemSeen(this: unknown, r: FeedRow) {
      trace.push(['feedback', r.key, this === feedFeedback])
      return 'ignored'
    },
  }
  const context: SinkContext = {
    feedFeedback,
    feed: 'following',
    liveNowConfig: {
      canGoLive: true,
      currentAccountAllowedHosts: new Set(),
      defaultAllowedHosts: new Set(['twitch.tv']),
      allowedHostsExceptionsByDid: new Map(),
    },
    getPostPosition: function (this: unknown, kind, key) {
      trace.push(['position', kind, key, this === context])
      return getPostPosition(rows, key)
    },
    ax: ax as unknown as ImpressionContext['ax'],
    seenActorWithStatusRef: {current: new ObservedSet('actors')},
    seenPostUrisRef: {current: new ObservedSet('selected')},
    seenPerPostUrisRef: {current: new ObservedSet('all')},
  }
  return context
}
const portSeen = (
  context: SinkContext,
  r: FeedRow,
  top?: (r: FeedRow) => void,
) => {
  context.feedFeedback.onItemSeen(r)
  top?.(r)
  track(context, r)
}

describe.each(['legacy', 'v2'] as const)('%s feed impressions', kind => {
  const run = (
    rows: FeedRow[],
    flag: boolean,
    descriptor: ImpressionContext['feedFeedback']['feedDescriptor'],
  ) => {
    const trace: Trace = []
    const context = makeContext(rows, flag, descriptor, trace)
    const top =
      kind === 'v2'
        ? (r: FeedRow) => {
            trace.push(['top', r.key])
          }
        : undefined
    for (const r of rows.concat(rows.slice().reverse()))
      portSeen(context, r, top)
    return {
      trace,
      actors: [...context.seenActorWithStatusRef.current],
      selected: [...context.seenPostUrisRef.current],
      all: [...context.seenPerPostUrisRef.current],
    }
  }
  test('retains three independent dedup sets, feedback order, metric receiver and legacy position behavior', () => {
    const time = jest.spyOn(Date, 'now').mockReturnValue(now)
    try {
      const rows = fixture()
      for (const flag of [false, true])
        for (const descriptor of [
          undefined,
          '' as ImpressionContext['feedFeedback']['feedDescriptor'],
          'feedgen|custom' as const,
        ]) {
          const result = run(rows, flag, descriptor)
          expect(result.actors).toEqual(['did:plc:alice'])
          expect(result.selected).toEqual([
            'at://post/reply',
            'at://post/video',
            'at://post/later',
          ])
          expect(result.all).toEqual([
            'at://post/root',
            'at://post/reply',
            'at://post/later',
          ])
          const events = result.trace.filter(event => event[0] === 'metric')
          expect(events.map(event => event[1])).toEqual([
            'embed:standardSite:view',
            'live:view:post',
            'post:photoEmbed:impression',
            'post:view',
            'post:view',
            'post:photoEmbed:impression',
            'post:view',
          ])
          const feedDescriptor = descriptor || 'following'
          expect(events[0][2]).toStrictEqual({
            url: 'https://example.test/article',
          })
          expect(events[1][2]).toStrictEqual({
            subject: 'did:plc:alice',
            feed: 'following',
          })
          expect(events[2][2]).toStrictEqual({
            layout: 'carousel',
            totalImages: 5,
            postUri: 'at://post/reply',
            postAuthorDid: 'did:plc:alice',
            feedDescriptor,
          })
          expect(events[3][2]).toStrictEqual({
            uri: 'at://post/reply',
            authorDid: 'did:plc:alice',
            isReply: true,
            logContext: 'FeedItem',
            feedDescriptor,
            position: 0,
          })
          // The pinned TS lookup only locates sliceItem keys, even for grid events.
          expect(events[4][2]).toStrictEqual({
            uri: 'at://post/video',
            authorDid: 'did:plc:alice',
            isReply: false,
            logContext: 'FeedItem',
            feedDescriptor,
            position: undefined,
          })
          expect(events[5][2]).toStrictEqual({
            layout: 'single',
            totalImages: 1,
            postUri: 'at://post/later',
            postAuthorDid: 'did:plc:alice',
            feedDescriptor,
          })
          expect(events[6][2]).toStrictEqual({
            uri: 'at://post/later',
            authorDid: 'did:plc:alice',
            isReply: false,
            logContext: 'FeedItem',
            feedDescriptor,
            position: 3,
          })
          expect(events.every(event => event[4] === true)).toBe(true)
          expect(
            result.trace
              .filter(event => event[0] === 'position')
              .every(event => event[3] === false),
          ).toBe(true)
          expect(
            result.trace.filter(event => event[0] === 'feature-enabled'),
          ).toEqual([['feature-enabled', 'PostGalleryEmbedEnable', true]])
          const feedback = result.trace.filter(
            event => event[0] === 'feedback' || event[0] === 'top',
          )
          expect(feedback).toEqual(
            rows.concat(rows.slice().reverse()).flatMap(r =>
              kind === 'v2'
                ? [
                    ['feedback', r.key, true],
                    ['top', r.key],
                  ]
                : [['feedback', r.key, true]],
            ),
          )
        }
      expect(getPostPosition(rows, 'key-root')).toBe(0)
      expect(getPostPosition(rows, 'key-reply')).toBe(1)
      expect(getPostPosition(rows, 'grid')).toBeUndefined()
      expect(getPostPosition(rows, 'key-later')).toBe(3)
    } finally {
      time.mockRestore()
    }
  })
  test('counts only native gallery image tags and applies feature and live-status conditions', () => {
    const time = jest.spyOn(Date, 'now').mockReturnValue(now)
    try {
      for (const flag of [false, true])
        for (const count of [0, 1, 2, 4, 5, 8])
          for (const [embed, kind] of [
            [image(count), 'image'],
            [gallery(count), 'gallery'],
            [{$type: 'unrelated', images: []}, 'other'],
            [undefined, 'other'],
          ] as const)
            for (const status of [
              undefined,
              live(),
              live('unknown.test'),
              live('twitch.tv', '2026-03-08T00:00:00Z'),
            ]) {
              const s = slice([item('post', embed, status, {parent: 1})], 0),
                rows = [row(s, 0), grid([s.items[0]])]
              const events = run(rows, flag, undefined).trace.filter(
                event => event[0] === 'metric',
              )
              const photos = events.filter(
                event => event[1] === 'post:photoEmbed:impression',
              )
              if (kind === 'other') expect(photos).toEqual([])
              else
                expect(photos.map(event => event[2])).toEqual([
                  {
                    layout:
                      count === 1
                        ? 'single'
                        : (kind === 'gallery' ? count > 4 : flag)
                          ? 'carousel'
                          : 'grid',
                    totalImages: count,
                    postUri: 'at://post/post',
                    postAuthorDid: 'did:plc:alice',
                    feedDescriptor: 'following',
                  },
                ])
              expect(
                events.filter(event => event[1] === 'post:view'),
              ).toHaveLength(1)
              expect(
                events.filter(event => event[1] === 'live:view:post'),
              ).toHaveLength(
                status?.expiresAt === '2026-03-08T07:30:00Z' &&
                  status.embed.external.uri === 'https://twitch.tv/live'
                  ? 1
                  : 0,
              )
            }
    } finally {
      time.mockRestore()
    }
  })
  test('keeps original SDK getter order and stops tracking after raw callback failures', () => {
    const trace: Trace = []
    const observe = <T extends object>(value: T, label: string): T =>
      new Proxy(value, {
        get(target, key, receiver) {
          trace.push(['get', label, String(key)])
          return Reflect.get(target, key, receiver)
        },
      })
    const postItem = item('raw', gallery(5), undefined, {parent: 1})
    const observed = observe(
      {
        ...postItem,
        post: observe(postItem.post, 'post'),
        record: observe(postItem.record, 'record'),
      },
      'item',
    )
    const s = observe(slice([observed], 0), 'slice')
    const r = row(s, 0)
    trace.length = 0
    const ctx = makeContext([r], false, undefined, trace)
    portSeen(ctx, r)
    expect(
      trace
        .filter(event => event[0] === 'get')
        .map(event => `${String(event[1])}.${String(event[2])}`),
    ).toStrictEqual(
      'slice.items item.post post.uri post.uri post.embed post.embed post.embed post.embed post.embed post.embed post.uri post.author post.uri slice.feedPostUri post.uri post.uri slice.items item._reactKey post.uri post.author item.record record.reply post.author'.split(
        ' ',
      ),
    )
    const raw = {raw: 'failure'}
    const fail = () => {
      // oxlint-disable-next-line typescript/only-throw-error -- preserve raw JavaScript callback failure identity
      throw raw
    }
    const noTop = () => {}
    const invoke = (ctx: SinkContext, top?: (r: FeedRow) => void) => {
      let reason: unknown
      try {
        portSeen(ctx, r, top)
      } catch (e) {
        reason = e
      }
      expect(reason).toBe(raw)
    }
    const feedbackCtx = makeContext([r], false, undefined, trace)
    feedbackCtx.feedFeedback.onItemSeen = fail
    invoke(feedbackCtx)
    expect([...feedbackCtx.seenPerPostUrisRef.current]).toEqual([])
    if (kind === 'v2') {
      const topCtx = makeContext([r], false, undefined, trace)
      invoke(topCtx, fail)
      expect([...topCtx.seenPerPostUrisRef.current]).toEqual([])
    }
    const metricCtx = makeContext([r], false, undefined, trace)
    const previous = Object.getOwnPropertyDescriptor(metricCtx.ax, 'metric')
    if (!previous) throw Error('missing metric getter')
    Object.defineProperty(metricCtx.ax, 'metric', {
      get: fail,
      configurable: true,
    })
    invoke(metricCtx, noTop)
    expect([...metricCtx.seenPerPostUrisRef.current]).toEqual(['at://post/raw'])
    expect([...metricCtx.seenPostUrisRef.current]).toEqual([])
    Object.defineProperty(metricCtx.ax, 'metric', previous)
    portSeen(metricCtx, r, noTop)
    expect([...metricCtx.seenPostUrisRef.current]).toEqual(['at://post/raw'])
  })
})
