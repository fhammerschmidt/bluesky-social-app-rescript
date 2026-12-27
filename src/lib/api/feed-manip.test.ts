import {type app} from '#/lexicons'
import {createSlices as createFeedViewPostsSlices} from './FeedSlice'
import {make, tune} from './FeedTuner'

jest.mock('./feed/HomeFeedApi', () => ({
  FALLBACK_MARKER_POST: {post: {uri: 'at://did:plc:test/app.bsky.feed.post/1'}},
}))

const author = {
  $type: 'app.bsky.actor.defs#profileViewBasic',
  did: 'did:plc:alice',
  handle: 'alice.test',
} satisfies app.bsky.actor.defs.ProfileViewBasic

function post(id: string) {
  return {
    $type: 'app.bsky.feed.defs#postView',
    uri: `at://did:plc:alice/app.bsky.feed.post/${id}`,
    cid: id,
    author,
    record: {
      $type: 'app.bsky.feed.post',
      text: id,
      createdAt: '2026-08-31T00:00:00.000Z',
    },
    indexedAt: '2026-08-31T00:00:00.000Z',
  } satisfies app.bsky.feed.defs.PostView
}

describe('createFeedViewPostsSlices', () => {
  it('preserves selected numbering and infers hydrated parent and root numbering', () => {
    const root = post('root')
    const parent = post('parent')
    const selected = post('selected')
    const feedPost = {
      post: selected,
      reply: {root, parent},
      opThreadPostIndex: 3,
      opThreadPostCount: 4,
    } satisfies app.bsky.feed.defs.FeedViewPost

    const [slice] = createFeedViewPostsSlices([feedPost])

    expect(
      slice.items.map(item => [item.post.uri, item.postNumbering]),
    ).toEqual([
      [root.uri, {opThreadPostIndex: 1, opThreadPostCount: 4}],
      [parent.uri, {opThreadPostIndex: 2, opThreadPostCount: 4}],
      [selected.uri, {opThreadPostIndex: 3, opThreadPostCount: 4}],
    ])
  })
})

describe('feed tuner cache', () => {
  it('does not consume seen keys in a dry run and drops repeated leading context', () => {
    const root = post('root')
    const parent = post('parent')
    const reply = post('reply')
    const tuner = make([])
    const feed = [{post: root}, {post: reply, reply: {root, parent}}]
    expect(tune(tuner, feed, true)).toHaveLength(2)
    expect(tuner.seenUris.size).toBe(0)
    const selected = tune(tuner, feed, false)
    expect(selected[1].items.map(item => item.post.uri)).toEqual([
      parent.uri,
      reply.uri,
    ])
    expect(tune(tuner, feed, false)).toEqual([])
  })
})
