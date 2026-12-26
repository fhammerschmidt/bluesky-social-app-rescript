import {type ThreadItem} from '#/state/queries/usePostThread'
import {
  deferReplySkeletons,
  isTombstoneView,
  selectAnchor,
  sliceItems,
} from '#/screens/PostThread/ThreadPaging'

const notFound = (depth: number): ThreadItem => ({
  type: 'threadPostNotFound',
  key: String(depth),
  uri: `at://did:plc:a/app.bsky.feed.post/${depth}`,
  depth,
  value: {},
})

it('preserves the inclusive parent and child paging limits for a tombstone anchor', () => {
  const parent2 = notFound(-2)
  const parent1 = notFound(-1)
  const anchor = notFound(0)
  const child = notFound(1)
  const composer: ThreadItem = {type: 'replyComposer', key: 'compose'}
  const items = [parent2, parent1, anchor, child, composer]
  const parents = {current: 0}
  const children = {current: 0}

  expect(sliceItems(items, false, 0, 0, parents, children)).toEqual([
    parent1,
    anchor,
    child,
  ])
  expect(parents.current).toBe(2)
  expect(children.current).toBe(2)
  expect(sliceItems(items, true, 0, 0, parents, children)).toEqual([
    anchor,
    child,
  ])
  expect(selectAnchor(items)).toEqual({hasParents: true})
})

it('defers reply skeletons without removing the anchor or changing visible row identity', () => {
  const anchor: ThreadItem = {type: 'skeleton', key: 'a', item: 'anchor'}
  const reply: ThreadItem = {type: 'skeleton', key: 'r', item: 'reply'}
  const rows = [anchor, reply]

  expect(deferReplySkeletons(rows, false)).toEqual([anchor])
  expect(deferReplySkeletons(rows, false)[0]).toBe(anchor)
  expect(deferReplySkeletons(rows, true)).toBe(rows)
  expect(isTombstoneView([])).toBe(true)
  expect(isTombstoneView([anchor])).toBe(false)
  expect(isTombstoneView([notFound(0)])).toBe(true)
})
