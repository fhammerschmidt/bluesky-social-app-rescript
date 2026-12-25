import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {type tools} from '#/lexicons'
import {ReportSubjectPreview} from '../ReportSubjectPreview'
let mockAccount: unknown
let mockHasSession: boolean
const mockCapture = jest.fn<void, [string, unknown]>()
type LinkProps = {children: React.ReactNode; testID: string; to: unknown}
const mockLink = jest.fn<void, [LinkProps]>()
const mockRender = (kind: string, props: unknown) => {
  mockCapture(kind, props)
  const React = jest.requireActual<typeof import('react')>('react')
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return React.createElement(Text, null, kind)
}
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount, hasSession: mockHasSession}),
}))
jest.mock(
  '#/screens/ModerationInbox/components/hooks/useReportSubjectLabel',
  () => ({useReportSubjectLabel: () => 'Subject'}),
)
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: () => ({})}),
  useTheme: () => ({atoms: {bg: {}, border_contrast_low: {}}}),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Button', () => ({
  ButtonText:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/moderation/ContentHider', () => {
  const ContentHider = () => null
  return {ContentHider, make: ContentHider}
})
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
jest.mock('./ChatSubjectPreview', () => {
  const C = (props: unknown) => mockRender('chat', props)
  return {ChatSubjectPreview: C, make: C}
})
jest.mock('./AccountSubjectPreview', () => {
  const C = (props: unknown) => mockRender('account', props)
  return {AccountSubjectPreview: C, make: C}
})
jest.mock('./PostSubjectPreview', () => {
  const C = (props: unknown) => mockRender('post', props)
  return {PostSubjectPreview: C, make: C}
})
jest.mock('./FeedSubjectPreview', () => {
  const C = (props: unknown) => mockRender('feed', props)
  return {FeedSubjectPreview: C, make: C}
})
jest.mock('./ListSubjectPreview', () => {
  const C = (props: unknown) => mockRender('list', props)
  return {ListSubjectPreview: C, make: C}
})
jest.mock('./StarterPackSubjectPreview', () => {
  const C = (props: unknown) => mockRender('starterPack', props)
  return {StarterPackSubjectPreview: C, make: C}
})
jest.mock('./StatusSubjectPreview', () => {
  const C = (props: unknown) => mockRender('status', props)
  return {StatusSubjectPreview: C, make: C}
})
jest.mock('./AtmosphereSubjectPreview', () => {
  const C = (props: unknown) => mockRender('atmosphere', props)
  return {AtmosphereSubjectPreview: C, make: C}
})
const local = setupI18n({locale: 'de', messages: {de}})
const Wrapper = ({children}: {children: React.ReactNode}) => (
  <I18nProvider i18n={local}>{children}</I18nProvider>
)
type Report = Pick<tools.ozone.inbox.getReport.ReportView, 'subject' | 'record'>
const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const cid = 'bafyreif5n5m2ol4zppdwjwfcq36xsoqoxn2k2bnaineijucvhkpmh6of2q'
const profile = {$type: 'app.bsky.actor.profile', displayName: 'Snapshot'}
it('prioritizes conversation subjects and forwards raw report and post snapshot flags', () => {
  mockAccount = {did}
  mockHasSession = true
  const postUri = `at://${did}/app.bsky.feed.post/example`
  const chat = {
    subject: {convoId: 'conversation', did, uri: postUri},
    record: {},
  } as unknown as Report
  const chatResult = render(<ReportSubjectPreview report={chat} />, {
    wrapper: Wrapper,
  })
  expect(mockCapture).toHaveBeenLastCalledWith(
    'chat',
    expect.objectContaining({report: chat}),
  )
  chatResult.unmount()
  const report = {
    subject: {$type: 'com.atproto.repo.strongRef', uri: postUri, cid},
    record: {},
  } as Report
  const enforcement = {
    state: 'removed',
  } as tools.ozone.inbox.defs.EnforcementView
  const postResult = render(
    <ReportSubjectPreview
      report={report}
      enforcement={enforcement}
      allowOwnRecordSnapshot
      allowReportRecordSnapshot
    />,
    {wrapper: Wrapper},
  )
  expect(mockCapture).toHaveBeenLastCalledWith(
    'post',
    expect.objectContaining({
      report,
      enforcement,
      allowOwnRecordSnapshot: true,
      allowReportRecordSnapshot: true,
    }),
  )
  const child = mockCapture.mock.calls.at(-1)?.[1]
  if (typeof child === 'object' && child !== null && 'report' in child)
    expect(child.report).toBe(report)
  else throw new Error('Expected the original report')
  postResult.unmount()
})
it('passes an account snapshot only for the signed-in owner', () => {
  const report = {
    subject: {did},
    record: {},
    account: {handle: 'snapshot.example', profile},
  } as unknown as Report
  mockHasSession = true
  mockAccount = {did}
  const owner = render(
    <ReportSubjectPreview report={report} allowOwnRecordSnapshot />,
    {wrapper: Wrapper},
  )
  expect(mockCapture).toHaveBeenLastCalledWith('account', {
    did,
    account: {handle: 'snapshot.example', profile},
  })
  owner.unmount()
  mockAccount = {did: 'did:plc:other'}
  const other = render(
    <ReportSubjectPreview report={report} allowOwnRecordSnapshot />,
    {wrapper: Wrapper},
  )
  expect(mockCapture).toHaveBeenLastCalledWith('account', {
    did,
    account: undefined,
  })
  other.unmount()
})
it('keeps the existing fallback profile route and suppresses it for a taken-down account', () => {
  const report = {
    subject: {did, uri: `at://${did}/com.example.unknown/example`},
    record: {},
  } as unknown as Report
  mockHasSession = true
  mockAccount = {did}
  const result = render(<ReportSubjectPreview report={report} />, {
    wrapper: Wrapper,
  })
  expect(result.getByTestId('moderationInboxOpenContent')).toBeTruthy()
  expect(mockLink).toHaveBeenLastCalledWith(
    expect.objectContaining({to: {screen: 'Profile', params: {name: did}}}),
  )
  result.unmount()
  mockAccount = {did, status: 'takendown'}
  const removed = render(<ReportSubjectPreview report={report} />, {
    wrapper: Wrapper,
  })
  expect(removed.queryByTestId('moderationInboxOpenContent')).toBeNull()
  removed.unmount()
})
