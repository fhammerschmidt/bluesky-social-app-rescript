import {type PropsWithChildren} from 'react'
import {getMain, XrpcResponseError} from '@atproto/lex'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {tools} from '#/lexicons'
import * as Inbox from './moderationInboxQueries'
const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const mockCall = jest.fn<Promise<unknown>, [unknown, object, object]>()
const mockLog = jest.fn(),
  mockToast = jest.fn()
const mockClient = {
  call: (...args: [unknown, object, object]) => mockCall(...args),
}
let mockHasSession = true
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: {did}, hasSession: mockHasSession}),
  useFirstPartyProxyClient: () => mockClient,
  useLabelerProxyClient: () => mockClient,
}))
jest.mock('#/lib/constants', () => ({
  MOD_PROXY_SERVICE: 'did:plc:proxy#atproto_labeler',
}))
jest.mock('#/state/queries', () => ({
  STALE: {MINUTES: {ONE: 60000}, SECONDS: {THIRTY: 30000}},
}))
jest.mock('#/state/queries/StructuredQueryKey', () => ({
  createQueryKey: (root: unknown, args: unknown, options = {}) => [
    root,
    args,
    options,
  ],
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockLog(...args)},
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/lib/strings/errors', () => ({isNetworkError: () => false}))
const local = setupI18n({locale: 'de', messages: {de}})
const wrap = (client: QueryClient) =>
  function Wrapper({children}: PropsWithChildren) {
    return (
      <QueryClientProvider client={client}>
        <I18nProvider i18n={local}>{children}</I18nProvider>
      </QueryClientProvider>
    )
  }
const makeClient = () =>
  new QueryClient({
    defaultOptions: {queries: {retry: false}, mutations: {retry: false}},
  })
beforeEach(() => {
  i18n.loadAndActivate({locale: 'en', messages: {}})
  mockHasSession = true
  jest.clearAllMocks()
  mockCall.mockReset()
})
it('uses the real observer, session enablement and next page cursor', async () => {
  const client = makeClient()
  const first = {reports: [{id: 1}], cursor: 'second'},
    second = {reports: [{id: 2}]}
  mockCall.mockResolvedValueOnce(first).mockResolvedValueOnce(second)
  mockHasSession = false
  const result = renderHook(
    () => Inbox.useModerationInboxReportsQuery('pending'),
    {wrapper: wrap(client)},
  )
  expect(mockCall).not.toHaveBeenCalled()
  mockHasSession = true
  result.rerender(undefined)
  await waitFor(() => expect(result.result.current.isSuccess).toBe(true))
  expect(result.result.current.data?.pages[0]).toBe(first)
  await act(async () => {
    await result.result.current.fetchNextPage()
  })
  await waitFor(() => expect(result.result.current.hasNextPage).toBe(false))
  expect(mockCall.mock.calls).toEqual([
    [
      tools.ozone.inbox.listReports,
      {filter: 'pending', limit: 100, cursor: undefined},
      {service: 'did:plc:proxy#atproto_labeler'},
    ],
    [
      tools.ozone.inbox.listReports,
      {filter: 'pending', limit: 100, cursor: 'second'},
      {service: 'did:plc:proxy#atproto_labeler'},
    ],
  ])
  expect(client.getQueryCache().getAll()[0].queryKey).toStrictEqual([
    'moderation-inbox',
    {did, endpoint: 'reports', filter: 'pending'},
    {},
  ])
  expect(result.result.current.data?.pages).toEqual([first, second])
  result.unmount()
  client.clear()
})
it('uses real mutation observer progress, successful preference cache and silent seen invalidation', async () => {
  const client = makeClient()
  const key = [
      'moderation-inbox',
      {did, endpoint: 'notificationPreferences'},
      {},
    ],
    other = ['moderation-inbox', {did, endpoint: 'unreadCount'}, {}]
  client.setQueryData(other, {unreadCounts: {total: 1}})
  const payload = {preferences: {account: true, labels: false, reports: true}}
  mockCall.mockResolvedValueOnce(payload).mockResolvedValueOnce({seenAt: 'now'})
  const result = renderHook(
    () => ({
      prefs: Inbox.useUpdateModerationInboxNotificationPreferencesMutation(),
      seen: Inbox.useUpdateModerationInboxSeenMutation({silent: true}),
    }),
    {wrapper: wrap(client)},
  )
  await act(async () => {
    expect(await result.result.current.prefs.mutateAsync({labels: false})).toBe(
      payload,
    )
  })
  expect(client.getQueryData(key)).toBe(payload)
  await act(async () => {
    await result.result.current.seen.mutateAsync({sections: ['reports']})
  })
  expect(client.getQueryState(other)?.isInvalidated).toBe(true)
  expect(mockCall.mock.calls).toEqual([
    [
      tools.ozone.inbox.putNotificationPreferences,
      {labels: false},
      {service: 'did:plc:proxy#atproto_labeler'},
    ],
    [
      tools.ozone.inbox.updateSeen,
      {sections: ['reports']},
      {service: 'did:plc:proxy#atproto_labeler'},
    ],
  ])
  expect(mockToast).not.toHaveBeenCalled()
  result.unmount()
  client.clear()
})
it('patches exactly the matched existing subject pages before invalidating account inbox while retaining raw spread fields', async () => {
  const client = new QueryClient({
    defaultOptions: {queries: {structuralSharing: false}},
  })
  const symbol = Symbol('open cache field'),
    action = {id: 1, type: 'labelApplied'}
  const service = 'did:plc:bbbbbbbbbbbbbbbbbbbbbbbb'
  const subject = {
    $type: 'com.atproto.repo.strongRef',
    uri: `at://${did}/app.bsky.feed.post/a`,
    cid: 'bafyreia',
  } as const
  const key = [
    'moderation-inbox',
    {
      did,
      endpoint: 'subject',
      moderationService: service,
      subject: subject.uri,
    },
    {},
  ]
  const other = [
    'moderation-inbox',
    {
      did: 'did:plc:other',
      endpoint: 'subject',
      moderationService: service,
      subject: subject.uri,
    },
    {},
  ]
  const updated: tools.ozone.inbox.appealActionedSubject.$OutputBody = {
    subject,
    src: service,
    enforcement: {state: 'none'},
    appeal: {state: 'resolved'},
    availableActions: ['appeal'],
    isRead: true,
    createdAt: '2026-01-01T00:00:00Z',
    updatedAt: '2026-01-02T00:00:00Z',
  }
  const data = {
    pages: [
      {subject, actions: [action], [symbol]: 'page', isRead: false},
      {subject, actions: [], unknown: 'retained'},
    ],
    pageParams: ['a', 'b'],
    [symbol]: 'data',
  }
  client.setQueryData(key, data)
  client.setQueryData(other, data)
  const calls: string[] = []
  const cancel = client.cancelQueries.bind(client),
    patch = client.setQueriesData.bind(client),
    invalidate = client.invalidateQueries.bind(client)
  jest.spyOn(client, 'cancelQueries').mockImplementation((...args) => {
    calls.push('cancel')
    return cancel(...args)
  })
  jest.spyOn(client, 'setQueriesData').mockImplementation((...args) => {
    calls.push('patch')
    return patch(...args)
  })
  jest.spyOn(client, 'invalidateQueries').mockImplementation((...args) => {
    calls.push('invalidate')
    return invalidate(...args)
  })
  const result = renderHook(Inbox.useModerationInboxCacheMutation, {
    wrapper: wrap(client),
  })
  await act(async () => {
    await result.result.current(updated)
  })
  expect(calls).toEqual(['cancel', 'patch', 'invalidate'])
  const next = client.getQueryData<typeof data>(key)
  expect(next?.pages[0].actions[0]).toBe(action)
  expect(next?.pages[0][symbol]).toBe('page')
  expect(next?.[symbol]).toBe('data')
  expect(next?.pageParams).toBe(data.pageParams)
  expect(next?.pages[0]).toMatchObject({
    enforcement: updated.enforcement,
    appeal: updated.appeal,
    isRead: true,
    updatedAt: updated.updatedAt,
  })
  expect(next?.pages[1]).toMatchObject({unknown: 'retained', isRead: true})
  expect(client.getQueryData(other)).toBe(data)
  result.unmount()
  client.clear()
})

it('recognizes NotFound only when declared by the real getReport method', () => {
  const matching = new XrpcResponseError(
    getMain(tools.ozone.inbox.getReport),
    new Response(JSON.stringify({error: 'NotFound'}), {status: 404}),
    {encoding: 'application/json', body: {error: 'NotFound'}},
  )
  const different = new XrpcResponseError(
    getMain(tools.ozone.inbox.getActionedSubject),
    new Response(JSON.stringify({error: 'NotFound'}), {status: 404}),
    {encoding: 'application/json', body: {error: 'NotFound'}},
  )
  expect(Inbox.isReportNotFound(matching)).toBe(true)
  expect(Inbox.isReportNotFound(different)).toBe(false)
  expect(Inbox.isReportNotFound(new Error('NotFound'))).toBe(false)
})

it('recognizes subject and appeal response errors only for their declared SDK methods', () => {
  const subject = new XrpcResponseError(
    getMain(tools.ozone.inbox.getActionedSubject),
    new Response(JSON.stringify({error: 'NotFound'}), {status: 404}),
    {encoding: 'application/json', body: {error: 'NotFound'}},
  )
  const report = new XrpcResponseError(
    getMain(tools.ozone.inbox.getReport),
    new Response(JSON.stringify({error: 'NotFound'}), {status: 404}),
    {encoding: 'application/json', body: {error: 'NotFound'}},
  )
  const appeal = new XrpcResponseError(
    getMain(tools.ozone.inbox.appealActionedSubject),
    new Response(JSON.stringify({error: 'AlreadyAppealed'}), {status: 400}),
    {encoding: 'application/json', body: {error: 'AlreadyAppealed'}},
  )
  expect(Inbox.isSubjectNotFound(subject)).toBe(true)
  expect(Inbox.isSubjectNotFound(report)).toBe(false)
  expect(Inbox.isSubjectNotFound('NotFound')).toBe(false)
  expect(Inbox.appealErrorCode(appeal)).toBe('AlreadyAppealed')
  expect(Inbox.appealErrorCode(report)).toBeUndefined()
  expect(Inbox.appealErrorCode('AlreadyAppealed')).toBeUndefined()
})
