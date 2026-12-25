import {AtUri} from '@atproto/syntax'
import {
  type moderateExternalView,
  type ModerationOpts,
  type ModerationUI,
} from '@bsky/sdk/moderation'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {type com, type tools} from '#/lexicons'
import {AtmosphereSubjectPreview} from './AtmosphereSubjectPreview'
import {BskyRecordSnapshotPreview} from './BskyRecordSnapshotPreview'
let mockProfile: unknown
let mockOpts: ModerationOpts | undefined
let mockPending = false
const mockExternal = jest.fn<void, [Parameters<typeof moderateExternalView>]>()
jest.mock('@bsky/sdk/moderation', () => {
  const actual = jest.requireActual<typeof import('@bsky/sdk/moderation')>(
    '@bsky/sdk/moderation',
  )
  return {
    ...actual,
    moderateExternalView: (
      ...args: Parameters<typeof actual.moderateExternalView>
    ) => {
      mockExternal(args)
      return actual.moderateExternalView(...args)
    },
  }
})
jest.mock(
  '#/screens/ModerationInbox/components/hooks/useSubjectPreviewProfile',
  () => ({
    useSubjectPreviewProfile: () => ({
      query: {isPending: mockPending},
      profile: mockProfile,
      opts: mockOpts,
    }),
  }),
)
jest.mock('#/state/session', () => ({useSession: () => ({currentAccount: {}})}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: () => ({})}),
  useTheme: () => ({atoms: {text_contrast_medium: {}}}),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Loader', () => ({
  Loader: () =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').Text,
        null,
        'Loading',
      ),
}))
jest.mock('#/components/Button', () => ({ButtonText: () => null}))
jest.mock('#/components/Link', () => ({Link: () => null}))
jest.mock('#/components/moderation/ContentHider', () => {
  const ContentHider = (props: {
    children: React.ReactNode
    modui?: ModerationUI
  }) => {
    const React = jest.requireActual<typeof import('react')>('react')
    const {Text, View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return React.createElement(
      View,
      null,
      props.modui?.blur
        ? React.createElement(Text, null, 'Hidden')
        : props.children,
    )
  }
  return {ContentHider, make: ContentHider}
})
jest.unmock('multiformats/cid')
const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const createdAt = '2026-01-01T00:00:00.000Z'
const cid = 'bafyreif5n5m2ol4zppdwjwfcq36xsoqoxn2k2bnaineijucvhkpmh6of2q'
const liveCid = 'bafkreianqx226hqn7ievapyl3mlzvohtprbclnb5iqvdvepftq6ijg6jty'
const sym = Symbol('raw-profile')
const marker = {identity: true}
const profile = {
  did,
  handle: 'alice.example',
  displayName: 'Alice',
  viewer: {},
  labels: [],
  [sym]: marker,
  $type: 'app.bsky.actor.defs#profileViewDetailed',
}
const labels = {
  $type: 'com.atproto.label.defs#selfLabels',
  values: [{val: 'porn'}],
}
const postRecord = {
  $type: 'app.bsky.feed.post',
  text: 'Hi spoiler',
  createdAt,
  facets: [],
  tags: ['spoiler'],
  langs: ['en'],
  labels,
}
const documentRecord = {
  $type: 'site.standard.document',
  title: 'Doc',
  site: 'https://example.test',
  publishedAt: createdAt,
  description: 'Spoiler document',
  labels,
}
function options(muted: boolean): ModerationOpts {
  return {
    userDid: 'did:plc:reporter',
    prefs: {
      adultContentEnabled: false,
      labels: {},
      labelers: [{did, labels: {}}],
      mutedWords: muted
        ? [{value: 'spoiler', targets: ['content', 'tag']}]
        : [],
      hiddenPosts: [],
    },
  }
}
const i18n = setupI18n({
  locale: 'de',
  messages: {
    de: {
      'emDKT/': 'Feed „{0}“',
      JAFkr3: 'Liste „{0}“',
      yHuHhi: 'Starterpaket „{0}“',
      sqxcaY: 'Erstellt {date}',
      OLBUfI: 'Gepostet {date}',
      'SD1F+Y': 'Gesetzt {date}',
      xEQL9W: 'Beschreibung: „{description}“',
      JWjRlj: 'Inhalt nicht verfügbar',
    },
  },
})
const Wrapper = ({children}: {children: React.ReactNode}) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
type Report = Pick<tools.ozone.inbox.getReport.ReportView, 'subject' | 'record'>
it('preserves ordered matching live labels and original profile/ref objects for a reported post', () => {
  const record = postRecord,
    uri = new AtUri(`at://${did}/app.bsky.feed.post/example`),
    recordUri = uri.toString()
  const subject = {
    $type: 'com.atproto.repo.strongRef',
    uri: recordUri,
    cid,
  } as const
  const report = {subject, record} as Report
  const liveLabels = [
    {src: did, uri: recordUri, val: '!hide', cts: createdAt},
    {src: did, uri: recordUri, val: '!warn', cts: createdAt, cid: liveCid},
    {src: did, uri: recordUri, val: '!hide', cts: createdAt, cid: 'other'},
    {src: did, uri: recordUri, val: '!hide', cts: createdAt, neg: true},
  ] as com.atproto.label.defs.Label[]
  mockProfile = profile
  mockOpts = options(false)
  mockPending = false
  mockExternal.mockClear()
  const result = render(
    <BskyRecordSnapshotPreview
      report={report}
      uri={uri}
      subjectLabel="Subject"
      liveLabels={liveLabels}
      liveCid={liveCid}
    />,
    {wrapper: Wrapper},
  )
  const view = mockExternal.mock.calls.at(-1)![0][0]
  expect(view.labels).toStrictEqual([
    liveLabels[0],
    liveLabels[1],
    {src: did, uri: recordUri, val: 'porn', cts: createdAt},
  ])
  expect(view.labels?.[0]).toBe(liveLabels[0])
  expect(view.associatedRefs?.[0]).toBe(subject)
  expect(view.associatedProfiles?.[0]).not.toBe(profile)
  expect(view.associatedProfiles?.[0]).toMatchObject({
    $type: 'app.bsky.actor.defs#profileViewBasic',
    [sym]: marker,
  })
  expect(result.getByText('“Hi spoiler”')).toBeTruthy()
  expect(result.getByText(/Gepostet/)).toBeTruthy()
  result.unmount()
})
it('uses actual SDK word moderation and self-label timestamps for Atmosphere records', () => {
  const record = documentRecord,
    uri = new AtUri(`at://${did}/site.standard.document/example`),
    recordUri = uri.toString()
  const report = {
    subject: {$type: 'com.atproto.repo.strongRef', uri: recordUri, cid},
    record,
  } as Report
  mockProfile = profile
  mockOpts = options(true)
  mockPending = false
  mockExternal.mockClear()
  const result = render(
    <AtmosphereSubjectPreview
      report={report}
      uri={uri}
      subjectLabel="Subject"
    />,
    {wrapper: Wrapper},
  )
  const [view, , externalOptions] = mockExternal.mock.calls.at(-1)![0]
  expect(view.labels).toStrictEqual([
    {src: did, uri: recordUri, val: 'porn', cts: '1970-01-01T00:00:00.000Z'},
  ])
  expect(externalOptions?.texts).toStrictEqual(['Doc Spoiler document'])
  expect(result.getByText('Hidden')).toBeTruthy()
  result.unmount()
  const invalid = render(
    <AtmosphereSubjectPreview
      report={report}
      uri={new AtUri('at://person.example/site.standard.document/example')}
      subjectLabel="Subject"
    />,
    {wrapper: Wrapper},
  )
  expect(invalid.getByText('Inhalt nicht verfügbar')).toBeTruthy()
  invalid.unmount()
})
