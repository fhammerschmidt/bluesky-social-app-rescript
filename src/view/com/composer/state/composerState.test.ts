import {RichText} from '@bsky/sdk/richtext'

import {type VideoTelemetry} from '#/lib/media/video/videoTelemetry'
import {type ComposerImage, type InitialImage} from '#/state/ComposerImageState'
import {createPostgateRecord} from '#/state/queries/postgate/PostgatePolicy'
import {
  composerReducer,
  type ComposerState,
  createComposerState,
  type PostAction,
} from './composer'

let mockId = 0
jest.mock('nanoid/non-secure', () => ({
  nanoid: () => 'composer-test-' + ++mockId,
}))
jest.mock('#/state/ComposerImageState', () => ({
  createInitialImages: (uris: InitialImage[] = []) =>
    uris.map(({uri, width, height, altText = ''}) => ({
      alt: altText,
      source: {
        id: 'composer-test-' + ++mockId,
        path: uri,
        width,
        height,
        mime: 'image/jpeg',
      },
    })),
}))
const mockWarn = jest.fn()
jest.mock('#/logger', () => ({
  logger: {warn: (...args: unknown[]) => mockWarn(...args)},
}))
// Use the actual pure threadgate conversion, without importing unrelated query hooks.
jest.mock('#/state/queries/threadgate', () => ({
  threadgateRecordToAllowUISetting: jest.requireActual<
    typeof import('#/state/queries/threadgate/ThreadgatePolicy')
  >('#/state/queries/threadgate/ThreadgatePolicy')
    .threadgateRecordToAllowUISetting,
}))

const image = (id: string): ComposerImage => ({
  alt: '',
  source: {
    id,
    path: 'file://' + id + '.jpg',
    width: 100,
    height: 100,
    mime: 'image/jpeg',
  },
})
const options = {
  initText: undefined,
  initMention: undefined,
  initImageUris: undefined,
  initQuoteUri: undefined,
  initInteractionSettings: undefined,
}
const setup = () => createComposerState(options)
function update(
  state: ComposerState,
  action: PostAction,
  index = state.activePostIndex,
) {
  return composerReducer(state, {
    type: 'update_post',
    postId: state.thread.posts[index].id,
    postAction: action,
  })
}
const telemetry: VideoTelemetry = {
  uploadId: 'video-test',
  engine: 'test',
  picked: jest.fn(),
  compressStarted: jest.fn(),
  probed: jest.fn(),
  compressSkipped: jest.fn(),
  compressCompleted: jest.fn(),
  compressFailed: jest.fn(),
  uploadStarted: jest.fn(),
  uploadCompleted: jest.fn(),
  uploadFailed: jest.fn(),
  processingStarted: jest.fn(),
  processingCompleted: jest.fn(),
  processingFailed: jest.fn(),
  published: jest.fn(),
}
beforeEach(() => {
  mockId = 0
  jest.clearAllMocks()
  jest.useFakeTimers().setSystemTime(new Date('2026-01-02T03:04:05.000Z'))
})
afterEach(() => jest.useRealTimers())

test('initial vs added post preserves exact field presence, focus index and identity', () => {
  const state = setup()
  expect(Object.keys(state)).toEqual([
    'activePostIndex',
    'mutableNeedsFocusActive',
    'isDirty',
    'thread',
  ])
  const first = state.thread.posts[0]
  expect(Object.keys(first)).toEqual([
    'id',
    'richtext',
    'topic',
    'shortenedGraphemeLength',
    'labels',
    'embed',
  ])
  expect(Object.hasOwn(first, 'topic')).toBe(true)
  expect(first.topic).toBeUndefined()
  expect(Object.keys(first.embed)).toEqual(['quote', 'media', 'link'])
  expect(first.embed).toEqual({
    quote: undefined,
    media: undefined,
    link: undefined,
  })
  expect(first.richtext).toBeInstanceOf(RichText)
  const next = composerReducer(state, {type: 'add_post'})
  expect(next.activePostIndex).toBe(1)
  expect(next.mutableNeedsFocusActive).toBe(true)
  expect(next.isDirty).toBe(true)
  expect(next.thread.posts[0]).toBe(first)
  const second = next.thread.posts[1]
  expect(Object.keys(second)).toEqual([
    'id',
    'richtext',
    'shortenedGraphemeLength',
    'labels',
    'embed',
  ])
  expect(Object.hasOwn(second, 'topic')).toBe(false)
  expect(second.richtext).not.toBe(first.richtext)
  expect(composerReducer(next, {type: 'focus_post', postId: 'missing'})).toBe(
    next,
  )
  const missing = composerReducer(next, {
    type: 'update_post',
    postId: 'missing',
    postAction: {type: 'poll_add'},
  })
  expect(missing).not.toBe(next)
  expect(missing.thread.posts).toBe(next.thread.posts)
})

test('open native state, thread, post, media and embed spreads preserve symbol and own fields', () => {
  const original = update(setup(), {
    type: 'embed_add_images',
    images: [image('one'), image('two')],
  })
  const first = original.thread.posts[0]
  const media = first.embed.media
  if (!media || media.type !== 'images') throw new Error('Expected images')
  const symbol = Symbol('extra')
  const extra = {raw: true}
  for (const record of [original, original.thread, first, first.embed, media]) {
    Object.defineProperties(record, {
      [symbol]: {enumerable: true, value: extra},
      unknown: {enumerable: true, value: extra},
      hidden: {enumerable: false, value: true},
    })
  }
  const changed = image('two')
  const result = update(original, {type: 'embed_update_image', image: changed})
  const next = result.thread.posts[0]
  const nextMedia = next.embed.media
  if (!nextMedia || nextMedia.type !== 'images')
    throw new Error('Expected images')
  expect(nextMedia.images[0]).toBe(media.images[0])
  expect(nextMedia.images[1]).toBe(changed)
  expect(next.richtext).toBe(first.richtext)
  for (const record of [result, result.thread, next, next.embed, nextMedia]) {
    expect(Object.getOwnPropertyDescriptor(record, symbol)?.value).toBe(extra)
    expect(Object.getOwnPropertyDescriptor(record, 'unknown')?.value).toBe(
      extra,
    )
    expect(Object.hasOwn(record, 'hidden')).toBe(false)
  }
  expect(result.thread.postgate).toBe(original.thread.postgate)
  expect(result.thread.threadgate).toBe(original.thread.threadgate)
})

test('removing a video or its post aborts exactly the attached controller', () => {
  const controller = new AbortController()
  let state = update(setup(), {
    type: 'embed_add_video',
    asset: {uri: 'file://clip.mp4', width: 320, height: 240, type: 'video'},
    abortController: controller,
    telemetry,
  })
  const only = state.thread.posts[0]
  expect(composerReducer(state, {type: 'remove_post', postId: only.id})).toBe(
    state,
  )
  expect(controller.signal.aborted).toBe(false)
  state = composerReducer(state, {type: 'add_post'})
  const other = state.thread.posts[1]
  const removed = composerReducer(state, {type: 'remove_post', postId: only.id})
  expect(controller.signal.aborted).toBe(true)
  expect(removed.thread.posts).toEqual([other])
  expect(removed.thread.posts[0]).toBe(other)
  expect(removed.activePostIndex).toBe(0)
  const second = new AbortController()
  let next = update(setup(), {
    type: 'embed_add_video',
    asset: {uri: 'file://clip2.mp4', width: 1, height: 1, type: 'video'},
    abortController: second,
    telemetry,
  })
  next = update(next, {type: 'update_labels', labels: ['nudity']})
  next = update(next, {type: 'embed_remove_video'})
  expect(second.signal.aborted).toBe(true)
  expect(next.thread.posts[0].embed.media).toBeUndefined()
  expect(next.thread.posts[0].labels).toEqual([])
})

test('actual SDK compose-intent detection proposes at most one external link and one quote', () => {
  const text =
    'Look https://example.com/article and https://bsky.app/profile/alice.test/post/3abc and https://example.net/other'
  const state = createComposerState({
    ...options,
    initText: text,
    initTopic: {value: 'ReScript'},
  })
  const post = state.thread.posts[0]
  expect(post.richtext.text).toBe(text)
  expect(post.richtext.facets?.length).toBeGreaterThan(0)
  expect(post.embed.link).toEqual({
    type: 'link',
    uri: 'https://example.com/article',
  })
  expect(post.embed.quote).toEqual({
    type: 'link',
    uri: 'https://bsky.app/profile/alice.test/post/3abc',
  })
  expect(post.topic).toEqual({value: 'ReScript'})
  const mention = createComposerState({...options, initMention: 'alice.test'})
  expect(mention.thread.posts[0].richtext.text).toBe('@alice.test ')
  expect(mention.thread.posts[0].richtext.facets?.length).toBeGreaterThan(0)
})

test('restore/mark_saved/clear retain initial records, loaded media and local reference identities', () => {
  const base = setup()
  const posts = base.thread.posts
  const loadedMedia = new Map([['local', 'file://saved.jpg']])
  const originalLocalRefs = new Set(['local'])
  const state = composerReducer(base, {
    type: 'restore_from_draft',
    draftId: 'draft1',
    posts,
    threadgateAllow: [],
    postgateEmbeddingRules: [],
    loadedMedia,
    originalLocalRefs,
  })
  expect(Object.keys(state)).toEqual([
    'activePostIndex',
    'mutableNeedsFocusActive',
    'draftId',
    'isDirty',
    'loadedMediaMap',
    'originalLocalRefs',
    'thread',
  ])
  expect(state.thread.posts).toBe(posts)
  expect(state.loadedMediaMap).toBe(loadedMedia)
  expect(state.originalLocalRefs).toBe(originalLocalRefs)
  expect(state.thread.threadgate).toEqual([{type: 'nobody'}])
  expect(state.thread.postgate).toEqual(
    createPostgateRecord({post: '', embeddingRules: []}),
  )
  const saved = composerReducer(state, {type: 'mark_saved', draftId: 'draft2'})
  expect(saved.draftId).toBe('draft2')
  expect(saved.thread).toBe(state.thread)
  const cleared = composerReducer(saved, {
    type: 'clear',
    initInteractionSettings: undefined,
  })
  expect(cleared.thread.threadgate).toEqual([{type: 'everybody'}])
  expect(Object.hasOwn(cleared, 'draftId')).toBe(false)
  expect(Object.hasOwn(cleared, 'loadedMediaMap')).toBe(false)
  expect(cleared.thread.posts).toHaveLength(1)
  expect(cleared.thread.posts[0].richtext.text).toBe('')
})
