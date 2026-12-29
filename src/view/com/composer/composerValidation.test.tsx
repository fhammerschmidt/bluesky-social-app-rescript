import {type PropsWithChildren} from 'react'
import {type UriString} from '@atproto/lex'
import {RichText} from '@bsky/sdk/richtext'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderHook} from '@testing-library/react-native'

import {MAX_DRAFT_GRAPHEME_LENGTH, MAX_GRAPHEME_LENGTH} from '#/lib/constants'
import {type VideoTelemetry} from '#/lib/media/video/videoTelemetry'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type ComposerImage} from '#/state/ComposerImageState'
import {createPostgateRecord} from '#/state/queries/postgate/PostgatePolicy'
import {type Gif} from '#/features/gifPicker/types'
import {createPollDraft} from '#/features/polls/pollState'
import * as Validation from './ComposerValidation'
import {
  type EmbedDraft,
  type PostDraft,
  type ThreadDraft,
} from './state/composer'
import {createVideoState, videoReducer} from './state/ComposerVideoState'

jest.mock('#/alf', () => ({useTheme: jest.fn()}))
jest.mock('#/lib/appState', () => ({useAppState: jest.fn()}))
jest.mock('react-native-reanimated', () => ({scrollTo: jest.fn()}))
jest.mock('react-native-worklets', () => ({}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: jest.fn(),
}))
jest.mock('#/state/ComposerImageState', () => ({}))
jest.mock('#/logger', () => ({logger: {warn: jest.fn(), error: jest.fn()}}))
jest.mock('#/state/queries/threadgate', () => ({
  createThreadgateRecord: jest.fn(),
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrapper({children}: PropsWithChildren) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
const post = (text = '', extra: Partial<PostDraft> = {}): PostDraft => ({
  id: 'p',
  richtext: new RichText({text}),
  shortenedGraphemeLength: text.length,
  labels: [],
  embed: {quote: undefined, media: undefined, link: undefined},
  ...extra,
})
const thread = (posts: PostDraft[]): ThreadDraft => ({
  posts,
  postgate: createPostgateRecord({post: '', embeddingRules: []}),
  threadgate: [],
})
const image: ComposerImage = {
  alt: 'photo',
  source: {
    id: '1',
    path: 'file://photo.jpg',
    width: 10,
    height: 20,
    mime: 'image/jpeg',
  },
}
const fmt = {
  url: 'https://example.com/gif',
  dims: [20, 20] as [number, number],
  duration: 1,
  size: 20,
}
const gif: Gif = {
  created: 1,
  hasaudio: false,
  id: 'gif1',
  media_formats: {gif: fmt, tinygif: fmt, preview: fmt},
  tags: [],
  title: '',
  content_description: '',
  itemurl: 'https://example.com/gif',
  hascaption: false,
  flags: '',
  url: fmt.url,
}
const telemetry: VideoTelemetry = {
  uploadId: 'video',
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
const makeVideo = () =>
  createVideoState(
    {uri: 'file://video.mp4', width: 10, height: 20, type: 'video'},
    new AbortController(),
    telemetry,
  )
const mediaPost = (media: NonNullable<EmbedDraft['media']>, id = 'p') =>
  post('', {id, embed: {...post().embed, media}})
const flags = {
  missingAltError: undefined,
  hasUnavailableChatInvite: false,
  hasPollEnded: false,
}
const link = {type: 'link' as const, uri: 'https://example.com' as UriString}

beforeEach(() => {
  i18n.activate('en')
})

test('draft capacity, localized warnings and memoized validation preserve exact boundary', () => {
  const dispatch = jest.fn((_error: string) => {})
  const atLimit = post('a'.repeat(MAX_DRAFT_GRAPHEME_LENGTH))
  const overLimit = post('a'.repeat(MAX_DRAFT_GRAPHEME_LENGTH + 1))
  expect(Validation.allPostsWithinLimit([post(''), atLimit])).toBe(true)
  expect(Validation.allPostsWithinLimit([overLimit])).toBe(false)
  const {result, rerender} = renderHook(
    ({posts}: {posts: PostDraft[]}) =>
      Validation.useValidateDraftTextOrError(posts, dispatch),
    {wrapper, initialProps: {posts: [atLimit]}},
  )
  expect(result.current()).toBe(true)
  expect(dispatch).not.toHaveBeenCalled()
  rerender({posts: [overLimit]})
  expect(result.current()).toBe(false)
  expect(dispatch).toHaveBeenLastCalledWith(
    'One or more posts are too long to save as a draft. The maximum number of characters is 1,000 characters.',
  )
  act(() => i18n.activate('de'))
  expect(result.current()).toBe(false)
})

test('blank poll makes a publication nonempty but is not worth saving as a draft', () => {
  const blank = createPollDraft()
  const poll = {
    ...blank,
    options: blank.options.map((option, i) => ({
      ...option,
      text: i === 0 ? 'yes' : '',
    })),
  }
  expect(Validation.isComposerEmpty([post()])).toBe(true)
  expect(Validation.isComposerEmpty([post('\u00a0\n')])).toBe(true)
  expect(Validation.isComposerEmpty([post(), post()])).toBe(false)
  expect(Validation.hasPoll([post('', {poll: blank})])).toBe(true)
  expect(Validation.isComposerEmpty([post('', {poll: blank})])).toBe(true)
  expect(Validation.isComposerEmpty([post('', {poll})])).toBe(false)
  expect(
    Validation.isComposerEmpty([post('', {embed: {...post().embed, link}})]),
  ).toBe(false)
})

test('filtering preserves thread identity when untouched and native open spread when filtered', () => {
  const nonempty = post('hello')
  const complete = thread([nonempty])
  expect(Validation.getFilteredThread(complete)).toEqual({
    type: 'none',
    filteredThread: complete,
  })
  expect(Validation.getFilteredThread(complete).filteredThread).toBe(complete)
  const symbol = Symbol('extra')
  const extra = {sentinel: 1}
  const source = Object.assign(
    thread([post(), nonempty, post()]),
    {extra},
    {[symbol]: extra},
  )
  const filtered = Validation.getFilteredThread(source)
  expect(filtered.type).toBe('non-trailing')
  expect(filtered.filteredThread.posts).toEqual([nonempty])
  expect(filtered.filteredThread.posts[0]).toBe(nonempty)
  expect(filtered.filteredThread.postgate).toBe(source.postgate)
  expect(filtered.filteredThread.threadgate).toBe(source.threadgate)
  expect(Reflect.get(filtered.filteredThread, symbol)).toBe(extra)
  expect(Reflect.get(filtered.filteredThread, 'extra')).toBe(extra)
  expect(Validation.getFilteredThread(thread([nonempty, post()])).type).toBe(
    'trailing-only',
  )
  expect(Validation.getFilteredThread(thread([post(), post()])).type).toBe(
    'trailing-only',
  )
})

test('publication blocks only the specified nonempty limits, polls, and error video', () => {
  const valid = thread([post('a'.repeat(MAX_GRAPHEME_LENGTH)), post()])
  expect(Validation.canPost(valid, flags)).toBe(true)
  expect(Validation.canPost(thread([post()]), flags)).toBe(false)
  expect(
    Validation.canPost(
      thread([post('a'.repeat(MAX_GRAPHEME_LENGTH + 1))]),
      flags,
    ),
  ).toBe(false)
  expect(
    Validation.canPost(valid, {...flags, missingAltError: 'alt required'}),
  ).toBe(false)
  expect(
    Validation.canPost(valid, {...flags, hasUnavailableChatInvite: true}),
  ).toBe(false)
  expect(Validation.canPost(valid, {...flags, hasPollEnded: true})).toBe(false)
  const blank = createPollDraft()
  expect(
    Validation.canPost(thread([post('question', {poll: blank})]), flags),
  ).toBe(false)
  const poll = {
    ...blank,
    options: blank.options.map((option, i) => ({
      ...option,
      text: String(i + 1),
    })),
  }
  expect(Validation.canPost(thread([post('', {poll})]), flags)).toBe(true)
  const video = makeVideo()
  const bad = videoReducer(video, {
    type: 'to_error',
    error: 'failure',
    signal: video.abortController.signal,
  })
  expect(
    Validation.canPost(thread([mediaPost({type: 'video', video: bad})]), flags),
  ).toBe(false)
  expect(
    Validation.canPost(thread([mediaPost({type: 'video', video})]), flags),
  ).toBe(true)
  const error = Validation.firstErroredVideo([
    mediaPost({type: 'video', video}),
    mediaPost({type: 'video', video: bad}, 'first'),
    mediaPost({type: 'video', video: bad}, 'second'),
  ])
  expect(error?.postId).toBe('first')
  expect(error?.video).toBe(bad)
  expect(Validation.firstErroredVideo([post()])).toBeUndefined()
})

test('alt validation picks first offending media and excludes already failed video states', () => {
  const video = makeVideo()
  const bad = videoReducer(video, {
    type: 'to_error',
    error: 'failure',
    signal: video.abortController.signal,
  })
  const missingImage = mediaPost({
    type: 'gallery',
    images: [image, {...image, alt: ''}],
  })
  const missingGif = mediaPost({type: 'gif', gif, alt: ''})
  const missingVideo = mediaPost({type: 'video', video})
  const failedVideo = mediaPost({type: 'video', video: bad})
  const {result, rerender} = renderHook(
    ({posts, enabled}: {posts: PostDraft[]; enabled: boolean}) =>
      Validation.useMissingAltError(thread(posts), enabled),
    {
      wrapper,
      initialProps: {
        posts: [missingImage, missingGif, missingVideo],
        enabled: true,
      },
    },
  )
  expect(result.current).toBe('One or more images is missing alt text.')
  rerender({posts: [missingGif, missingImage], enabled: true})
  expect(result.current).toBe('One or more GIFs is missing alt text.')
  rerender({posts: [failedVideo, missingVideo], enabled: true})
  expect(result.current).toBe('One or more videos is missing alt text.')
  rerender({
    posts: [
      failedVideo,
      mediaPost({type: 'images', images: [{...image, alt: ' '}]}),
    ],
    enabled: true,
  })
  expect(result.current).toBeUndefined()
  rerender({posts: [missingImage], enabled: false})
  expect(result.current).toBeUndefined()
})

test('link URI collection retains duplicate source order without scanning quote or media', () => {
  const one = post('', {embed: {...post().embed, link}})
  expect(
    Validation.linkUris([
      one,
      post('', {embed: {...post().embed, quote: link}}),
      one,
    ]),
  ).toEqual([link.uri, link.uri])
})
