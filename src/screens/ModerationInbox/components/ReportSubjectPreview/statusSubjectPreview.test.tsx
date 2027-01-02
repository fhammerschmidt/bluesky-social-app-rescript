import {AtUri} from '@atproto/syntax'
import {type ModerationOpts, type ModerationUI} from '@bsky/sdk/moderation'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {type tools} from '#/lexicons'
import {StatusSubjectPreview} from './StatusSubjectPreview'
jest.unmock('multiformats/cid')
const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const uri = new AtUri(`at://${did}/app.bsky.actor.status/self`)
const cid = 'bafyreif5n5m2ol4zppdwjwfcq36xsoqoxn2k2bnaineijucvhkpmh6of2q'
const createdAt = '2026-01-01T00:00:00.000Z'
const profile = {
  did,
  handle: 'alice.example',
  displayName: 'Alice',
  viewer: {},
  labels: [],
}
const label = {src: did, uri: uri.toString(), val: '!hide', cts: createdAt}
const liveStatus = {
  uri: uri.toString(),
  cid,
  status: 'app.bsky.actor.status#live',
  isDisabled: false,
  labels: [label],
}
let mockProfile: unknown
let mockOpts: ModerationOpts | undefined
let mockPending = false
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: () => ({data: mockProfile, isPending: mockPending}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockOpts,
}))
jest.mock('#/state/session', () => ({useSession: () => ({currentAccount: {}})}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: () => ({})}),
  useTheme: () => ({atoms: {text_contrast_medium: {}}}),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Button', () => ({ButtonText: () => null}))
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
const opts: ModerationOpts = {
  userDid: 'did:plc:reporter',
  prefs: {
    adultContentEnabled: false,
    labels: {},
    labelers: [{did, labels: {}}],
    mutedWords: [],
    hiddenPosts: [],
  },
}
const local = setupI18n({
  locale: 'de',
  messages: {
    de: {
      ...de,
      '8cX7tX': ['Live-Link „', ['0'], '“'],
      PS2Itk: 'Status nicht verfügbar',
      jRj9RD: 'Live-Status',
      qlAakS: 'Kontostatus',
    },
  },
})
const Wrapper = ({children}: {children: React.ReactNode}) => (
  <I18nProvider i18n={local}>{children}</I18nProvider>
)
type Report = Pick<tools.ozone.inbox.getReport.ReportView, 'subject' | 'record'>
it('shows only HTTP(S) hostnames for a matching live status', () => {
  mockProfile = {...profile, status: liveStatus}
  mockOpts = opts
  mockPending = false
  const subject = {
    $type: 'com.atproto.repo.strongRef',
    uri: uri.toString(),
    cid,
  } as const
  const base = {
    $type: 'app.bsky.actor.status',
    status: 'app.bsky.actor.status#live',
    createdAt,
  }
  for (const link of ['https://example.test/a', 'ftp://example.test/a']) {
    const report = {
      subject,
      record: {
        ...base,
        embed: {
          $type: 'app.bsky.embed.external',
          external: {uri: link, title: 'Title', description: ''},
        },
      },
    } as Report
    const result = render(<StatusSubjectPreview report={report} uri={uri} />, {
      wrapper: Wrapper,
    })
    if (link.startsWith('https:'))
      expect(result.getByText('Live-Link „example.test“')).toBeTruthy()
    else expect(result.getByText('Live-Status')).toBeTruthy()
    result.unmount()
  }
})
it('distinguishes a missing CID property from an explicitly undefined CID in the existing policy', () => {
  mockProfile = {...profile, status: {...liveStatus, cid: undefined}}
  mockOpts = opts
  mockPending = false
  const record = {
    $type: 'app.bsky.actor.status',
    status: 'app.bsky.actor.status#live',
    createdAt,
  }
  const withCid = {
    subject: {
      $type: 'com.atproto.repo.strongRef',
      uri: uri.toString(),
      cid: undefined,
    },
    record,
  } as unknown as Report
  const withoutCid = {
    subject: {$type: 'com.atproto.repo.strongRef', uri: uri.toString()},
    record,
  } as unknown as Report
  const current = render(<StatusSubjectPreview report={withCid} uri={uri} />, {
    wrapper: Wrapper,
  })
  expect(current.getByText('Live-Status')).toBeTruthy()
  expect(current.queryByText('Status nicht verfügbar')).toBeNull()
  current.unmount()
  const missing = render(
    <StatusSubjectPreview report={withoutCid} uri={uri} />,
    {wrapper: Wrapper},
  )
  expect(missing.getByText('Status nicht verfügbar')).toBeTruthy()
  missing.unmount()
})
