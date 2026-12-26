import {
  createThreadgateRecord,
  mergeThreadgateRecords,
  threadgateAllowUISettingToAllowRecordValue,
  threadgateRecordToAllowUISetting,
} from './ThreadgatePolicy'

const post = 'at://did:plc:a/app.bsky.feed.post/anchor'
const listA = 'at://did:plc:a/app.bsky.graph.list/one'
const listB = 'at://did:plc:a/app.bsky.graph.list/two'

it('distinguishes unrestricted replies, disabled replies and precedence', () => {
  expect(
    threadgateRecordToAllowUISetting(createThreadgateRecord({post})),
  ).toEqual([{type: 'everybody'}])
  expect(
    threadgateRecordToAllowUISetting(createThreadgateRecord({post, allow: []})),
  ).toEqual([{type: 'nobody'}])
  expect(
    threadgateAllowUISettingToAllowRecordValue([
      {type: 'everybody'},
      {type: 'nobody'},
    ]),
  ).toBeUndefined()
  expect(
    threadgateAllowUISettingToAllowRecordValue([
      {type: 'mention'},
      {type: 'nobody'},
    ]),
  ).toEqual([])
  expect(
    threadgateAllowUISettingToAllowRecordValue([
      {type: 'mention'},
      {type: 'following'},
      {type: 'followers'},
      {type: 'list', list: listA},
    ]),
  ).toEqual([
    {$type: 'app.bsky.feed.threadgate#mentionRule'},
    {$type: 'app.bsky.feed.threadgate#followingRule'},
    {$type: 'app.bsky.feed.threadgate#followerRule'},
    {$type: 'app.bsky.feed.threadgate#listRule', list: listA},
  ])
})

it('preserves the first rule of each type and hidden-reply order when merging', () => {
  const prev = createThreadgateRecord({
    post,
    allow: [{$type: 'app.bsky.feed.threadgate#listRule', list: listA}],
    hiddenReplies: [post],
  })
  const merged = mergeThreadgateRecords(prev, {
    allow: [
      {$type: 'app.bsky.feed.threadgate#listRule', list: listB},
      {$type: 'app.bsky.feed.threadgate#mentionRule'},
    ],
    hiddenReplies: [post, listA],
  })
  expect(merged.allow?.[0]).toBe(prev.allow?.[0])
  expect(merged.allow).toHaveLength(2)
  expect(merged.hiddenReplies).toEqual([post, listA])
})
