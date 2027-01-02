import {jsonToLex} from '@atproto/lex'
import {AtUri} from '@atproto/syntax'
import {type ModerationOpts, type ModerationUI} from '@bsky/sdk/moderation'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {type tools} from '#/lexicons'
import {PostSubjectPreview} from './PostSubjectPreview'
jest.unmock('multiformats/cid')
const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const parentDid = 'did:plc:bbbbbbbbbbbbbbbbbbbbbbbb'
const uri = new AtUri(`at://${did}/app.bsky.feed.post/example`)
const parentUri = `at://${parentDid}/app.bsky.feed.post/parent`
const cid = 'bafyreif5n5m2ol4zppdwjwfcq36xsoqoxn2k2bnaineijucvhkpmh6of2q'
const otherCid = 'bafkreianqx226hqn7ievapyl3mlzvohtprbclnb5iqvdvepftq6ijg6jty'
const createdAt = '2026-01-01T00:00:00.000Z'
const profile = {
  did,
  handle: 'author.example',
  displayName: 'Author',
  viewer: {},
  labels: [],
}
const parentProfile = {
  did: parentDid,
  handle: 'parent.example',
  displayName: 'Parent',
  viewer: {},
  labels: [],
}
let mockQuery: {data?: unknown; isPending: boolean; isSuccess: boolean}
let mockAccount: unknown
let mockOpts: ModerationOpts | undefined
let mockHasSession = true
const mockProfileQueries: unknown[] = []
type LinkProps = {
  children: React.ReactNode
  testID: string
  to: unknown
  label: string
}
const mockLink = jest.fn<void, [LinkProps]>()
const mockAlerts = jest.fn<void, [unknown]>()
const mockHider = jest.fn<
  void,
  [{children: React.ReactNode; modui?: ModerationUI}]
>()
jest.mock('#/state/queries/PostQueries', () =>
  jest.requireMock<typeof import('#/state/queries/post')>(
    '#/state/queries/post',
  ),
)
jest.mock('#/state/queries/post', () => ({usePostQuery: () => mockQuery}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (arg: {did?: string}) => {
    mockProfileQueries.push(arg.did)
    return {
      data:
        arg.did === parentDid
          ? parentProfile
          : arg.did === did
            ? profile
            : undefined,
      isPending: false,
    }
  },
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockOpts,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount, hasSession: mockHasSession}),
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: () => ({})}),
  useTheme: () => ({atoms: {text_contrast_medium: {}}}),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Button', () => ({
  ButtonText:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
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
jest.mock('#/components/Link', () => ({
  Link: (props: LinkProps) => {
    mockLink(props)
    return jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').Text,
        {testID: props.testID},
        props.children,
      )
  },
}))
jest.mock('#/components/moderation/PostAlerts', () => {
  const PostAlerts = (props: unknown) => {
    mockAlerts(props)
    return null
  }
  return {PostAlerts, make: PostAlerts}
})
jest.mock('#/components/moderation/ContentHider', () => {
  const ContentHider = (props: {
    children: React.ReactNode
    modui?: ModerationUI
  }) => {
    mockHider(props)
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
const reported = {
  $type: 'app.bsky.feed.post',
  text: 'Reported spoiler',
  createdAt,
  langs: ['en'],
}
const reply = {root: {uri: parentUri, cid}, parent: {uri: parentUri, cid}}
const live = (record: unknown, liveCid = cid, editedAt?: string) => ({
  $type: 'app.bsky.feed.defs#postView',
  uri: uri.toString(),
  cid: liveCid,
  author: profile,
  record,
  indexedAt: createdAt,
  editedAt,
  labels: [],
})
const embedded = jsonToLex({
  ...reported,
  text: 'Current media',
  embed: {
    $type: 'app.bsky.embed.images',
    images: [
      {
        image: {
          $type: 'blob',
          ref: {$link: otherCid},
          mimeType: 'image/jpeg',
          size: 10,
        },
        alt: '',
      },
    ],
  },
})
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
const i18n = setupI18n({
  locale: 'de',
  messages: {
    de: {
      sz3N7Z: 'Gepostet {0}',
      gx7n5C: 'Antwort an {parentName}',
      'XV/xUf': 'Beitrag öffnen',
      mAs952: 'Aktuelle Version',
      'CZ+sc+': 'Du hast ihn bearbeitet',
      '2+2G2K': 'Bearbeiteter Beitrag',
      '2C0g0G': 'Beitrag nicht verfügbar',
    },
  },
})
const Wrapper = ({children}: {children: React.ReactNode}) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
type Report = Pick<tools.ozone.inbox.getReport.ReportView, 'subject' | 'record'>
it('shows the current record for an embedded blob report, retains alert identity, and opens the actual post', () => {
  const data = live(embedded)
  const report = {
    subject: {
      $type: 'com.atproto.repo.strongRef',
      uri: uri.toString(),
      cid: otherCid,
    },
    record: reported,
  } as Report
  mockQuery = {data, isPending: false, isSuccess: true}
  mockOpts = opts
  mockAccount = {did: 'did:plc:reporter'}
  mockHasSession = true
  mockAlerts.mockClear()
  mockLink.mockClear()
  mockHider.mockClear()
  const result = render(
    <PostSubjectPreview report={report} uri={uri} subjectLabel="Subject" />,
    {wrapper: Wrapper},
  )
  expect(result.getByText('“Current media”')).toBeTruthy()
  expect(result.getByText('Aktuelle Version')).toBeTruthy()
  expect(result.queryByText('“Reported spoiler”')).toBeNull()
  expect(mockAlerts).toHaveBeenLastCalledWith(
    expect.objectContaining({post: data}),
  )
  expect(mockHider.mock.calls.at(-1)?.[0].children).toHaveLength(2)
  expect(result.getByTestId('moderationInboxOpenPost')).toBeTruthy()
  expect(mockLink).toHaveBeenLastCalledWith(
    expect.objectContaining({
      to: {screen: 'PostThread', params: {name: did, rkey: 'example'}},
    }),
  )
  result.unmount()
})
it('uses the parent profile in a reply but suppresses opening an enforcement-removed post', () => {
  const record = {...reported, reply}
  const data = live(record)
  const report = {
    subject: {$type: 'com.atproto.repo.strongRef', uri: uri.toString(), cid},
    record,
  } as Report
  mockQuery = {data, isPending: false, isSuccess: true}
  mockOpts = opts
  mockAccount = {did: 'did:plc:reporter'}
  mockHasSession = true
  mockProfileQueries.length = 0
  const result = render(
    <PostSubjectPreview
      report={report}
      uri={uri}
      subjectLabel="Subject"
      enforcement={{state: 'removed'}}
    />,
    {wrapper: Wrapper},
  )
  expect(result.getByText('Antwort an Parent')).toBeTruthy()
  expect(mockProfileQueries).toStrictEqual([parentDid])
  expect(result.getByText('“Reported spoiler”')).toBeTruthy()
  expect(result.queryByTestId('moderationInboxOpenPost')).toBeNull()
  result.unmount()
})
it('shows only the owner snapshot when allowed and does not fabricate a live post', () => {
  const report = {
    subject: {$type: 'com.atproto.repo.strongRef', uri: uri.toString(), cid},
    record: reported,
  } as Report
  mockQuery = {data: undefined, isPending: false, isSuccess: false}
  mockOpts = opts
  mockAccount = {did}
  mockHasSession = true
  mockAlerts.mockClear()
  const result = render(
    <PostSubjectPreview
      report={report}
      uri={uri}
      subjectLabel="Subject"
      allowOwnRecordSnapshot
    />,
    {wrapper: Wrapper},
  )
  expect(result.getByText('“Reported spoiler”')).toBeTruthy()
  expect(mockAlerts).not.toHaveBeenCalled()
  expect(result.queryByTestId('moderationInboxOpenPost')).toBeNull()
  result.unmount()
  mockHasSession = false
  const other = render(
    <PostSubjectPreview
      report={report}
      uri={uri}
      subjectLabel="Subject"
      allowOwnRecordSnapshot
    />,
    {wrapper: Wrapper},
  )
  expect(other.getByText('Beitrag nicht verfügbar')).toBeTruthy()
  expect(other.queryByText('“Reported spoiler”')).toBeNull()
  other.unmount()
})
