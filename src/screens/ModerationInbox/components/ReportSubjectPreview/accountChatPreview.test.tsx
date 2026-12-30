import {type ModerationOpts} from '@bsky/sdk/moderation'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {type tools} from '#/lexicons'
import {type AccountPreview} from '../util/accountData'
import {AccountSubjectPreview} from './AccountSubjectPreview'
import {ChatSubjectPreview} from './ChatSubjectPreview'
let mockProfile: unknown
let mockOpts: ModerationOpts | undefined
let mockPending = false
let mockStatus: string | undefined
const mockAvatar = jest.fn<void, [unknown]>()
type LinkProps = {children: React.ReactNode; testID: string; to: unknown}
const mockLink = jest.fn<void, [LinkProps]>()
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: () => ({data: mockProfile, isPending: mockPending}),
}))
jest.mock('#/state/queries/starterPackQueries', () => ({
  useStarterPackQuery: () => ({}),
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
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (props: unknown) => {
    mockAvatar(props)
    return null
  },
}))
jest.mock('#/components/moderation/ContentHider', () => {
  const ContentHider = (props: {children: React.ReactNode}) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react')>('react').Fragment,
        null,
        props.children,
      )
  return {ContentHider, make: ContentHider}
})
const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const profile = {
  did,
  handle: 'alice.example',
  displayName: 'Alice ✅',
  avatar: 'https://example.test/a',
  createdAt: '2026-01-01T00:00:00.000Z',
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
const i18n = setupI18n({
  locale: 'de',
  messages: {
    de: {
      AeXO77: 'Konto',
      'tN+JuK': 'Beigetreten {createdAt}',
      boPdFh: 'Konto nicht verfügbar',
      Sj6G6f: 'Konto öffnen',
      '6I7cJR': 'Chat öffnen',
      xidgz7: 'Nachrichteninhalt fehlt.',
    },
  },
})
const Wrapper = ({children}: {children: React.ReactNode}) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
it('shows localized snapshot and live account previews without opening removed accounts', () => {
  const account: AccountPreview = {
    handle: 'snapshot.example',
    profile: {$type: 'app.bsky.actor.profile', displayName: 'Snapshot ✅'},
  }
  mockProfile = undefined
  mockOpts = undefined
  mockPending = true
  mockStatus = undefined
  const snapshot = render(
    <AccountSubjectPreview did={did} account={account} />,
    {wrapper: Wrapper},
  )
  expect(snapshot.getByText('Snapshot')).toBeTruthy()
  expect(snapshot.getByText(/snapshot.example/)).toBeTruthy()
  expect(snapshot.queryByText('Loading')).toBeNull()
  expect(snapshot.queryByTestId('moderationInboxAccountPreviewOpen')).toBeNull()
  snapshot.unmount()
  mockProfile = profile
  mockOpts = opts
  mockPending = false
  const live = render(<AccountSubjectPreview did={did} />, {wrapper: Wrapper})
  expect(live.getByText('Alice')).toBeTruthy()
  expect(live.getByText(/Beigetreten/)).toBeTruthy()
  expect(live.getByTestId('moderationInboxAccountPreviewOpen')).toBeTruthy()
  expect(mockAvatar).toHaveBeenLastCalledWith(
    expect.objectContaining({type: 'user', size: 40, avatar: profile.avatar}),
  )
  expect(mockLink).toHaveBeenLastCalledWith(
    expect.objectContaining({to: {screen: 'Profile', params: {name: did}}}),
  )
  live.unmount()
  mockStatus = 'takendown'
  const removed = render(<AccountSubjectPreview did={did} />, {
    wrapper: Wrapper,
  })
  expect(removed.queryByTestId('moderationInboxAccountPreviewOpen')).toBeNull()
  removed.unmount()
})
it('retains the chat metadata but hides unavailable or disallowed navigation', () => {
  mockProfile = profile
  mockOpts = opts
  mockPending = false
  mockStatus = undefined
  const report = {
    subject: {
      $type: 'chat.bsky.convo.defs#messageRef',
      convoId: 'conversation',
      messageId: 'message',
      did,
    },
    record: {},
  } as Pick<tools.ozone.inbox.getReport.ReportView, 'subject' | 'record'>
  const result = render(<ChatSubjectPreview report={report} />, {
    wrapper: Wrapper,
  })
  expect(result.getByText('Nachrichteninhalt fehlt.')).toBeTruthy()
  expect(result.getByTestId('moderationInboxChatPreviewOpen')).toBeTruthy()
  expect(mockLink).toHaveBeenLastCalledWith(
    expect.objectContaining({
      to: {
        screen: 'MessagesConversation',
        params: {conversation: 'conversation'},
      },
    }),
  )
  result.unmount()
  mockStatus = 'takendown'
  const removed = render(<ChatSubjectPreview report={report} />, {
    wrapper: Wrapper,
  })
  expect(removed.queryByTestId('moderationInboxChatPreviewOpen')).toBeNull()
  removed.unmount()
})
