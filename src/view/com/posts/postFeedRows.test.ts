import {
  type FeedPage,
  type FeedPostSlice,
  type FeedPostSliceItem,
} from '#/state/queries/LegacyPostFeedQuery'
import {type FeedRow} from './LegacyPostFeed'
import {
  appendSliceRows,
  appendVideoRows,
  getItemsForFeedback,
  isThreadChildAt,
  isThreadParentAt,
} from './postFeedRows'

const videoView = {$type: 'app.bsky.embed.video#view'}
const makeItem = (
  index: number,
  did = 'did:other',
  parent?: string,
  embed: unknown = videoView,
) =>
  ({
    _reactKey: `key-${index}`,
    uri: `at://item/${index}`,
    post: {author: {did}, embed},
    parentAuthor: parent === undefined ? undefined : {did: parent},
  }) as unknown as FeedPostSliceItem
const makeSlice = (
  items: FeedPostSliceItem[],
  options: Partial<FeedPostSlice> = {},
) =>
  ({
    _isFeedPostSlice: true,
    _reactKey: 'slice-key',
    items,
    isIncompleteThread: false,
    isFallbackMarker: false,
    feedContext: 'context',
    reqId: undefined,
    feedPostUri: items[0]?.uri ?? 'missing',
    ...options,
  }) as FeedPostSlice
const makePage = (slices: FeedPostSlice[]) => ({slices}) as FeedPage
const header: FeedRow = {type: 'loading', key: 'existing'}
const rowsForSlice = (
  slice: FeedPostSlice,
  index: number,
  date: number | undefined,
  blocked: string[],
  pressed: Set<string>,
) => {
  const rows: FeedRow[] = [header]
  appendSliceRows(rows, slice, index, date, blocked, pressed)
  return rows
}
const rowsForVideo = (
  pages: FeedPage[],
  cols: number,
  source: string,
  blocked: string[],
) => {
  const rows: FeedRow[] = [header]
  appendVideoRows(rows, pages, cols, source, blocked)
  return rows
}

describe('feed row layouts', () => {
  test('matches complete slice layouts, moderation, placeholders, and raw SDK identities', () => {
    let compared = 0
    for (const count of [0, 1, 2, 3, 4, 8])
      for (const incomplete of [false, true])
        for (const fallback of [false, true])
          for (const blockedIndex of [-1, 0, count - 1])
            for (const pressedIndex of [-1, 0, count - 1])
              for (const parentSame of [false, true]) {
                const items = Array.from({length: count}, (_, i) =>
                  makeItem(
                    i,
                    i === blockedIndex ? 'did:blocked' : 'did:other',
                    parentSame ? 'did:other' : 'did:parent',
                  ),
                )
                const slice = makeSlice(items, {
                  isIncompleteThread: incomplete,
                  isFallbackMarker: fallback,
                })
                const blocked = ['did:blocked'],
                  pressed = new Set(
                    pressedIndex < 0 ? [] : [`at://item/${pressedIndex}`],
                  )
                const actual = rowsForSlice(
                  slice,
                  7,
                  undefined,
                  blocked,
                  pressed,
                )
                expect(actual[0]).toBe(header)
                if (fallback) {
                  expect(actual.slice(1)).toStrictEqual([
                    {
                      type: 'fallbackMarker',
                      key: 'sliceFallbackMarker-7-undefined',
                    },
                  ])
                } else if (blockedIndex >= 0 && blockedIndex < count) {
                  expect(actual).toHaveLength(1)
                } else {
                  const shortened = incomplete && count >= 3
                  const indices = shortened
                    ? [0, count - 2, count - 1]
                    : items.map((_, i) => i)
                  const rows = actual
                    .slice(1)
                    .filter(row => row.type !== 'sliceViewFullThread')
                  expect(rows).toHaveLength(indices.length)
                  indices.forEach((index, pos) => {
                    const row = rows[pos]
                    expect(row.key).toBe(items[index]._reactKey)
                    if (index === pressedIndex) {
                      expect(row.type).toBe('showLessFollowup')
                      return
                    }
                    if (row.type !== 'sliceItem')
                      throw Error('expected slice item')
                    expect(row.slice).toBe(slice)
                    expect(row.indexInSlice).toBe(index)
                    expect(row.showReplyTo).toBe(
                      shortened ? pos === 1 && !parentSame : pos === 0,
                    )
                    const feedback = getItemsForFeedback(row)
                    expect(feedback.map(x => x.item)).toStrictEqual(items)
                    feedback.forEach((x, i) => expect(x.item).toBe(items[i]))
                  })
                  const fullThread = actual.filter(
                    row => row.type === 'sliceViewFullThread',
                  )
                  expect(fullThread).toStrictEqual(
                    shortened
                      ? [
                          {
                            type: 'sliceViewFullThread',
                            key: 'slice-key-viewFullThread',
                            uri: items[0].uri,
                          },
                        ]
                      : [],
                  )
                  if (shortened) expect(actual[2]).toBe(fullThread[0])
                }
                compared++
              }
    expect(compared).toBe(432)
  })
  test('matches complete video grids across page boundaries including strict video tags and blocked authors', () => {
    const candidates = [
      makeItem(0),
      makeItem(1, 'did:blocked'),
      makeItem(2, 'did:other', undefined, {}),
      makeItem(3),
      makeItem(4, 'did:other', undefined, null),
      makeItem(5),
      makeItem(6),
      makeItem(7, 'did:other', undefined, {
        $type: 'app.bsky.embed.external#view',
      }),
    ]
    const pages = [
      makePage([
        makeSlice([candidates[1], candidates[0]], {
          feedPostUri: candidates[0].uri,
        }),
        makeSlice([candidates[1]], {reqId: 'b'}),
        makeSlice([candidates[2]]),
      ]),
      makePage(
        candidates.slice(3).map((item, i) =>
          makeSlice([item], {
            feedContext: i % 2 ? 'context-' + i : undefined,
            reqId: i % 2 ? undefined : 'id-' + i,
          }),
        ),
      ),
      makePage([makeSlice([], {feedPostUri: 'missing'})]),
    ]
    for (const cols of [1, 2, 3, 4])
      for (const blocked of [[], ['did:blocked'], ['did:other']]) {
        const actual = rowsForVideo(pages, cols, 'source', blocked)
        expect(actual[0]).toBe(header)
        const expected = [
          candidates[0],
          candidates[1],
          candidates[3],
          candidates[5],
          candidates[6],
        ].filter(item => !blocked.includes(item.post.author.did))
        const videoRows = actual
          .slice(1)
          .filter(row => row.type === 'videoGridRow')
        expect(videoRows).toHaveLength(Math.ceil(expected.length / cols))
        expect(videoRows.flatMap(row => row.items)).toStrictEqual(expected)
        videoRows.forEach((row, index) => {
          const group = expected.slice(index * cols, (index + 1) * cols)
          expect(row.key).toBe(group.map(item => item._reactKey).join('-'))
          expect(row.sourceFeedUri).toBe('source')
          row.items.forEach((item, i) => expect(item).toBe(group[i]))
          for (const [i, item] of row.items.entries()) {
            const originalSlice = pages
              .flatMap(page => page.slices)
              .find(slice => slice.feedPostUri === item.uri)
            expect(row.feedContexts[i]).toBe(originalSlice?.feedContext)
            expect(row.reqIds[i]).toBe(originalSlice?.reqId)
          }
          expect(getItemsForFeedback(row)).toStrictEqual(
            row.items.map((item, i) => ({
              item,
              feedContext: row.feedContexts[i],
              reqId: row.reqIds[i],
            })),
          )
        })
      }
  })
  test('keeps all thread bounds and feedback raw sparse array behavior', () => {
    for (const arr of [[], [1], [1, 2], [1, 2, 3]])
      for (const index of [-Infinity, -1, 0, 0.5, 1, 2, 5, Infinity, NaN]) {
        expect(isThreadParentAt(arr, index)).toBe(
          arr.length !== 1 && index < arr.length - 1,
        )
        expect(isThreadChildAt(arr, index)).toBe(arr.length !== 1 && index > 0)
      }
    const item = makeItem(1),
      slots = new Array<FeedPostSliceItem>(3)
    slots[2] = item
    const row: FeedRow = {
      type: 'videoGridRow',
      key: 'sparse',
      items: slots,
      feedContexts: [],
      reqIds: [undefined, undefined, 'request'],
      sourceFeedUri: 'source',
    }
    const actual = getItemsForFeedback(row)
    expect(actual).toHaveLength(3)
    expect(actual[2]).toStrictEqual({
      item,
      feedContext: undefined,
      reqId: 'request',
    })
    expect(0 in actual).toBe(false)
    expect(actual[2].item).toBe(item)
  })
  test('keeps repeated getters in original order without reading unrelated record data', () => {
    const trace: string[] = []
    const items = [
      makeItem(0),
      makeItem(1, 'did:other', 'did:other'),
      makeItem(2),
    ]
    const slice = makeSlice(items, {isIncompleteThread: true})
    const observe = <T extends object>(value: T, label: string): T =>
      new Proxy(value, {
        get(target, key, receiver) {
          trace.push(`${label}.${String(key)}`)
          return Reflect.get(target, key, receiver)
        },
      })
    slice.items = items.map((item, index) => observe(item, `item${index}`))
    const raw = observe(slice, 'slice')
    const expectedTrace = [
      'slice.isFallbackMarker',
      'slice.items',
      'item0.post',
      'item1.post',
      'item2.post',
      'slice.isIncompleteThread',
      'slice.items',
      'slice.items',
      'slice.items',
      'slice.items',
      'item0._reactKey',
      'slice.items',
      'item0.uri',
      'slice._reactKey',
      'slice.items',
      'item0.uri',
      'slice.items',
      'item1._reactKey',
      'slice.items',
      'item1.parentAuthor',
      'slice.items',
      'item1.post',
      'slice.items',
      'item1.uri',
      'slice.items',
      'item2._reactKey',
      'slice.items',
      'item2.uri',
    ]
    const actual = rowsForSlice(raw, 0, 12, [], new Set())
    expect(trace).toStrictEqual(expectedTrace)
    expect(actual.map(row => row.type)).toStrictEqual([
      'loading',
      'sliceItem',
      'sliceViewFullThread',
      'sliceItem',
      'sliceItem',
    ])
    expect(
      actual
        .filter(row => row.type === 'sliceItem')
        .every(row => row.slice === raw),
    ).toBe(true)
  })
})
