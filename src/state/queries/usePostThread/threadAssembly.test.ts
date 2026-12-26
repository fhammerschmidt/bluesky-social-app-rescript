import {
  buildThread,
  getBranch,
} from '#/state/queries/usePostThread/ThreadQueryAssembly'
import {
  type ApiThreadItem,
  type ThreadItem,
} from '#/state/queries/usePostThread/types'

describe('thread assembly', () => {
  it('includes descendants, not siblings, in inclusive branch boundaries', () => {
    const thread: ApiThreadItem[] = [0, 1, 2, 3, 2, 1].map(depth => ({
      uri: 'at://did:plc:alice/app.bsky.feed.post/1',
      depth,
      value: {$type: 'app.bsky.unspecced.defs#threadItemNotFound'},
    }))
    expect(getBranch(thread, 1, 1)).toEqual({start: 1, end: 4, length: 3})
    expect(getBranch(thread, 4, 2)).toEqual({start: 4, end: 4, length: 0})
  })

  it('preserves memoized row and callback references without mutating input', () => {
    const row: ThreadItem = {
      type: 'threadPostNotFound',
      key: 'anchor',
      uri: 'at://did:plc:alice/app.bsky.feed.post/1',
      depth: 0,
      value: {$type: 'app.bsky.unspecced.defs#threadItemNotFound'},
    }
    const threadItems = [row]
    const showOtherItems = jest.fn()
    const result = buildThread({
      threadItems,
      otherThreadItems: [],
      serverOtherThreadItems: [],
      isLoading: false,
      hasSession: true,
      otherItemsVisible: false,
      hasOtherThreadItems: true,
      showOtherItems,
    })
    expect(result[0]).toBe(row)
    expect(result[1]).toEqual({
      type: 'showOtherReplies',
      key: 'showOtherReplies',
      onPress: showOtherItems,
    })
    expect(threadItems).toEqual([row])
  })
})
