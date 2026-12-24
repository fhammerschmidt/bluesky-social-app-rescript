import {type app} from '#/lexicons'
import {parseEmbed, parseEmbedRecordView} from './post'

const asEmbed = (value: unknown) =>
  value as app.bsky.feed.defs.PostView['embed']
const asRecordView = (value: unknown) => value as app.bsky.embed.record.View

test('ordered schema guard reads and raw identity, including unknown fields', () => {
  const marker = Symbol('raw marker')
  const reads: string[] = []
  const view = {
    get $type() {
      reads.push('type')
      return 'app.bsky.embed.video#view'
    },
    [marker]: 7,
  }
  expect(parseEmbed(asEmbed(view))).toEqual({type: 'video', view})
  const parsed = parseEmbed(asEmbed(view))
  expect(parsed.view).toBe(view)
  // Each parse reaches the fourth schema after failing three preceding guards.
  // Ignore any assertion-framework reads of the raw object itself.
  reads.length = 0
  parseEmbed(asEmbed(view))
  expect(reads).toEqual(['type', 'type', 'type', 'type'])
})

test('record-with-media keeps raw record and media objects and exact keys', () => {
  const record = {$type: 'app.bsky.embed.record#viewRecord', arbitrary: 1}
  const media = {$type: 'app.bsky.embed.images#view', images: []}
  const envelope = {$type: 'app.bsky.embed.record#view', record}
  const parsed = parseEmbed(
    asEmbed({
      $type: 'app.bsky.embed.recordWithMedia#view',
      record: envelope,
      media,
    }),
  )
  expect(parsed.type).toBe('post_with_media')
  if (parsed.type !== 'post_with_media') throw new Error('expected wrapper')
  expect(parsed.view.type).toBe('post')
  expect(parsed.view.view).toBe(record)
  expect(parsed.media.view).toBe(media)
  expect(Object.keys(parsed)).toEqual(['type', 'view', 'media'])
  expect(parseEmbedRecordView(asRecordView(envelope)).view).toBe(record)
})

test('null and missing tags stay unknown while a throwing tag remains a raw throw', () => {
  for (const value of [undefined, null, false, 0, 'test', {}, []]) {
    expect(parseEmbed(asEmbed(value))).toEqual({type: 'unknown', view: null})
  }
  const reason = new Error('tag getter')
  const value = {
    get $type() {
      throw reason
    },
  }
  expect(() => parseEmbed(asEmbed(value))).toThrow(reason)
})
