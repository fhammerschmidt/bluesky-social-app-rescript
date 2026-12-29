import {type PropsWithChildren} from 'react'
import {Keyboard} from 'react-native'
import {getMain, XrpcResponseError} from '@atproto/lex'
import {RichText} from '@bsky/sdk/richtext'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderHook} from '@testing-library/react-native'

import {EmbeddingDisabledError, type ResolvedLink} from '#/lib/api/resolve'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type AnalyticsContextType} from '#/analytics'
import {createPollDraft} from '#/features/polls/pollState'
import {app} from '#/lexicons'
import * as Validation from './ComposerLinkValidation'
import {
  type ComposerAction,
  type PostDraft,
  type ThreadDraft,
} from './state/composer'

const mockToast = jest.fn()
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/logger/sentry/SentryRuntime', () => ({
  Sentry: {startInactiveSpan: jest.fn(), withActiveSpan: jest.fn()},
}))
jest.mock('#/lib/media/manip', () => ({downloadAndResize: jest.fn()}))
jest.mock('#/state/ComposerImageState', () => ({
  createComposerImage: jest.fn(),
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrapper({children}: PropsWithChildren) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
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

test('quote guard uses actual imported class and only removes the matching quote, including blocked viewer cases', () => {
  const dispatch = jest.fn()
  const uri = 'at://quote'
  const quoting = post('quoted')
  quoting.embed.quote = {type: 'link', uri}
  const thread = {posts: [post('other'), quoting]} as ThreadDraft
  const quote = (viewer: unknown) =>
    ({type: 'record', kind: 'post', view: {author: {viewer}}}) as ResolvedLink
  type props = {
    error: unknown
    data: ResolvedLink | undefined
    uri: string | undefined
  }
  const {rerender} = renderHook(
    ({error, data, uri}: props) =>
      Validation.useQuoteValidation(uri, data, error, thread, dispatch),
    {wrapper, initialProps: {error: null, data: quote({}), uri}},
  )
  expect(dispatch).not.toHaveBeenCalled()
  for (const [error, data, msg, kind] of [
    [
      new EmbeddingDisabledError(),
      undefined,
      "This post's author has disabled quote posts.",
      'warning',
    ],
    [
      new (class extends EmbeddingDisabledError {})(),
      undefined,
      "This post's author has disabled quote posts.",
      'warning',
    ],
    [
      new Error('failed'),
      undefined,
      'Couldn’t load the post to quote',
      'error',
    ],
    [
      {message: 'Embedding is disabled for this record'},
      undefined,
      'Couldn’t load the post to quote',
      'error',
    ],
    [
      null,
      quote({blocking: 'at://blocked'}),
      'Cannot interact with a blocked user',
      'warning',
    ],
    [
      null,
      quote({blockedBy: true}),
      'Cannot interact with a blocked user',
      'warning',
    ],
    [
      null,
      quote({blockingByList: {}}),
      'Cannot interact with a blocked user',
      'warning',
    ],
  ] as const) {
    dispatch.mockClear()
    mockToast.mockClear()
    rerender({error, data, uri})
    expect(dispatch).toHaveBeenCalledTimes(1)
    expect(dispatch).toHaveBeenCalledWith({
      type: 'update_post',
      postId: 'quoted',
      postAction: {type: 'embed_remove_quote'},
    })
    expect(mockToast).toHaveBeenCalledWith(msg, {type: kind})
  }
  act(() => i18n.activate('de'))
  expect(mockToast).toHaveBeenLastCalledWith(
    'Kann nicht mit einem blockierten Nutzer interagieren',
    {type: 'warning'},
  )
  dispatch.mockClear()
  mockToast.mockClear()
  rerender({error: new Error('failed'), data: undefined, uri: 'at://different'})
  rerender({
    error: new EmbeddingDisabledError(),
    data: undefined,
    uri: undefined,
  })
  rerender({error: null, data: quote(null), uri})
  rerender({
    error: null,
    data: {type: 'record', kind: 'feed'} as ResolvedLink,
    uri,
  })
  expect(dispatch).not.toHaveBeenCalled()
  expect(mockToast).not.toHaveBeenCalled()
})

test('chat invite validation distinguishes the actual lexicon view type, not display shape', () => {
  const invite = (view: unknown) =>
    ({type: 'chat-invite', view}) as ResolvedLink
  expect(
    Validation.hasUnavailableChatInvite([
      {data: undefined},
      {data: {type: 'external'} as ResolvedLink},
    ]),
  ).toBe(false)
  expect(
    Validation.hasUnavailableChatInvite([
      {data: invite({$type: 'chat.bsky.group.defs#joinLinkPreviewView'})},
    ]),
  ).toBe(false)
  for (const view of [
    undefined,
    null,
    {},
    {$type: 'chat.bsky.group.defs#disabledJoinLinkPreviewView'},
    {$type: 'chat.bsky.group.defs#invalidJoinLinkPreviewView'},
  ]) {
    expect(Validation.hasUnavailableChatInvite([{data: invite(view)}])).toBe(
      true,
    )
  }
})

test('draft save error matches actual SDK method-specific response and reports exact metric fields', () => {
  const {result} = renderHook(() => Validation.useDraftSaveError(), {wrapper})
  const error = new XrpcResponseError(
    getMain(app.bsky.draft.createDraft),
    new Response(JSON.stringify({error: 'DraftLimitReached'}), {
      status: 400,
      headers: {'content-type': 'application/json'},
    }),
    {encoding: 'application/json', body: {error: 'DraftLimitReached'}},
  )
  expect(result.current(error)).toBe(
    "You've reached the maximum number of drafts",
  )
  expect(result.current(new Error('DraftLimitReached'))).toBe(
    'Failed to save draft',
  )
  act(() => i18n.activate('de'))
  expect(result.current(error)).toBe(
    'Du hast die maximale Anzahl an Entwürfen erreicht',
  )
  const metric = jest.fn()
  const ax = {metric} as unknown as AnalyticsContextType
  const a = post('a', ' 🐈 ')
  a.embed.quote = {type: 'link', uri: 'at://quote'}
  const b = post('b')
  b.embed.media = {type: 'gallery', images: []}
  b.embed.link = {type: 'link', uri: 'https://example.test'}
  const c = post('c')
  c.embed.media = {
    type: 'video',
    video: {status: 'done'},
  } as PostDraft['embed']['media']
  const d = post('d')
  d.embed.media = {type: 'gif', gif: {}, alt: ''} as PostDraft['embed']['media']
  Validation.reportDraftSaved(ax, [a, b, c, d], true)
  expect(metric).toHaveBeenCalledWith('draft:save', {
    isNewDraft: true,
    hasText: true,
    hasImages: true,
    hasVideo: true,
    hasGif: true,
    hasQuote: true,
    hasLink: true,
    postCount: 4,
    textLength: 4,
  })
})

test('publish checks expired polls first, then focuses the missing question and increments the numeric key', () => {
  const trace: string[] = []
  jest.spyOn(Date, 'now').mockReturnValue(Date.parse('2026-01-01T00:00:00Z'))
  jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {
    trace.push('dismiss')
  })
  const dispatch = jest.fn((_a: ComposerAction) => trace.push('dispatch'))
  const setKey = jest.fn((update: React.SetStateAction<number>) => {
    trace.push('key')
    expect(typeof update === 'function' ? update(4294967296) : update).toBe(
      4294967297,
    )
  })
  const expired = post('expired', 'question')
  expired.poll = createPollDraft()
  expired.poll.end = {endsAt: '2025-01-01T00:00:00Z'}
  const missing = post('missing', ' \u200b ')
  missing.poll = createPollDraft()
  expect(
    Validation.validatePublishPolls([missing, expired], dispatch, setKey),
  ).toBe(false)
  expect(trace).toEqual([])
  expect(Validation.validatePublishPolls([missing], dispatch, setKey)).toBe(
    false,
  )
  expect(trace).toEqual(['dispatch', 'dismiss', 'key'])
  expect(dispatch).toHaveBeenCalledWith({type: 'focus_post', postId: 'missing'})
  trace.length = 0
  const valid = post('valid', 'real question')
  valid.poll = createPollDraft()
  expect(
    Validation.validatePublishPolls([valid, post('plain')], dispatch, setKey),
  ).toBe(true)
  expect(trace).toEqual([])
})
