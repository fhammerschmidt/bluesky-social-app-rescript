import {type ImagePickerAsset} from 'expo-image-picker'
import {type Client} from '@atproto/lex'
import {setupI18n} from '@lingui/core'

import {VIDEO_MAX_DURATION_MS} from '#/lib/constants'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type AnalyticsContextType} from '#/analytics'
import * as Prep from './ComposerVideoPreparation'
import {type RestoredVideo} from './drafts/state/DraftRestore'
import {type ComposerAction} from './state/composer'

let mockNative = true
let mockWeb = false
type ProcessArgs = Parameters<typeof import('./state/video').processVideo>
const mockProcess = jest.fn(
  (..._args: ProcessArgs) => new Promise<void>(() => {}),
)
const mockSpan = {end: jest.fn(), setAttribute: jest.fn()}
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/logger/sentry/SentryRuntime', () => ({
  Sentry: {
    startInactiveSpan: () => mockSpan,
    withActiveSpan: (_span: unknown, callback: () => unknown) => callback(),
  },
}))
jest.mock('nanoid/non-secure', () => ({nanoid: () => 'upload-id'}))
jest.mock('./state/video', () => ({
  processVideo: (...args: ProcessArgs) => mockProcess(...args),
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const asset = (duration?: number, mimeType?: string): ImagePickerAsset => ({
  uri: 'file://video',
  width: 100,
  height: 200,
  duration,
  mimeType,
  fileSize: 123,
})
const client = {} as Client
const dispatchUrl = 'https://example.test'
beforeEach(() => {
  jest.clearAllMocks()
  mockNative = true
  mockWeb = false
  i18n.activate('en')
  mockProcess.mockImplementation(() => new Promise<void>(() => {}))
})

test('metadata probe skips GIFs, existing durations and web; merge is native open spread with exact getter order', () => {
  for (const duration of [undefined, null, 0, 1, NaN]) {
    for (const mime of [undefined, 'video/mp4', 'image/gif']) {
      const value = {...asset(undefined, mime), duration} as ImagePickerAsset
      expect(Prep.needsProbe(value)).toBe(
        duration == null && mime !== 'image/gif',
      )
      mockNative = false
      expect(Prep.needsProbe(value)).toBe(false)
      mockNative = true
    }
  }
  const trace: string[] = []
  const symbol = Symbol('extra')
  const nativeFile = {name: 'file'}
  const original = {
    uri: 'file://original',
    get mimeType() {
      trace.push('asset.mime')
      return 'video/mp4'
    },
    get width() {
      trace.push('asset.width')
      return 100
    },
    get height() {
      trace.push('asset.height')
      return 200
    },
    get duration() {
      trace.push('asset.duration')
      return 1
    },
    [symbol]: nativeFile,
  }
  const probed = {
    get mimeType() {
      trace.push('probe.mime')
      return undefined
    },
    get width() {
      trace.push('probe.width')
      return 320
    },
    get height() {
      trace.push('probe.height')
      return null
    },
    get duration() {
      trace.push('probe.duration')
      return 500
    },
  }
  const result = Prep.mergeProbe(
    original,
    probed as unknown as ImagePickerAsset,
  )
  // The app's Babel object-spread transform evaluates override expressions
  // before copying the source. Both implementations retain the same transform.
  expect(trace).toEqual([
    'probe.mime',
    'asset.mime',
    'probe.width',
    'probe.height',
    'asset.height',
    'probe.duration',
    'asset.mime',
    'asset.width',
    'asset.height',
    'asset.duration',
  ])
  expect(result).toEqual({
    uri: 'file://original',
    mimeType: 'video/mp4',
    width: 320,
    height: 200,
    duration: 500,
    [symbol]: nativeFile,
  })
  expect((result as unknown as {[symbol]: unknown})[symbol]).toBe(nativeFile)
})

test('selected video starts telemetry and dispatches actual same asset/signal before nonawaited process; duration failure is localized', () => {
  const trace: string[] = []
  const metric = jest.fn(() => trace.push('metric'))
  const ax = {metric} as unknown as AnalyticsContextType
  const dispatch = jest.fn((_a: ComposerAction) => trace.push('dispatch'))
  const value = asset(100, 'video/mp4')
  mockProcess.mockImplementation(() => {
    trace.push('process')
    return new Promise<void>(() => {})
  })
  expect(
    Prep.startSelected(value, 'post', ax, dispatch, client, dispatchUrl, i18n),
  ).toBeUndefined()
  expect(trace).toEqual(['metric', 'dispatch', 'process'])
  const action = dispatch.mock.calls[0][0]
  if (
    action.type !== 'update_post' ||
    action.postAction.type !== 'embed_add_video'
  )
    throw Error('wrong action')
  const added = action.postAction
  expect(added.asset).toBe(value)
  expect(mockProcess.mock.calls[0][0]).toBe(value)
  expect(mockProcess.mock.calls[0][2]).toBe(client)
  expect(mockProcess.mock.calls[0][3]).toBe(dispatchUrl)
  expect(mockProcess.mock.calls[0][4]).toBe(added.abortController.signal)
  expect(mockProcess.mock.calls[0][5]).toBe(i18n)
  expect(mockProcess.mock.calls[0][6]).toBe(added.telemetry)
  expect(metric).toHaveBeenCalledWith(
    'video:upload:picked',
    expect.objectContaining({
      uploadId: 'upload-id',
      sourceMimeType: 'video/mp4',
      sourceBytes: 123,
      sourceDurationMs: 100,
      sourceWidth: 100,
      sourceHeight: 200,
    }),
  )
  const progress = {
    type: 'update_progress' as const,
    progress: 12.5,
    signal: added.abortController.signal,
  }
  const callback = mockProcess.mock.calls[0][1]
  expect(callback(progress)).toBeUndefined()
  expect(dispatch).toHaveBeenLastCalledWith({
    type: 'update_post',
    postId: 'post',
    postAction: {type: 'embed_update_video', videoAction: progress},
  })
  dispatch.mockClear()
  mockProcess.mockClear()
  trace.length = 0
  i18n.activate('de')
  Prep.startSelected(
    asset(VIDEO_MAX_DURATION_MS + 1, 'video/mp4'),
    'long',
    ax,
    dispatch,
    client,
    dispatchUrl,
    i18n,
  )
  expect(trace).toEqual(['metric', 'dispatch', 'dispatch'])
  expect(mockProcess).not.toHaveBeenCalled()
  expect(dispatch.mock.calls[1][0]).toMatchObject({
    type: 'update_post',
    postId: 'long',
    postAction: {
      type: 'embed_update_video',
      videoAction: {
        type: 'to_error',
        error: 'Videos dürfen maximal 10 Minuten lang sein.',
      },
    },
  })
})

test('restored video sends alt then captions then process on web, skips captions natively and duration error prevents restoration', async () => {
  const ax = {metric: jest.fn()} as unknown as AnalyticsContextType
  const dispatch = jest.fn((_a: ComposerAction) => {})
  const videoInfo = {
    uri: 'file://draft',
    mimeType: 'video/mp4',
    altText: 'alt',
    localRefPath: 'local',
    captions: [{lang: 'de', content: 'WEBVTT\n\ncaption'}],
  } satisfies RestoredVideo
  mockWeb = true
  Prep.startRestored(
    asset(100, 'video/mp4'),
    'post',
    videoInfo,
    ax,
    dispatch,
    client,
    dispatchUrl,
    i18n,
  )
  const actions = dispatch.mock.calls.map(([a]) =>
    a.type === 'update_post' ? a.postAction : undefined,
  )
  expect(actions.map(a => a?.type)).toEqual([
    'embed_add_video',
    'embed_update_video',
    'embed_update_video',
  ])
  const added = actions[0],
    alt = actions[1],
    captions = actions[2]
  if (
    added?.type !== 'embed_add_video' ||
    alt?.type !== 'embed_update_video' ||
    captions?.type !== 'embed_update_video' ||
    captions.videoAction.type !== 'update_captions'
  )
    throw Error('wrong actions')
  expect(alt.videoAction).toEqual({
    type: 'update_alt_text',
    altText: 'alt',
    signal: added.abortController.signal,
  })
  expect(captions.videoAction.signal).toBe(added.abortController.signal)
  const tracks = captions.videoAction.updater([])
  expect(captions.videoAction.updater([])).toBe(tracks)
  expect(tracks[0].lang).toBe('de')
  expect(tracks[0].file.name).toBe('caption-de.vtt')
  expect(tracks[0].file.type).toBe('text/vtt')
  expect(await tracks[0].file.text()).toBe('WEBVTT\n\ncaption')
  expect(mockProcess.mock.calls[0][6]).toBe(added.telemetry)
  dispatch.mockClear()
  mockProcess.mockClear()
  mockWeb = false
  Prep.startRestored(
    asset(100, 'video/mp4'),
    'post',
    videoInfo,
    ax,
    dispatch,
    client,
    dispatchUrl,
    i18n,
  )
  expect(dispatch).toHaveBeenCalledTimes(2)
  expect(mockProcess).toHaveBeenCalledTimes(1)
  dispatch.mockClear()
  mockProcess.mockClear()
  mockWeb = true
  Prep.startRestored(
    asset(VIDEO_MAX_DURATION_MS + 1, 'video/mp4'),
    'post',
    videoInfo,
    ax,
    dispatch,
    client,
    dispatchUrl,
    i18n,
  )
  expect(dispatch).toHaveBeenCalledTimes(2)
  expect(mockProcess).not.toHaveBeenCalled()
})
