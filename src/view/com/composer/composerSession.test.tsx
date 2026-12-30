import {type ImagePickerAsset} from 'expo-image-picker'
import {RichText} from '@bsky/sdk/richtext'
import {act, renderHook} from '@testing-library/react-native'

import {type ComposerOpts} from '#/state/shell/ShellComposerState'
import {type AnalyticsContextType} from '#/analytics'
import * as Session from './ComposerSession'
import {type DraftSummary} from './drafts/DraftTypes'
import {type RestoredVideo} from './drafts/state/DraftRestore'
import {type ComposerAction, type PostDraft} from './state/composer'

const mockLoad = jest.fn()
const mockRefs = jest.fn()
const mockPosts = jest.fn()
const mockDebug = jest.fn()
jest.mock('./drafts/state/DraftLoadMedia', () => ({
  loadDraftMedia: (draft: unknown) => mockLoad(draft),
}))
jest.mock('./drafts/state/DraftDisplay', () => ({
  extractLocalRefs: (draft: unknown) => mockRefs(draft),
}))
jest.mock('./drafts/state/DraftRestore', () => ({
  draftToComposerPosts: (draft: unknown, media: unknown) =>
    mockPosts(draft, media),
}))
jest.mock('#/logger', () => ({
  logger: {debug: (...args: unknown[]) => mockDebug(...args)},
}))
jest.mock('#/alf', () => ({useTheme: jest.fn()}))
jest.mock('#/env', () => ({}))
jest.mock('#/lib/appState', () => ({useAppState: jest.fn()}))
jest.mock('react-native-reanimated', () => ({scrollTo: jest.fn()}))
jest.mock('react-native-worklets', () => ({}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: jest.fn(),
}))
const post = (id: string, text = ''): PostDraft => ({
  id,
  richtext: new RichText({text}),
  shortenedGraphemeLength: text.length,
  labels: [],
  embed: {quote: undefined, media: undefined, link: undefined},
})
function deferred<T>() {
  let resolve!: (v: T) => void
  let reject!: (reason: unknown) => void
  const promise = new Promise<T>((res, rej) => {
    resolve = res
    reject = rej
  })
  return {promise, resolve, reject}
}
beforeEach(() => jest.clearAllMocks())
afterEach(() => jest.restoreAllMocks())

test('draft load waits for media then posts, preserves references and starts background video restore in map order', async () => {
  const trace: string[] = []
  const rawDraft = {
    threadgateAllow: ['allow'],
    postgateEmbeddingRules: ['rule'],
  }
  const display = [
    {text: '  ', images: []},
    {text: 'hello', images: [{}], video: {}, gif: {}},
  ]
  const summary = {
    id: 'draft1',
    createdAt: '2020-01-01T00:00:00Z',
    draft: rawDraft,
    posts: display,
  } as unknown as DraftSummary
  const media = new Map([['local', 'file']])
  const refs = new Set(['local', 'other'])
  const loaded = deferred<{loadedMedia: Map<string, string>}>()
  const converted = deferred<{
    posts: PostDraft[]
    restoredVideos: Map<number, RestoredVideo>
  }>()
  const posts = [post('a'), post('b')]
  const videoA = {uri: 'a'} as RestoredVideo
  const videoB = {uri: 'b'} as RestoredVideo
  const restoredVideos = new Map([
    [1, videoB],
    [0, videoA],
  ])
  const restore = jest.fn((_id: string, _video: RestoredVideo) => {
    trace.push('restore')
    return new Promise<void>(() => {})
  })
  const dispatch = jest.fn((_a: ComposerAction) => trace.push('dispatch'))
  const setCreated = jest.fn((_date: string) => trace.push('created'))
  const metric = jest.fn(() => trace.push('metric'))
  const ax = {metric} as unknown as AnalyticsContextType
  mockDebug.mockImplementation((message: string) => trace.push(message))
  mockLoad.mockImplementation((draft: unknown) => {
    expect(draft).toBe(rawDraft)
    trace.push('load')
    return loaded.promise
  })
  mockRefs.mockImplementation((draft: unknown) => {
    expect(draft).toBe(rawDraft)
    trace.push('refs')
    return refs
  })
  mockPosts.mockImplementation((draft: unknown, actual: unknown) => {
    expect(draft).toBe(rawDraft)
    expect(actual).toBe(media)
    trace.push('convert')
    return converted.promise
  })
  jest.spyOn(Date, 'now').mockReturnValue(1700000000000)
  const {result} = renderHook(() =>
    Session.useLoadDraft(dispatch, restore, ax, setCreated),
  )
  const completion = result.current(summary)
  expect(trace).toEqual(['loading draft for editing', 'load'])
  loaded.resolve({loadedMedia: media})
  await Promise.resolve()
  expect(trace).toEqual([
    'loading draft for editing',
    'load',
    'refs',
    'draft loaded',
    'convert',
  ])
  converted.resolve({posts, restoredVideos})
  expect(await completion).toBeUndefined()
  expect(trace).toEqual([
    'loading draft for editing',
    'load',
    'refs',
    'draft loaded',
    'convert',
    'dispatch',
    'created',
    'metric',
    'restore',
    'restore',
  ])
  const action = dispatch.mock.calls[0][0]
  expect(action.type).toBe('restore_from_draft')
  if (action.type !== 'restore_from_draft') throw Error('wrong action')
  expect(action.posts).toBe(posts)
  expect(action.loadedMedia).toBe(media)
  expect(action.originalLocalRefs).toBe(refs)
  expect(action.threadgateAllow).toBe(rawDraft.threadgateAllow)
  expect(action.postgateEmbeddingRules).toBe(rawDraft.postgateEmbeddingRules)
  expect(mockDebug).toHaveBeenLastCalledWith('draft loaded', {
    draftId: 'draft1',
    loadedMediaCount: 1,
    originalLocalRefCount: 2,
  })
  expect(metric).toHaveBeenCalledWith('draft:load', {
    draftAgeMs: 1700000000000 - Date.parse(summary.createdAt),
    hasText: true,
    hasImages: true,
    hasVideo: true,
    hasGif: true,
    postCount: 2,
  })
  expect(restore.mock.calls).toEqual([
    ['b', videoB],
    ['a', videoA],
  ])
  expect(setCreated).toHaveBeenCalledWith(summary.createdAt)
})

test('draft load propagates raw synchronous throws and rejected promise identity without downstream effects', async () => {
  const bad = {
    get RE_EXN_ID() {
      throw new Error('must not inspect')
    },
  }
  const summary = {id: 'draft'} as DraftSummary
  const dispatch = jest.fn()
  const restore = jest.fn()
  const metric = jest.fn()
  const setCreated = jest.fn()
  const {result} = renderHook(() =>
    Session.useLoadDraft(
      dispatch,
      restore,
      {metric} as unknown as AnalyticsContextType,
      setCreated,
    ),
  )
  mockLoad.mockImplementationOnce(() => {
    // Deliberately test arbitrary JS thrown values, not only Error instances.
    // oxlint-disable-next-line typescript/only-throw-error
    throw bad
  })
  await expect(result.current(summary)).rejects.toBe(bad)
  mockLoad.mockRejectedValueOnce(bad)
  await expect(result.current(summary)).rejects.toBe(bad)
  expect(mockRefs).not.toHaveBeenCalled()
  expect(dispatch).not.toHaveBeenCalled()
  expect(restore).not.toHaveBeenCalled()
  expect(setCreated).not.toHaveBeenCalled()
  expect(metric).not.toHaveBeenCalled()
})

test('init and open effects run once, stable post publish callback observes latest render', () => {
  const asset = {uri: 'file', width: 1, height: 2}
  const select = jest.fn((_postId: string, _asset: ImagePickerAsset) =>
    Promise.resolve(),
  )
  const metric = jest.fn()
  const ax = {metric} as unknown as AnalyticsContextType
  const first = jest.fn(() => Promise.resolve())
  const next = jest.fn(() => Promise.resolve())
  const {result, rerender} = renderHook(
    ({
      video,
      publish,
      context,
    }: {
      video: ComposerOpts['videoUri']
      publish: () => Promise<void>
      context: ComposerOpts['logContext']
    }) => {
      Session.useInitVideo(video, 'post1', select)
      Session.useComposerOpen(ax, context, undefined, undefined, 'at://quote')
      return Session.usePostPublish(publish)
    },
    {initialProps: {video: asset, publish: first, context: undefined}},
  )
  expect(select).toHaveBeenCalledWith('post1', asset)
  expect(metric).toHaveBeenCalledWith('composer:open', {
    logContext: 'Other',
    isReply: false,
    hasQuote: true,
    hasDraft: false,
  })
  const callback = result.current
  rerender({
    video: {uri: 'other', width: 3, height: 4},
    publish: next,
    context: 'Fab',
  })
  expect(result.current).toBe(callback)
  expect(select).toHaveBeenCalledTimes(1)
  expect(metric).toHaveBeenCalledTimes(1)
  act(() => expect(callback()).toBeUndefined())
  expect(next).toHaveBeenCalledTimes(1)
  expect(first).not.toHaveBeenCalled()
  const ref = {current: false}
  Session.confirmSkipEmpty(ref, next)()
  expect(ref.current).toBe(true)
  expect(next).toHaveBeenCalledTimes(2)
})

test('publish-on-upload waits for every video and errors cancel before publishing', () => {
  const trace: string[] = []
  const publish = jest.fn(() => {
    trace.push('publish')
    return Promise.resolve()
  })
  const setPublish = jest.fn((_value: boolean) => trace.push('cancel'))
  function video(status: string): PostDraft {
    const p = post('v')
    p.embed.media = {
      type: 'video',
      video: {status},
    } as PostDraft['embed']['media']
    return p
  }
  const {rerender} = renderHook(
    ({posts, enabled}: {posts: PostDraft[]; enabled: boolean}) =>
      Session.usePublishOnUpload(posts, publish, enabled, setPublish),
    {initialProps: {posts: [video('uploading')], enabled: true}},
  )
  expect(trace).toEqual([])
  rerender({posts: [video('done'), video('error')], enabled: true})
  expect(trace).toEqual(['cancel'])
  expect(publish).not.toHaveBeenCalled()
  trace.length = 0
  rerender({posts: [video('done'), video('processing')], enabled: true})
  expect(trace).toEqual([])
  rerender({posts: [video('done'), post('empty')], enabled: true})
  expect(trace).toEqual(['cancel', 'publish'])
  expect(setPublish.mock.calls).toEqual([[false], [false]])
  trace.length = 0
  rerender({posts: [video('done')], enabled: false})
  expect(trace).toEqual([])
})
