import {createElement} from 'react'
import {type StyleProp, StyleSheet, type ViewStyle} from 'react-native'
import {act} from '@testing-library/react-native'

import {
  call,
  clear,
  last,
  mockAccount,
  mockCaptures,
  mockMeasured,
  mockNode,
  mockTombstone,
  mockTrace,
  outerBeforePress,
  renderWithHost,
  resetTrace,
  setModerationOpts,
  setPostShadow,
} from '../__fixtures__/postPresentationMocks'

jest.unmock('multiformats/cid')

const {Post, POST_AVATAR_INSET} =
  require('../PostCard') as typeof import('../PostCard')
const uri = `at://${mockAccount.did}/app.bsky.feed.post/a`
const parentDid = 'did:plc:zzzzzzzzzzzzzzzzzzzzzzzz'
const cid = 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
const make = (text = 'hello') => {
  const record = {
    $type: 'app.bsky.feed.post',
    text,
    createdAt: '2026-01-01T00:00:00.000Z',
    langs: ['en'],
    topic: {value: 'topic'},
    reply: {
      root: {uri, cid},
      parent: {uri: `at://${parentDid}/app.bsky.feed.post/parent`, cid},
    },
  }
  const post = {
    $type: 'app.bsky.feed.defs#postView',
    uri,
    cid,
    author: {
      did: mockAccount.did,
      handle: 'a.test',
      associated: {labeler: true},
    },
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
  return {
    post,
    showReplyLine: true,
    hideTopBorder: false,
    hideTopic: false,
    style: {paddingLeft: 2},
    onBeforePress: outerBeforePress,
  }
}
const mount = (props: ReturnType<typeof make>) =>
  renderWithHost(
    createElement(Post, props as unknown as React.ComponentProps<typeof Post>),
  )

test('standalone post keeps real reply target, topic, optimistic record and action order', () => {
  clear()
  const props = make()
  const edited = {...props.post.record, text: 'edited'}
  const shadow = {...props.post, record: edited}
  setPostShadow(shadow, edited)
  const r = mount({...props, hideTopic: true})
  expect(POST_AVATAR_INSET).toBe(18)
  expect(last('PostControls')?.post).toBe(shadow)
  expect(last('PostControls')?.record).toBe(edited)
  expect(last('RichText')?.value).toBe(last('PostControls')?.richText)
  expect(last('PostRepliedTo')?.parentAuthor).toBe(parentDid)
  expect(last('PostMeta')?.topic).toBeUndefined()
  resetTrace()
  expect(call('PostControls', 'onPressReply')).toBeUndefined()
  expect(call('Link', 'onBeforePress')).toBeUndefined()
  expect(mockTrace.map(event => event[0])).toEqual([
    'open',
    'cache',
    'outer-before',
  ])
  expect(mockTrace[0]).toMatchObject([
    'open',
    false,
    {
      replyTo: {uri, text: 'edited', author: props.post.author},
      logContext: 'PostReply',
    },
  ])
  r.unmount()
})

test('standalone link preserves the real gallery host and hover-stable post children', () => {
  clear()
  const r = mount(make())
  const link = last('Link')!
  expect(link).not.toHaveProperty('noFeedback')
  expect(link).not.toHaveProperty('dataSet')
  expect(StyleSheet.flatten(link.style as StyleProp<ViewStyle>)).toMatchObject({
    overflow: 'hidden',
  })
  expect(Boolean((mockMeasured as {current: unknown}).current)).toBe(true)
  ;(link.ref as (value: unknown) => unknown)(mockNode)
  expect((mockMeasured as {current: unknown}).current === mockNode).toBe(true)
  act(() => {
    call('Link', 'onPointerEnter')
  })
  expect(last('SubtleHover')?.hover).toBe(true)
  act(() => {
    call('Link', 'onPointerLeave')
  })
  for (const name of [
    'PostControls',
    'RichText',
    'PostMeta',
    'PostAlerts',
    'Embed',
  ])
    expect(mockCaptures[name]).toHaveLength(1)
  expect(last('Link')?.onPointerEnter).toBe(link.onPointerEnter)
  expect(last('Link')?.onPointerLeave).toBe(link.onPointerLeave)
  expect(last('Link')?.ref).toBe(link.ref)
  r.unmount()
  expect((mockMeasured as {current: unknown}).current).toBeNull()
})

test('invalid, deleted and missing-moderation posts are absent; empty content and show-more retain behavior', () => {
  clear()
  setPostShadow(mockTombstone)
  let r = mount(make())
  expect(r.toJSON()).toBeNull()
  r.unmount()
  clear()
  setModerationOpts(undefined)
  r = mount(make())
  expect(r.toJSON()).toBeNull()
  r.unmount()
  clear()
  const props = make()
  ;(props.post as {record: unknown}).record = {bad: true}
  r = mount(props)
  expect(r.toJSON()).toBeNull()
  r.unmount()
  clear()
  r = mount(make(''))
  expect(last('RichText')).toBeUndefined()
  expect(last('TranslatedPost')).toBeDefined()
  r.unmount()
  clear()
  r = mount(make(Array.from({length: 28}, (_, i) => `line ${i}`).join('\n')))
  expect(last('RichText')?.numberOfLines).toBe(25)
  act(() => {
    call('ShowMoreTextButton', 'onPress')
  })
  expect(last('RichText')?.numberOfLines).toBeUndefined()
  r.unmount()
})
