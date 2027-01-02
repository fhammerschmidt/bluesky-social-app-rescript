import {AtUri} from '@atproto/syntax'
import {
  ModerationDecision,
  type ModerationOpts,
  type ModerationUI,
} from '@bsky/sdk/moderation'
import {i18n, type Messages, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {type tools} from '#/lexicons'
import {FeedSubjectPreview} from './FeedSubjectPreview'
import {ListSubjectPreview} from './ListSubjectPreview'
import {StarterPackSubjectPreview} from './StarterPackSubjectPreview'
jest.unmock('multiformats/cid')
const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const cid = 'bafyreif5n5m2ol4zppdwjwfcq36xsoqoxn2k2bnaineijucvhkpmh6of2q'
const otherCid = 'bafkreianqx226hqn7ievapyl3mlzvohtprbclnb5iqvdvepftq6ijg6jty'
const createdAt = '2026-01-01T00:00:00.000Z'
const profile = {
  did,
  handle: 'alice.example',
  displayName: 'Alice ✅',
  viewer: {},
  labels: [],
}
const listUri = `at://${did}/app.bsky.graph.list/list`
const feedUri = `at://${did}/app.bsky.feed.generator/feed`
const packUri = `at://${did}/app.bsky.graph.starterpack/pack`
const recordFeed = {
  $type: 'app.bsky.feed.generator',
  displayName: 'Reported feed',
  did,
  createdAt,
}
const recordList = {
  $type: 'app.bsky.graph.list',
  name: 'Reported list',
  purpose: 'app.bsky.graph.defs#curatelist',
  createdAt,
}
const recordPack = {
  $type: 'app.bsky.graph.starterpack',
  name: 'Reported pack',
  list: listUri,
  feeds: [{uri: feedUri}],
  createdAt,
}
const label = {src: did, uri: packUri, val: '!hide', cts: createdAt}
const feedView = {
  cid,
  uri: feedUri,
  displayName: 'Live feed',
  description: 'Live description',
  creator: profile,
  labels: [],
}
const listView = {
  cid,
  uri: listUri,
  name: 'Live list',
  description: 'Live description',
  creator: profile,
  labels: [],
  listItemCount: 2,
}
const packView = {
  cid,
  uri: packUri,
  creator: profile,
  labels: [label],
  list: {uri: listUri, listItemCount: 2},
  record: recordPack,
}
let mockQuery: {data?: unknown; isPending: boolean}
let mockProfile: unknown
let mockCreatorPending = false
let mockOpts: ModerationOpts | undefined
let mockStatus: string | undefined
const mockQueryArgs: unknown[] = []
type LinkProps = {
  children: React.ReactNode
  testID: string
  to: unknown
  label: string
}
const mockLink = jest.fn<void, [LinkProps]>()
jest.mock('#/state/queries/feedQueries', () => ({
  useFeedSourceInfoQuery: (arg: {uri: string}) => {
    mockQueryArgs.push(['feed', arg.uri])
    return mockQuery
  },
}))
jest.mock('#/state/queries/listQueries', () => ({
  useListQuery: (uri: string) => {
    mockQueryArgs.push(['list', uri])
    return mockQuery
  },
}))
jest.mock('#/state/queries/starterPackQueries', () => ({
  useStarterPackQuery: (arg: {uri: string}) => {
    mockQueryArgs.push(['pack', arg.uri])
    return mockQuery
  },
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (arg: {did?: string}) => {
    mockQueryArgs.push(['profile', arg.did])
    return {data: mockProfile, isPending: mockCreatorPending}
  },
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockOpts,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: {status: mockStatus}}),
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
const localMessages: Messages = {
  ...de,
  X7Sq89: [
    ['count', 'plural', {one: ['#', ' Konto'], other: ['#', ' Konten']}],
  ],
  QPEPqm: [
    ['accountCount', 'plural', {one: ['#', ' Konto'], other: ['#', ' Konten']}],
    ', ',
    ['feedCount', 'plural', {one: ['#', ' Kanal'], other: ['#', ' Kanäle']}],
  ],
  's/SxZ0': [
    ['accountCount', 'plural', {one: ['#', ' Konto'], other: ['#', ' Konten']}],
  ],
  'rdcL6/': [
    ['feedCount', 'plural', {one: ['#', ' Kanal'], other: ['#', ' Kanäle']}],
  ],
}
const local = setupI18n({locale: 'de', messages: {de: localMessages}})
const Wrapper = ({children}: {children: React.ReactNode}) => (
  <I18nProvider i18n={local}>{children}</I18nProvider>
)
type Report = Pick<tools.ozone.inbox.getReport.ReportView, 'subject' | 'record'>
it('uses the reported feed title and live description only for the matching revision', () => {
  const uri = new AtUri(feedUri)
  const report = {
    subject: {$type: 'com.atproto.repo.strongRef', uri: uri.toString(), cid},
    record: recordFeed,
  } as Report
  mockQuery = {data: {type: 'feed', view: feedView}, isPending: false}
  mockProfile = profile
  mockOpts = opts
  mockCreatorPending = false
  mockStatus = undefined
  mockQueryArgs.length = 0
  const current = render(<FeedSubjectPreview report={report} uri={uri} />, {
    wrapper: Wrapper,
  })
  expect(current.getByText(/Reported feed/)).toBeTruthy()
  expect(mockQueryArgs).toStrictEqual([
    ['feed', feedUri],
    ['profile', did],
  ])
  expect(current.getByText(/Live description/)).toBeTruthy()
  expect(mockLink).toHaveBeenLastCalledWith(
    expect.objectContaining({
      to: {screen: 'CustomFeed', params: {name: did, rkey: 'feed'}},
    }),
  )
  current.unmount()
  mockCreatorPending = true
  const waiting = render(<FeedSubjectPreview report={report} uri={uri} />, {
    wrapper: Wrapper,
  })
  expect(waiting.getByText('Loading')).toBeTruthy()
  expect(waiting.queryByTestId('moderationInboxFeedPreviewOpen')).toBeNull()
  waiting.unmount()
  mockCreatorPending = false
  mockQuery = {
    data: {type: 'feed', view: {...feedView, cid: otherCid}},
    isPending: false,
  }
  const newer = render(
    <FeedSubjectPreview report={report} uri={uri} allowReportRecordSnapshot />,
    {wrapper: Wrapper},
  )
  expect(newer.getByText(/Reported feed/)).toBeTruthy()
  expect(newer.queryByText(/Live description/)).toBeNull()
  expect(newer.queryByTestId('moderationInboxFeedPreviewOpen')).toBeNull()
  newer.unmount()
})
it('uses the independent provider for singular and plural list counts and suppresses disallowed links', () => {
  i18n.loadAndActivate({locale: 'en', messages: {}})
  const uri = new AtUri(listUri)
  const report = {
    subject: {$type: 'com.atproto.repo.strongRef', uri: uri.toString(), cid},
    record: recordList,
  } as Report
  mockProfile = profile
  mockOpts = opts
  mockCreatorPending = false
  mockStatus = undefined
  for (const count of [1, 2]) {
    mockQuery = {data: {...listView, listItemCount: count}, isPending: false}
    const result = render(<ListSubjectPreview report={report} uri={uri} />, {
      wrapper: Wrapper,
    })
    expect(result.getByText(count === 1 ? '1 Konto' : '2 Konten')).toBeTruthy()
    expect(mockLink).toHaveBeenLastCalledWith(
      expect.objectContaining({
        to: {screen: 'ProfileList', params: {name: did, rkey: 'list'}},
      }),
    )
    result.unmount()
  }
  mockStatus = 'takendown'
  const removed = render(<ListSubjectPreview report={report} uri={uri} />, {
    wrapper: Wrapper,
  })
  expect(removed.queryByTestId('moderationInboxListPreviewOpen')).toBeNull()
  removed.unmount()
})
it('preserves starter-pack label identity and both counts in one local plural descriptor', () => {
  const uri = new AtUri(packUri)
  const report = {
    subject: {$type: 'com.atproto.repo.strongRef', uri: uri.toString(), cid},
    record: recordPack,
  } as Report
  mockQuery = {data: packView, isPending: false}
  mockProfile = profile
  mockOpts = opts
  mockCreatorPending = false
  mockStatus = undefined
  const addLabel = jest.spyOn(ModerationDecision.prototype, 'addLabel')
  try {
    const result = render(
      <StarterPackSubjectPreview report={report} uri={uri} />,
      {wrapper: Wrapper},
    )
    expect(result.getByText('2 Konten, 1 Kanal')).toBeTruthy()
    expect(addLabel.mock.calls[0]?.[1]).toBe(label)
    expect(result.getByTestId('moderationInboxOpenStarterPack')).toBeTruthy()
    expect(mockLink).toHaveBeenLastCalledWith(
      expect.objectContaining({
        to: {screen: 'StarterPack', params: {name: did, rkey: 'pack'}},
      }),
    )
    result.unmount()
  } finally {
    addLabel.mockRestore()
  }
})
