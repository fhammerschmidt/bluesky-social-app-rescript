import {createElement, isValidElement} from 'react'
import {type StyleProp, StyleSheet, type ViewStyle} from 'react-native'
import {act} from '@testing-library/react-native'

import {
  call,
  clear,
  last,
  mockAccount,
  mockCaptures,
  mockHidden,
  mockMeasured,
  mockModeration,
  mockNode,
  mockOnShowLess,
  mockStash,
  mockTombstone,
  mockTrace,
  renderWithHost,
  resetTrace,
  setPostShadow,
} from '../../post/__fixtures__/postPresentationMocks'

const {PostFeedItem, make: makeComponent} =
  require('../PostFeedItem') as typeof import('../PostFeedItem')
const did = mockAccount.did
const uri = `at://${did}/app.bsky.feed.post/a`
const make = (text = 'hello') => {
  const record = {
    $type: 'app.bsky.feed.post',
    text,
    createdAt: '2026-01-01T00:00:00.000Z',
    langs: ['en'],
    topic: {value: 'topic'},
  }
  const author = {did, handle: 'a.test', associated: {labeler: true}}
  const post = {
    $type: 'app.bsky.feed.defs#postView',
    uri,
    cid: 'cid',
    author,
    record,
    indexedAt: '2026-01-01T00:00:00.000Z',
    embed: {
      $type: 'app.bsky.embed.external#view',
      external: {
        uri: 'https://example.com',
        title: 'title',
        description: 'info',
      },
    },
  }
  const rootPost = {
    ...post,
    threadgate: {
      record: {
        $type: 'app.bsky.feed.threadgate',
        post: uri,
        createdAt: '2026-01-01T00:00:00.000Z',
      },
    },
  }
  const reason = {
    $type: 'app.bsky.feed.defs#reasonRepost',
    by: author,
    indexedAt: '2026-01-01T00:00:00.000Z',
    uri: `at://${did}/app.bsky.feed.repost/a`,
    cid: 'repost',
  }
  return {
    post,
    record,
    rootPost,
    reason,
    postNumbering: {opThreadPostIndex: 1, opThreadPostCount: 2},
    feedContext: 'context',
    reqId: 'request',
    moderation: mockModeration,
    parentAuthor: author,
    showReplyTo: true,
    isThreadChild: true,
    isThreadLastChild: true,
    isThreadParent: true,
    hideTopBorder: false,
    isParentBlocked: false,
    isParentNotFound: false,
    onShowLess: mockOnShowLess,
  }
}

const mount = (props: ReturnType<typeof make>) =>
  renderWithHost(
    createElement(
      PostFeedItem,
      props as unknown as React.ComponentProps<typeof PostFeedItem>,
    ),
  )

test('retains the named JSX component and public make alias', () => {
  expect(makeComponent).toBe(PostFeedItem)
  expect(PostFeedItem.name).toBe('PostFeedItem')
})

test('retains the actual gallery Bleed host ref and avoids rerendering post children on hover', () => {
  clear()
  const props = make()
  const r = mount(props)
  const initial = last('Link')!
  expect(
    StyleSheet.flatten(initial.style as StyleProp<ViewStyle>),
  ).toMatchObject({overflow: 'hidden'})
  expect(Boolean((mockMeasured as {current: unknown}).current)).toBe(true)
  expect(typeof initial.ref).toBe('function')
  ;(initial.ref as (node: unknown) => unknown)(mockNode)
  expect((mockMeasured as {current: unknown}).current === mockNode).toBe(true)
  act(() => {
    call('Link', 'onPointerEnter')
  })
  expect(last('SubtleHover')?.hover).toBe(true)
  act(() => {
    call('Link', 'onPointerLeave')
  })
  expect(last('SubtleHover')?.hover).toBe(false)
  for (const name of [
    'PostControls',
    'RichText',
    'PostMeta',
    'PostAlerts',
    'Embed',
    'KnownLikers',
  ])
    expect(mockCaptures[name]).toHaveLength(1)
  expect(mockCaptures.SubtleHover).toHaveLength(3)
  expect(last('Link')?.onPointerEnter).toBe(initial.onPointerEnter)
  expect(last('Link')?.onPointerLeave).toBe(initial.onPointerLeave)
  expect(last('Link')?.ref).toBe(initial.ref)
  r.unmount()
  expect((mockMeasured as {current: unknown}).current).toBeNull()
})

test('edited feed item retains raw SDK post identity and sends the original interaction/action order', () => {
  clear()
  const props = make()
  mockHidden.add(uri)
  const edited = {...props.record, text: 'edited'}
  const shadow = {...props.post, record: edited}
  setPostShadow(shadow, edited)
  const r = mount(props)
  expect(last('PostControls')?.post).toBe(shadow)
  expect(last('PostControls')?.record).toBe(edited)
  expect(last('PostControls')?.onShowLess).toBe(mockOnShowLess)
  expect(last('PostControls')?.richText).toBe(last('RichText')?.value)
  expect(last('PostAlerts')?.additionalCauses).toEqual([
    {type: 'reply-hidden', source: {type: 'user', did}, priority: 6},
  ])
  resetTrace()
  for (const [name, prop] of [
    ['PostControls', 'onPressReply'],
    ['PreviewableUserAvatar', 'onBeforePress'],
    ['PostFeedReason', 'onOpenReposter'],
    ['Embed', 'onOpen'],
    ['Link', 'onBeforePress'],
  ])
    expect(call(name, prop)).toBeUndefined()
  expect(mockTrace.map(event => event[0])).toEqual([
    'send',
    'open',
    'send',
    'metric',
    'send',
    'send',
    'metric',
    'send',
    'metric',
    'cache',
    'stash',
  ])
  expect(mockTrace[0]).toEqual([
    'send',
    false,
    {
      item: uri,
      event: 'app.bsky.feed.defs#interactionReply',
      feedContext: 'context',
      reqId: 'request',
    },
  ])
  expect(mockTrace[1]).toMatchObject([
    'open',
    false,
    {
      replyTo: {uri, text: 'edited', author: props.post.author},
      logContext: 'PostReply',
    },
  ])
  expect((mockStash as {post: {post: unknown}}).post.post).toBe(shadow)
  expect(Object.keys(mockStash as object)).toEqual(['feedSourceInfo', 'post'])
  r.unmount()
})

test('deleted feed item stays absent, and show-more restores the inline thread number', () => {
  clear()
  setPostShadow(mockTombstone)
  const deleted = mount(make())
  expect(deleted.toJSON()).toBeNull()
  expect(last('Link')).toBeUndefined()
  deleted.unmount()
  clear()
  const r = mount(
    make(Array.from({length: 28}, (_, i) => `line ${i}`).join('\n')),
  )
  expect(last('RichText')?.numberOfLines).toBe(25)
  expect(last('RichText')?.suffix).toBeUndefined()
  act(() => {
    call('ShowMoreTextButton', 'onPress')
  })
  expect(last('RichText')?.numberOfLines).toBeUndefined()
  expect(isValidElement(last('RichText')?.suffix)).toBe(true)
  r.unmount()
})
