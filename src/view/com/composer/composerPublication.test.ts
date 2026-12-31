import {RichText} from '@bsky/sdk/richtext'
import {setupI18n} from '@lingui/core'

import {ReplyDeletedError} from '#/lib/api/ReplyDeletedError'
import {EmbeddingDisabledError, type ResolvedLink} from '#/lib/api/resolve'
import {cleanError} from '#/lib/strings/errors'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type ComposerOpts} from '#/state/shell/ShellComposerState'
import {type AnalyticsContextType} from '#/analytics'
import * as Publication from './ComposerPublication'
import {type ComposerState, type PostDraft} from './state/composer'

const mockError = jest.fn()
const mockDebug = jest.fn()
const mockEmit = jest.fn()
jest.mock('#/logger', () => ({
  logger: {
    error: (...a: unknown[]) => mockError(...a),
    debug: (...a: unknown[]) => mockDebug(...a),
  },
}))
jest.mock('#/logger/sentry/SentryRuntime', () => ({
  Sentry: {startInactiveSpan: jest.fn(), withActiveSpan: jest.fn()},
}))
jest.mock('#/lib/media/manip', () => ({downloadAndResize: jest.fn()}))
jest.mock('#/state/ComposerImageState', () => ({
  createComposerImage: jest.fn(),
  compressImage: jest.fn(),
}))
jest.mock('#/state/queries/resolveLink', () => ({
  fetchResolveGifQuery: jest.fn(),
  fetchResolveLinkQuery: jest.fn(),
}))
jest.mock('#/state/queries/threadgate', () => ({
  createThreadgateRecord: jest.fn(),
  threadgateAllowUISettingToAllowRecordValue: jest.fn(),
}))
jest.mock('#/components/Toast', () => ({show: jest.fn()}))
jest.mock('#/state/events', () => ({emitPostCreated: () => mockEmit()}))
jest.mock('#/analytics', () => ({AnalyticsContext: {}, utils: {}}))
jest.mock('#/state/persisted/PersistedStore', () => ({
  defaults: {languagePrefs: {}},
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const post = (id: string, text = ''): PostDraft => ({
  id,
  richtext: new RichText({text}),
  shortenedGraphemeLength: text.length,
  labels: [],
  embed: {quote: undefined, media: undefined, link: undefined},
})
beforeEach(() => {
  jest.clearAllMocks()
  i18n.activate('en')
})
afterEach(() => jest.restoreAllMocks())

function video(status: string, asset: unknown, telemetry?: unknown): PostDraft {
  const p = post('v')
  p.embed.media = {
    type: 'video',
    video: {status, asset, telemetry},
  } as PostDraft['embed']['media']
  return p
}
test('publication video guards use actual asset and status, notify telemetry in thread order, and collect topic values', () => {
  const trace: string[] = []
  const first = {published: jest.fn(() => trace.push('first'))}
  const second = {published: jest.fn(() => trace.push('second'))}
  expect(
    Publication.hasPendingVideo([
      video('done', {}),
      video('error', null),
      post('empty'),
    ]),
  ).toBe(false)
  expect(
    Publication.hasPendingVideo([video('processing', {}), video('done', {})]),
  ).toBe(true)
  expect(Publication.hasPendingVideo([video('error', {})])).toBe(true)
  const a = video('done', {}, first),
    b = video('done', {}, second),
    c = video('done', {}, undefined)
  Publication.reportPublishedVideos([a, post('plain'), c, b])
  expect(trace).toEqual(['first', 'second'])
  a.topic = {value: 'first'} as PostDraft['topic']
  b.topic = {value: 'second'} as PostDraft['topic']
  expect(Publication.publishedTopicValues([a, post('other'), b])).toEqual([
    'first',
    'second',
  ])
})

test('publication error preserves actual raw Error identity, arbitrary stringification and native instanceof observation order', () => {
  const image = post('image')
  image.embed.media = {type: 'images', images: []}
  const inputs: [unknown, string][] = [
    [
      new ReplyDeletedError(),
      "We're sorry! The post you are replying to has been deleted.",
    ],
    [
      new EmbeddingDisabledError(),
      "This post's author has disabled quote posts.",
    ],
    [
      new Error('not locate record'),
      "We're sorry! The post you are replying to has been deleted.",
    ],
    [new Error('generic error'), cleanError('generic error')],
    ['a string', 'a string'],
    [undefined, 'undefined'],
    [null, 'null'],
    [4, '4'],
    [0n, '0'],
    [Symbol('err'), 'Symbol(err)'],
  ]
  for (const [error, expected] of inputs) {
    expect(Publication.publishErrorMessage(error, [image], i18n)).toBe(expected)
    expect(mockError).toHaveBeenLastCalledWith(
      error instanceof Error ? error : String(error),
      {message: 'Composer: create post failed', hasImages: true},
    )
  }
  const trace: string[] = []
  const proxy = new Proxy(
    {
      toString() {
        trace.push('string')
        return 'plain'
      },
    },
    {
      getPrototypeOf(target) {
        trace.push('prototype')
        return Reflect.getPrototypeOf(target)
      },
    },
  )
  expect(Publication.publishErrorMessage(proxy, [], i18n)).toBe('plain')
  expect(trace).toEqual([
    'prototype',
    'string',
    'prototype',
    'string',
    'prototype',
    'prototype',
  ])
  i18n.activate('de')
  expect(
    Publication.publishErrorMessage(new EmbeddingDisabledError(), [], i18n),
  ).toBe('Der Autor dieses Posts hat das Zitieren dieses Posts deaktiviert.')
})

test('finally metrics retain no-URI thread event, post order, image counts, languages and only valid invite previews', () => {
  const metric = jest.fn()
  const ax = {metric} as unknown as AnalyticsContextType
  const a = post('a')
  a.embed.media = {
    type: 'images',
    images: [{}, {}],
  } as PostDraft['embed']['media']
  a.embed.link = {type: 'link', uri: 'https://example.test'}
  const b = post('b')
  b.embed.media = {type: 'gallery', images: [{}]} as PostDraft['embed']['media']
  b.embed.quote = {type: 'link', uri: 'at://quote'}
  const invite = (view: unknown) => ({
    data: {type: 'chat-invite', view} as ResolvedLink,
  })
  const queries = [
    invite({$type: 'chat.bsky.group.defs#joinLinkPreviewView', convoId: 'one'}),
    invite({
      $type: 'chat.bsky.group.defs#disabledJoinLinkPreviewView',
      convoId: 'bad',
    }),
    invite(undefined),
    invite({$type: 'chat.bsky.group.defs#joinLinkPreviewView', convoId: 'two'}),
  ]
  Publication.reportPublishMetrics(
    ax,
    undefined,
    [a, b],
    undefined,
    ['en', ''],
    queries,
  )
  expect(metric.mock.calls).toEqual([
    ['thread:create', {postCount: 2, isReply: false}],
  ])
  metric.mockClear()
  Publication.reportPublishMetrics(
    ax,
    'at://posted',
    [a, b],
    undefined,
    ['en', '', 'de'],
    queries,
  )
  expect(metric.mock.calls).toEqual([
    [
      'post:create',
      {
        imageCount: 2,
        isReply: false,
        isPartOfThread: true,
        hasLink: true,
        hasQuote: false,
        langs: 'en,de',
        logContext: 'Composer',
      },
    ],
    [
      'post:create',
      {
        imageCount: 1,
        isReply: true,
        isPartOfThread: true,
        hasLink: false,
        hasQuote: true,
        langs: 'en,de',
        logContext: 'Composer',
      },
    ],
    ['thread:create', {postCount: 2, isReply: false}],
    ['groupchat:inviteLink:shared', {convoId: 'one', method: 'post'}],
    ['groupchat:inviteLink:shared', {convoId: 'two', method: 'post'}],
  ])
})

test('post creation and draft cleanup emit in order and preserve original media reference identity', () => {
  const trace: string[] = []
  mockEmit.mockImplementation(() => trace.push('emit'))
  mockDebug.mockImplementation(() => trace.push('debug'))
  const metric = jest.fn(() => trace.push('metric'))
  const ax = {metric} as unknown as AnalyticsContextType
  const refs = new Set(['a', 'b'])
  const state = {
    draftId: 'draft',
    originalLocalRefs: refs,
    isDirty: true,
  } as ComposerState
  const cleanup = jest.fn(
    (_args: {draftId: string; originalLocalRefs: Set<string>}) =>
      trace.push('cleanup'),
  )
  const languages = {
    savePostLanguageToHistory: jest.fn((_s: string) => trace.push('languages')),
  }
  jest.spyOn(Date, 'now').mockReturnValue(1700000000000)
  const createdAt = '2020-01-01T00:00:00Z'
  Publication.finishPublishing(
    ax,
    'at://posted',
    undefined,
    state,
    createdAt,
    cleanup,
    languages,
    ['de', '', 'en'],
  )
  expect(trace).toEqual(['emit', 'metric', 'debug', 'cleanup', 'languages'])
  expect(metric).toHaveBeenCalledWith('draft:post', {
    draftAgeMs: 1700000000000 - Date.parse(createdAt),
    wasEdited: true,
  })
  expect(cleanup.mock.calls[0][0].originalLocalRefs).toBe(refs)
  expect(mockDebug).toHaveBeenCalledWith('post published, cleaning up draft', {
    draftId: 'draft',
    mediaFileCount: 2,
  })
  expect(languages.savePostLanguageToHistory).toHaveBeenCalledWith('de,en')
  trace.length = 0
  Publication.finishPublishing(
    ax,
    'at://posted',
    {} as ComposerOpts['replyTo'],
    state,
    null,
    cleanup,
    languages,
    [],
  )
  expect(trace).toEqual(['debug', 'cleanup', 'languages'])
  trace.length = 0
  Publication.finishPublishing(
    ax,
    undefined,
    undefined,
    {} as ComposerState,
    null,
    cleanup,
    languages,
    [],
  )
  expect(trace).toEqual(['languages'])
})
