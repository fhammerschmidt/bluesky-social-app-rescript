import {type PropsWithChildren} from 'react'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {LikelyType, type LinkMeta} from '#/lib/link-meta/linkMeta'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {app} from '#/lexicons'
import * as port from './liveNowState'
type Module = typeof port

const mockAccountDefault = {did: 'did:plc:alice'}
let mockAccount: typeof mockAccountDefault | null | undefined
const mockLiveNowDefault = {
  allow: ['example.test', 'youtube.com'],
  exceptions: [
    {did: 'did:plc:alice', allow: ['alice.example']},
    {did: 'did:plc:bob', allow: ['bob.example']},
    {did: 'did:plc:alice', allow: ['alice2.example']},
  ],
}
let mockLiveNow = mockLiveNowDefault
let mockDisabled = false
let mockTick = 0
let mockShadow: Parameters<Module['useActorStatus']>[0]
let mockFilter = false
let mockModerationOpts: Record<string, unknown> | undefined
const mockFeatures = {
  LiveNowBetaDisable: 'LiveNowBetaDisable',
  enabled: jest.fn((_feature: string) => mockDisabled),
}
const mockTrace: unknown[][] = []
const mockAx = {
  features: mockFeatures,
  metric: (name: string, attrs: unknown) => {
    mockTrace.push(['metric', name, attrs])
  },
  logger: {
    error: (message: string, attrs: unknown) => {
      mockTrace.push(['error', message, attrs])
    },
  },
}
const mockModerate = jest.fn((_actor: unknown, _opts: unknown) => ({
  ui: (_name: string) => ({filter: mockFilter}),
}))
const mockTickFn = jest.fn((_enabled: boolean) => mockTick)
const mockGetMeta = jest.fn((_url: string): Promise<LinkMeta> =>
  Promise.resolve(mockMeta),
)
const mockMeta: LinkMeta = {
  likelyType: LikelyType.HTML,
  url: 'https://twitch.tv/live',
  title: 'Live',
}
const mockDelete = jest.fn(
  (_schema: unknown, _params: unknown): Promise<unknown> =>
    Promise.resolve(undefined),
)
const mockPdsClient = {delete: mockDelete}
const mockClose = jest.fn((callback: () => void) => {
  mockTrace.push(['close'])
  mockCloseCallback = callback
})
let mockCloseCallback: (() => void) | undefined
const mockDialogControl = {close: mockClose}
const mockShadowUpdate = jest.fn(
  (_client: QueryClient, did: string, value: unknown) => {
    mockTrace.push(['shadow', did, value])
  },
)

jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
  usePdsClient: () => mockPdsClient,
}))
jest.mock('#/state/appConfig', () => ({
  useAppConfig: () => ({liveNow: mockLiveNow}),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/state/cache/profileShadow', () => ({
  useMaybeProfileShadow: () => mockShadow,
  updateProfileShadow: (client: QueryClient, did: string, value: unknown) =>
    mockShadowUpdate(client, did, value),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModerationOpts,
}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateStatus: (actor: unknown, opts: unknown) => mockModerate(actor, opts),
}))
jest.mock('#/state/ShellState', () => ({
  useTickEveryMinute: (enabled: boolean) => mockTickFn(enabled),
}))
jest.mock('#/lib/link-meta/linkMeta', () => ({
  getLinkMeta: (url: string) => mockGetMeta(url),
  LikelyType: {HTML: 'html'},
}))
jest.mock('#/components/Dialog', () => ({
  useDialogContext: () => mockDialogControl,
}))
jest.mock('#/components/Toast', () => ({
  show: (message: string) => {
    mockTrace.push(['toast', message])
  },
}))
// Unused upsert dependencies are isolated from the real read/remove-hook tests.
jest.mock('#/lib/api/UploadBlob', () => ({uploadBlob: jest.fn()}))
jest.mock('#/lib/api/resolve', () => ({imageToThumb: jest.fn()}))
jest.mock('#/lib/xrpcErrorPolicy', () => ({matchXrpcError: jest.fn()}))

const date = new Date('2026-03-08T06:30:00Z')
const status = {
  status: 'app.bsky.actor.status#live',
  uri: 'at://did:plc:alice/app.bsky.actor.status/self',
  cid: 'cid',
  expiresAt: '2026-03-08T07:30:00Z',
  embed: {
    $type: 'app.bsky.embed.external#view',
    external: {uri: 'https://twitch.tv/live', title: 'Live', description: ''},
  },
  record: {extra: 'record'},
} as unknown as Parameters<Module['isStatusValidForViewers']>[0]
const actor = {
  did: 'did:plc:alice',
  handle: 'alice.example',
  status,
} as unknown as NonNullable<Parameters<Module['useActorStatus']>[0]>
const noStatus = {did: actor.did, handle: actor.handle} as typeof actor

function reset(locale: 'en' | 'de' = 'en') {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockAccount = mockAccountDefault
  mockLiveNow = mockLiveNowDefault
  mockDisabled = false
  mockTick = 0
  mockShadow = actor
  mockFilter = false
  mockModerationOpts = {}
  mockCloseCallback = undefined
  mockGetMeta.mockReset()
  mockGetMeta.mockResolvedValue(mockMeta)
  mockDelete.mockReset()
  mockDelete.mockResolvedValue(undefined)
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
}
function harness() {
  const client = new QueryClient({
    defaultOptions: {
      queries: {retry: false, gcTime: 0},
      mutations: {retry: false, gcTime: 0},
    },
  })
  function Wrapper({children}: PropsWithChildren) {
    return (
      <I18nProvider i18n={i18n}>
        <QueryClientProvider client={client}>{children}</QueryClientProvider>
      </I18nProvider>
    )
  }
  return {client, Wrapper}
}
function runRead(M: Module) {
  reset()
  const output = []
  const h = renderHook(() => M.useLiveNowConfig())
  expect(h.result.current.currentAccountAllowedHosts).toBe(
    h.result.current.allowedHostsExceptionsByDid.get(mockAccountDefault.did),
  )
  expect(
    h.result.current.currentAccountAllowedHosts.has('alice2.example'),
  ).toBe(true)
  expect(h.result.current.currentAccountAllowedHosts.has('alice.example')).toBe(
    false,
  )
  const initial = h.result.current
  h.rerender(undefined)
  expect(h.result.current).toBe(initial)
  output.push(initial)
  mockAccount = {did: 'did:plc:unknown'}
  h.rerender(undefined)
  expect(h.result.current.currentAccountAllowedHosts).toBe(
    h.result.current.defaultAllowedHosts,
  )
  output.push(h.result.current)
  mockAccount = null
  h.rerender(undefined)
  expect(h.result.current.canGoLive).toBe(false)
  expect(h.result.current.currentAccountAllowedHosts.size).toBe(0)
  output.push(h.result.current)
  mockAccount = mockAccountDefault
  mockDisabled = true
  mockLiveNow = {...mockLiveNow}
  h.rerender(undefined)
  expect(h.result.current.canGoLive).toBe(false)
  output.push(h.result.current)
  h.unmount()
  const rows = [
    status,
    {...status, status: 'other'},
    {...status, uri: undefined},
    {...status, uri: 'invalid' as typeof status.uri},
    {...status, embed: undefined},
    {...status, embed: {...status.embed, $type: 'app.bsky.embed.external'}},
    {
      ...status,
      embed: {
        $type: 'app.bsky.embed.external#view',
        external: {
          uri: 'https://alice2.example/live',
          title: '',
          description: '',
        },
      },
    },
    {
      ...status,
      embed: {
        $type: 'app.bsky.embed.external#view',
        external: {
          uri: 'https://unknown.example/live',
          title: '',
          description: '',
        },
      },
    },
  ] as Parameters<Module['isStatusValidForViewers']>[0][]
  const valid = rows.map(row => M.isStatusValidForViewers(row, initial))
  expect(valid).toEqual([true, false, false, false, false, false, true, false])
  reset()
  const now = jest.spyOn(Date, 'now').mockReturnValue(date.getTime())
  const actorHook = renderHook(
    ({actor}: {actor: Parameters<Module['useActorStatus']>[0]}) =>
      M.useActorStatus(actor),
    {initialProps: {actor}},
  )
  expect(actorHook.result.current.isActive).toBe(true)
  expect(actorHook.result.current.embed).toBe(status.embed)
  expect(actorHook.result.current.record).toBe(status.record)
  expect(mockTickFn).toHaveBeenLastCalledWith(true)
  output.push(actorHook.result.current)
  const active = actorHook.result.current
  actorHook.rerender({actor})
  expect(actorHook.result.current).toBe(active)
  mockTick++
  now.mockReturnValue(new Date('2026-03-08T07:30:00Z').getTime())
  actorHook.rerender({actor})
  expect(actorHook.result.current.isActive).toBe(false)
  output.push(actorHook.result.current)
  mockShadow = {...actor, status: {...status, isDisabled: true}}
  mockTick++
  actorHook.rerender({actor})
  expect(actorHook.result.current.isDisabled).toBe(true)
  output.push(actorHook.result.current)
  mockFilter = true
  mockModerationOpts = {}
  actorHook.rerender({actor})
  expect(actorHook.result.current).toEqual({
    status: '',
    isDisabled: false,
    isActive: false,
    record: {},
  })
  const empty = actorHook.result.current
  const moderationCalls = mockModerate.mock.calls.length
  mockShadow = noStatus
  actorHook.rerender({actor: noStatus})
  expect(actorHook.result.current).toBe(empty)
  expect(mockTickFn).toHaveBeenLastCalledWith(false)
  expect(mockModerate).toHaveBeenCalledTimes(moderationCalls)
  actorHook.rerender({actor: undefined})
  expect(actorHook.result.current).toBe(empty)
  output.push(empty)
  now.mockRestore()
  actorHook.unmount()
  return {output, valid}
}
async function runQueries(M: Module, locale: 'en' | 'de') {
  reset(locale)
  const {client, Wrapper} = harness()
  const h = renderHook(
    ({url}: {url: string | null}) => M.useLiveLinkMetaQuery(url),
    {initialProps: {url: null}, wrapper: Wrapper},
  )
  expect(mockGetMeta).not.toHaveBeenCalled()
  h.rerender({url: 'https://unknown.example/live'})
  await waitFor(() => expect(h.result.current.isError).toBe(true))
  const error = h.result.current.error?.message
  expect(error).toBeTruthy()
  expect(mockGetMeta).not.toHaveBeenCalled()
  h.rerender({url: mockMeta.url})
  await waitFor(() => expect(h.result.current.isSuccess).toBe(true))
  expect(h.result.current.data).toBe(mockMeta)
  expect(mockGetMeta.mock.calls).toEqual([[mockMeta.url]])
  const key = client
    .getQueryCache()
    .getAll()
    .map(x => x.queryKey)
  h.unmount()
  client.clear()
  return {error, key}
}
async function runRemove(M: Module, locale: 'en' | 'de') {
  reset(locale)
  const {client, Wrapper} = harness()
  const h = renderHook(() => M.useRemoveLiveStatusMutation(), {
    wrapper: Wrapper,
  })
  const pending = Promise.withResolvers<unknown>()
  mockDelete.mockReturnValueOnce(pending.promise)
  let work: Promise<void> | undefined
  await act(async () => {
    work = h.result.current.mutateAsync()
    await Promise.resolve()
  })
  expect(mockDelete.mock.lastCall?.[0]).toBe(app.bsky.actor.status)
  expect(mockDelete.mock.lastCall?.[1]).toEqual({
    repo: mockAccountDefault.did,
    rkey: 'self',
  })
  expect(mockTrace).toEqual([])
  await act(async () => {
    pending.resolve(undefined)
    await work
  })
  expect(mockTrace.map(row => row[0])).toEqual(['metric', 'toast', 'close'])
  expect(mockShadowUpdate).not.toHaveBeenCalled()
  act(() => mockCloseCallback?.())
  expect(mockShadowUpdate.mock.lastCall?.[0]).toBe(client)
  expect(mockShadowUpdate.mock.lastCall?.[1]).toBe(mockAccountDefault.did)
  expect(mockShadowUpdate.mock.lastCall?.[2]).toStrictEqual({status: undefined})
  const success = [...mockTrace]
  mockTrace.length = 0
  const reason = {RE_EXN_ID: 'not-an-ml-exception', marker: Symbol('error')}
  mockDelete.mockRejectedValueOnce(reason)
  await act(async () => {
    await expect(h.result.current.mutateAsync()).rejects.toBe(reason)
  })
  expect(mockTrace).toEqual([
    ['error', 'Failed to remove live status', {safeMessage: reason}],
  ])
  expect((mockTrace[0][2] as {safeMessage: unknown}).safeMessage).toBe(reason)
  const failureMessage = mockTrace[0][1]
  mockAccount = undefined
  h.rerender(undefined)
  mockTrace.length = 0
  await act(async () => {
    await expect(h.result.current.mutateAsync()).rejects.toThrow(
      'Not logged in',
    )
  })
  expect(mockDelete).toHaveBeenCalledTimes(2)
  expect(mockTrace[0][0]).toBe('error')
  h.unmount()
  client.clear()
  return {success, failureMessage}
}
test('live configuration and actor status preserve memoization and expiry', () => {
  runRead(port)
})
test.each(['en', 'de'] as const)(
  'query and remove hooks preserve SDK and error behavior (%s)',
  async locale => {
    await runQueries(port, locale)
    await runRemove(port, locale)
  },
)
