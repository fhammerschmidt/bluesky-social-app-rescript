import {Client} from '@atproto/lex'
import {api} from '@bsky/sdk'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {act, renderHook} from '@testing-library/react-native'

import {type app} from '#/lexicons'
import {createSelectedAwaitFinallyGuard} from '../../../packages/bindings/src/NativeControlNative'
import * as capture from './capture'
import * as geometry from './components/StoryGeometry'
import {getStoryPhotos} from './components/StoryMediaModel'
import * as constants from './const'
import * as icons from './icons'
import * as policy from './useCanSharePostImage'
import {useInstagramStoryAvailable} from './useInstagramStoryAvailable'

const mockCapture = jest.fn(
  (_view: unknown, _options: unknown): Promise<string> =>
    Promise.resolve('/tmp/story.png'),
)
const mockRelease = jest.fn((_uri: string) => {})
const mockAvailability = jest.fn((): Promise<boolean> => Promise.resolve(false))
const mockFeature = jest.fn((_key: string) => true)
let mockNative = true
let mockOpts: ModerationOpts | undefined

jest.mock('react-native-view-shot', () => ({
  captureRef: (view: unknown, options: unknown) => mockCapture(view, options),
  releaseCapture: (uri: string) => mockRelease(uri),
}))
jest.mock('@bsky.app/expo-bluesky-swiss-army', () => ({
  InstagramStory: {isAvailable: () => mockAvailability()},
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    features: {PostImageEnable: 'post_image:enable', enabled: mockFeature},
  }),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockOpts,
}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (icon: unknown) => icon,
}))
jest.mock('#/components/icons/common', () => ({useCommonSVGProps: jest.fn()}))
jest.mock('expo-asset', () => ({
  Asset: {fromModule: (id: unknown) => ({uri: `file:///asset/${String(id)}`})},
}))

// Session initialization installs the app labeler before storybook posts are built.
const priorLabelers = Client.appLabelers
Client.configure({appLabelers: [api.moderation.did]})
const {PERMUTATIONS} = jest.requireActual<
  typeof import('./storybookPermutations')
>('./storybookPermutations')
afterAll(() => Client.configure({appLabelers: [...priorLabelers]}))
const opts: ModerationOpts = {
  userDid: 'did:plc:viewer',
  prefs: {
    adultContentEnabled: false,
    labels: {},
    labelers: Client.appLabelers.map(did => ({did, labels: {}})),
    mutedWords: [],
    hiddenPosts: [],
  },
  labelDefs: {},
}
beforeEach(() => {
  jest.clearAllMocks()
  mockCapture.mockReset()
  mockCapture.mockResolvedValue('/tmp/story.png')
  mockAvailability.mockReset()
  mockAvailability.mockResolvedValue(false)
  mockFeature.mockReset()
  mockFeature.mockReturnValue(true)
  mockNative = true
  mockOpts = opts
})

function policyCases(M: typeof policy) {
  const outcomes = PERMUTATIONS.map(({id, post}) => ({
    id,
    allowed: M.canSharePostImage(post, opts),
    quote: M.getQuotedPostView(post),
    record: M.getQuotedRecord(post),
  }))
  const denied = outcomes.filter(row => row.id.startsWith('moderation-'))
  expect(denied).toHaveLength(4)
  expect(denied.every(row => !row.allowed)).toBe(true)
  expect(outcomes.some(row => row.allowed)).toBe(true)
  const quoted = PERMUTATIONS.find(p => M.getQuotedRecord(p.post))!.post
  const originalRecord = M.getQuotedRecord(quoted)!
  const symbol = Symbol('extra-field')
  const record = {...originalRecord, extra: 'retained', [symbol]: 'symbol'}
  const quotePost = {
    ...quoted,
    embed: {$type: 'app.bsky.embed.record#view', record},
  } as app.bsky.feed.defs.PostView
  expect(M.getQuotedRecord(quotePost)).toBe(record)
  const narrowed = M.getQuotedPostView(quotePost)!
  expect(narrowed).toStrictEqual({
    ...record,
    $type: 'app.bsky.feed.defs#postView',
    record: record.value,
    embed: record.embeds?.[0],
  })
  expect((narrowed as unknown as Record<PropertyKey, unknown>)[symbol]).toBe(
    'symbol',
  )
  expect(narrowed.record).toBe(record.value)
  expect(narrowed.embed).toBe(record.embeds?.[0])
  return outcomes
}
function eligibility(M: typeof policy) {
  const post = PERMUTATIONS.find(x => x.id === 'moderation-logged-out')!.post
  const safe = PERMUTATIONS.find(x => M.canSharePostImage(x.post, opts))!.post
  const hook = renderHook(
    ({post}: {post: app.bsky.feed.defs.PostView}) =>
      M.useCanSharePostImage(post),
    {initialProps: {post: safe}},
  )
  expect(hook.result.current).toBe(true)
  expect(mockFeature).toHaveBeenLastCalledWith('post_image:enable')
  hook.rerender({post})
  expect(hook.result.current).toBe(false)
  mockNative = false
  mockFeature.mockClear()
  hook.rerender({post: safe})
  expect(hook.result.current).toBe(false)
  expect(mockFeature).not.toHaveBeenCalled()
  mockNative = true
  mockOpts = undefined
  hook.rerender({post: safe})
  expect(hook.result.current).toBe(false)
  expect(mockFeature).not.toHaveBeenCalled()
  mockOpts = opts
  mockFeature.mockReturnValue(false)
  hook.rerender({post: safe})
  expect(hook.result.current).toBe(false)
  hook.unmount()
  mockFeature.mockReturnValue(true)
}
async function captureCases(M: typeof capture, web: typeof capture) {
  const ref = {current: null}
  const size = {width: 1080, height: 1920}
  const paths = []
  mockCapture.mockClear()
  mockRelease.mockClear()
  for (const uri of ['/tmp/story.png', 'file:///cache/other.png']) {
    mockCapture.mockResolvedValueOnce(uri)
    paths.push(await M.captureView(ref, size))
    expect(mockCapture.mock.lastCall?.[0]).toBe(ref)
    expect(mockCapture.mock.lastCall?.[1]).toEqual({
      format: 'png',
      result: 'tmpfile',
      width: 1080,
      height: 1920,
      sizeUnit: 'px',
    })
  }
  expect(paths).toEqual(['file:///tmp/story.png', 'file:///cache/other.png'])
  M.releaseCapturedView(paths[0])
  M.releaseCapturedView('/tmp/other.png')
  expect(mockRelease.mock.calls).toEqual([
    ['/tmp/story.png'],
    ['/tmp/other.png'],
  ])
  const reason = new Error('test capture failure')
  mockCapture.mockRejectedValueOnce(reason)
  await expect(M.captureView(ref, size)).rejects.toBe(reason)
  await expect(web.captureView(ref, size)).rejects.toThrow(
    'captureView is native only',
  )
  web.releaseCapturedView(paths[0])
  expect(mockCapture).toHaveBeenCalledTimes(3)
  expect(mockRelease).toHaveBeenCalledTimes(2)
}
async function availability(useAvailable: typeof useInstagramStoryAvailable) {
  mockAvailability.mockClear()
  const first = Promise.withResolvers<boolean>()
  const second = Promise.withResolvers<boolean>()
  const failed = Promise.withResolvers<boolean>()
  mockAvailability
    .mockReturnValueOnce(first.promise)
    .mockReturnValueOnce(second.promise)
    .mockReturnValueOnce(failed.promise)
  const hook = renderHook(
    ({enabled}: {enabled: boolean}) => useAvailable({enabled}),
    {initialProps: {enabled: false}},
  )
  expect(hook.result.current).toBe(false)
  expect(mockAvailability).not.toHaveBeenCalled()
  hook.rerender({enabled: true})
  expect(hook.result.current).toBe(false)
  expect(mockAvailability).toHaveBeenCalledTimes(1)
  hook.rerender({enabled: false})
  await act(async () => {
    first.resolve(true)
    await first.promise
  })
  expect(hook.result.current).toBe(false)
  hook.rerender({enabled: true})
  expect(hook.result.current).toBe(false)
  expect(mockAvailability).toHaveBeenCalledTimes(2)
  await act(async () => {
    second.resolve(true)
    await second.promise
  })
  expect(hook.result.current).toBe(true)
  hook.unmount()
  const failedHook = renderHook(() => useAvailable({enabled: true}))
  await act(async () => {
    failed.reject(new Error('unavailable'))
    await failed.promise.catch(() => {})
  })
  expect(failedHook.result.current).toBe(false)
  expect(mockAvailability).toHaveBeenCalledTimes(3)
  failedHook.unmount()
}
test('real SDK policy covers all actual story permutations and denies moderation cases', () => {
  expect(policyCases(policy)).toHaveLength(63)
  eligibility(policy)
})
test('native and web capture, exact dimensions, failure identity and local release', async () => {
  const web = jest.requireActual<typeof capture>('./capture.web.res.js')
  await captureCases(capture, web)
})
test('Instagram native availability preserves cancellation and remount semantics', async () => {
  await availability(useInstagramStoryAvailable)
})
test('constants and SVG metadata preserve original geometry', () => {
  expect(constants).toEqual({
    FACEBOOK_APP_ID: '1462816708729552',
    STORY_WIDTH: 360,
    STORY_HEIGHT: 640,
    STORY_PIXEL_RATIO: 3,
    IMAGE_WIDTH: 1080,
    IMAGE_HEIGHT: 1920,
  })
  for (const name of [
    'Sun_Stroke2_Corner0_Rounded',
    'Download_Stroke2_Corner2_Rounded',
  ] as const) {
    expect(icons[name].svgPaths).toHaveLength(1)
    expect(icons[name].svgStrokeWidth).toBe(
      name === 'Sun_Stroke2_Corner0_Rounded' ? 2 : 0,
    )
    expect(icons[name].svgViewBox).toBe('0 0 24 24')
  }
})

test('native selected await runs preflight outside the raw catch and always releases the selected action', async () => {
  const trace: unknown[] = []
  const reason = {
    get RE_EXN_ID() {
      throw new Error('must not inspect native reason')
    },
  }
  const run = createSelectedAwaitFinallyGuard(
    (action: 'skip' | 'done' | 'error' | 'before') => {
      trace.push(action)
      if (action === 'skip') return
      if (action === 'before') {
        // oxlint-disable-next-line typescript/only-throw-error -- native raw rejection
        throw reason
      }
      return {
        start: () => {
          trace.push('start')
          if (action === 'error') {
            // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- native raw rejection
            return Promise.reject(reason)
          }
          return Promise.resolve('saved')
        },
        onSuccess: value => {
          trace.push(value)
        },
        onFailure: error => {
          trace.push(error === reason)
        },
        onFinally: () => {
          trace.push('release')
        },
      }
    },
  )
  await run('skip')
  await expect(run('before')).rejects.toBe(reason)
  await run('done')
  await run('error')
  expect(trace).toEqual([
    'skip',
    'before',
    'done',
    'start',
    'saved',
    'release',
    'error',
    'start',
    true,
    'release',
  ])
})

test('story frame geometry preserves the original 9:16 capture proportions', () => {
  expect(geometry.width).toBe(360)
  expect(geometry.height).toBe(640)
  expect(geometry.safeTop).toBe(640 * 0.11)
  expect(geometry.safeSide).toBe(360 * 0.06)
  expect(geometry.safeBottom).toBe(640 * 0.2)
  expect(geometry.safeBottomHeavy).toBe(640 * 0.1)
  expect(geometry.cardWidth).toBe(Math.min(360 * 0.84, 360 - 360 * 0.06 * 2))
  expect(geometry.fillWidthScale).toBe(
    (360 - geometry.safeSide * 2) / geometry.cardWidth,
  )
  expect(geometry.logoWidth).toBe(360 * 0.3)
  expect(geometry.logoHeight).toBe(geometry.logoWidth * (17 / 64))
  expect(geometry.logoGap).toBe(Math.max(geometry.logoHeight * 1.1, 56 / 3))
  expect(geometry.minMediaScale).toBe(0.5)
})

test('story photos use full-size images without losing native enumerable extensions', () => {
  const symbol = Symbol('extension')
  const original = {
    thumb: 'thumbnail',
    fullsize: 'full',
    alt: 'original',
    extra: 7,
    [symbol]: 'retained',
  }
  const photos = getStoryPhotos({
    $type: 'app.bsky.embed.images#view',
    images: [original, original, original, original, original],
  })
  expect(photos).toHaveLength(4)
  expect(photos?.[0]).toEqual({...original, thumb: 'full', alt: ''})
  expect(photos?.[0]).not.toBe(original)
  expect(original.alt).toBe('original')
})
