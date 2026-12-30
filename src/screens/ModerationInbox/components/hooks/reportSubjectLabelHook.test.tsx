import {type ModerationOpts} from '@bsky/sdk/moderation'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderHook} from '@testing-library/react-native'

import {type ReportSubject} from '../util/reportSubjectLabel'
import {useReportSubjectLabel} from './useReportSubjectLabel'
const mockQueries: unknown[] = []
let mockProfile: unknown
let mockStarterPack: unknown
let mockOpts: ModerationOpts | undefined
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (arg: {did?: string}) => {
    mockQueries.push(['profile', arg.did])
    return {data: mockProfile}
  },
}))
jest.mock('#/state/queries/starterPackQueries', () => ({
  useStarterPackQuery: (arg: {uri?: string; did?: string; rkey?: string}) => {
    mockQueries.push(['starterPack', arg.uri, arg.did, arg.rkey])
    return {data: mockStarterPack}
  },
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockOpts,
}))
const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const starterUri = `at://${did}/app.bsky.graph.starterpack/example`
const cid = 'bafyreif5n5m2ol4zppdwjwfcq36xsoqoxn2k2bnaineijucvhkpmh6of2q'
const pack = {
  cid,
  record: {
    $type: 'app.bsky.graph.starterpack',
    name: 'Friends ✅',
    list: `at://${did}/app.bsky.graph.list/list`,
    createdAt: '2026-01-01T00:00:00.000Z',
  },
}
const profile = {
  did,
  handle: 'alice.example',
  displayName: 'Alice ✅',
  viewer: {},
  labels: [],
}
const opts: ModerationOpts = {
  userDid: 'did:plc:reporter',
  prefs: {
    adultContentEnabled: false,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
const i18n = setupI18n({locale: 'de', messages: {de: {AeXO77: 'Konto'}}})
const Wrapper = ({children}: {children: React.ReactNode}) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
it('fetches starter-pack names only for a matching reported CID', () => {
  mockProfile = profile
  mockOpts = opts
  mockStarterPack = pack
  mockQueries.length = 0
  const subject = {
    $type: 'com.atproto.repo.strongRef',
    uri: starterUri,
    cid,
  } as ReportSubject
  const result = renderHook(() => useReportSubjectLabel(subject), {
    wrapper: Wrapper,
  })
  expect(result.result.current).toBe('Starter Pack “Friends”')
  expect(mockQueries).toStrictEqual([
    ['starterPack', starterUri, undefined, undefined],
    ['profile', undefined],
  ])
  result.unmount()
  const wrong = renderHook(
    () => useReportSubjectLabel({...subject, cid: 'other'} as ReportSubject),
    {wrapper: Wrapper},
  )
  expect(wrong.result.current).toBe('Starter Pack')
  wrong.unmount()
})
it('uses the post author and preserves the starter pack query ordering', () => {
  mockProfile = profile
  mockOpts = opts
  mockStarterPack = undefined
  mockQueries.length = 0
  const subject = {
    $type: 'com.atproto.repo.strongRef',
    uri: `at://${did}/app.bsky.feed.post/example`,
    cid,
  } as ReportSubject
  const result = renderHook(() => useReportSubjectLabel(subject), {
    wrapper: Wrapper,
  })
  expect(result.result.current).toBe('Post by Alice')
  expect(mockQueries).toStrictEqual([
    ['starterPack', undefined, undefined, undefined],
    ['profile', did],
  ])
  result.unmount()
})
