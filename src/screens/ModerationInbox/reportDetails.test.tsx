import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, render, renderHook} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {useReportOptions as Options} from '#/components/moderation/ReportDialog/utils/useReportOptions'
import {com, tools} from '#/lexicons'
import {ModerationInboxReportDetailsScreen as Port} from './Report'
const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const mockEvents: unknown[] = []
let mockHasSession = true
let mockQuery: {
  data?: unknown
  isError: boolean
  error?: unknown
  refetch: () => Promise<unknown>
}
let mockLabeler: unknown
let mockModeration: unknown
const mockMarkSeen = (input: unknown) => mockEvents.push(['seen', input])
const mockAx = {
  metric: (name: string, props: unknown) => mockEvents.push([name, props]),
}
const mockTheme = {
  atoms: {
    text_contrast_medium: {color: '#333'},
    text_contrast_high: {color: '#111'},
  },
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockHasSession}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/state/queries/labeler', () => ({
  useLabelerInfoQuery: (opts: unknown) => {
    mockEvents.push(['labeler', opts])
    return {data: mockLabeler}
  },
}))
jest.mock('#/state/queries/moderationInboxQueries', () => ({
  useModerationInboxReportQuery: (opts: unknown) => {
    mockEvents.push(['query', opts])
    return mockQuery
  },
  useUpdateModerationInboxSeenMutation: (opts: unknown) => {
    mockEvents.push(['seen-options', opts])
    return {mutate: mockMarkSeen}
  },
  isReportNotFound: (error: unknown) => {
    mockEvents.push(['match', error])
    return error === 'NotFound'
  },
}))
jest.mock('#/lib/xrpcErrorPolicy', () => ({
  matchXrpcError: (error: unknown) => {
    mockEvents.push(['match', error])
    return error === 'NotFound' ? 'NotFound' : undefined
  },
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (error: unknown) => String(error),
}))
jest.mock('#/lib/moderation', () => ({
  isAppLabeler: (did: string) => did === 'did:plc:abcdefghijklmnopqrstuvwx',
}))
jest.mock('@react-navigation/native', () => ({
  useFocusEffect: (effect: () => void) =>
    jest.requireActual<typeof import('react')>('react').useEffect(() => {
      effect()
    }, [effect]),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Layout', () => {
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Screen: View,
    Content: View,
    Header: {
      Outer: View,
      BackButton: View,
      Content: View,
      TitleText: Text,
      SubtitleText: View,
      Slot: View,
    },
  }
})
jest.mock('#/view/screens/NotFound', () => ({
  NotFoundScreen: () =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').View,
        {testID: 'not-found'},
      ),
}))
jest.mock('#/components/Loader', () => ({
  Loader: (p: object) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').View,
        {...p, testID: 'loader'},
      ),
}))
jest.mock('#/view/com/util/error/ErrorMessage', () => ({
  ErrorMessage: (p: {message: string; onPressTryAgain: () => void}) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native')
          .Pressable,
        {onPress: p.onPressTryAgain, testID: 'error'},
        jest
          .requireActual<typeof import('react')>('react')
          .createElement(
            jest.requireActual<typeof import('react-native')>('react-native')
              .Text,
            null,
            p.message,
          ),
      ),
}))
jest.mock('./components/ReportActionSummary', () => {
  const ReportActionSummary = (p: object) => {
    mockEvents.push(['summary', p])
    return null
  }
  return {ReportActionSummary, make: ReportActionSummary}
})
jest.mock('./components/ReportedSubjectStatus', () => {
  const ReportedSubjectStatus = (p: object) => {
    mockEvents.push(['status', p])
    return null
  }
  return {ReportedSubjectStatus, make: ReportedSubjectStatus}
})
jest.mock('./components/ReportSubjectPreview', () => {
  const ReportSubjectPreview = (p: object) => {
    mockEvents.push(['preview', p])
    return null
  }
  return {ReportSubjectPreview, make: ReportSubjectPreview}
})
jest.mock('./components/ContentBlock', () => {
  const ContentBlock = (p: {children: React.ReactNode; header: string}) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').View,
        null,
        jest
          .requireActual<typeof import('react')>('react')
          .createElement(
            jest.requireActual<typeof import('react-native')>('react-native')
              .Text,
            null,
            p.header,
          ),
        p.children,
      )
  return {ContentBlock, make: ContentBlock}
})
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
const wrapper = (local = locales[0]) =>
  function LocalWrapper({children}: {children: React.ReactNode}) {
    return <I18nProvider i18n={local}>{children}</I18nProvider>
  }
const refetch = () => {
  mockEvents.push('refetch')
  return Promise.resolve(undefined)
}
beforeEach(() => {
  i18n.loadAndActivate({locale: 'en', messages: {}})
  mockHasSession = true
  mockLabeler = undefined
  mockModeration = undefined
  mockEvents.length = 0
  mockQuery = {isError: false, refetch}
})
type Props = React.ComponentProps<typeof Port>
const route = (moderationService: unknown, id: string) =>
  ({route: {params: {moderationService, id}}}) as Props
it('retains all 8 ordered report categories, all 39 actual SDK options and referential identity', () => {
  const local = locales[1]
  const r = renderHook(Options, {wrapper: wrapper(local)})
  const options = r.result.current
  expect(options.categories.map(category => category.key)).toEqual([
    'misleading',
    'sexualAdultContent',
    'harassmentHate',
    'violencePhysicalHarm',
    'childSafety',
    'selfHarm',
    'ruleBreaking',
    'other',
  ])
  expect(options.categories.flatMap(c => c.options)).toHaveLength(39)
  for (const category of options.categories)
    expect(options.getCategory(category.key)).toBe(category)
  r.rerender(undefined)
  expect(r.result.current).toBe(options)
  r.unmount()
})
it('validates exact safe integer route ID before focus activity and retains error/refetch', () => {
  mockQuery = {isError: true, error: 'Network', refetch}
  const result = render(<Port {...route(did, '9007199254740992')} />, {
    wrapper: wrapper(),
  })
  expect(result.getByTestId('not-found')).toBeTruthy()
  expect(mockEvents).toContainEqual([
    'query',
    {moderationService: did, id: undefined},
  ])
  expect(mockEvents).not.toContainEqual(['moderation:inbox:viewReport', {}])
  result.unmount()
  mockEvents.length = 0
  const valid = render(<Port {...route(did, '4294967297')} />, {
    wrapper: wrapper(),
  })
  expect(mockEvents).toContainEqual([
    'query',
    {moderationService: did, id: 4294967297},
  ])
  expect(mockEvents).toContainEqual(['moderation:inbox:viewReport', {}])
  fireEvent.press(valid.getByTestId('error'))
  expect(mockEvents).toContain('refetch')
  valid.unmount()
})
it('matches legacy spam, fallback reason and raw report prop shape when details are present', () => {
  for (const [reasonType, expected] of [
    [com.atproto.moderation.defs.reasonSpam.value, 'Spam'],
    [com.atproto.moderation.defs.reasonViolation.value, 'Breaking site rules'],
    [tools.ozone.report.defs.reasonAppeal.value, 'Appeal'],
    ['unknown', 'Unknown report reason'],
  ]) {
    const report = {
      id: 1,
      src: did,
      subject: {did},
      status: 'pending',
      createdAt: 'date',
      updatedAt: 'date',
      reasonType,
      reason: 'A note',
    }
    const resolution = {outcome: 'noAction'}
    mockQuery = {isError: false, refetch, data: {report, resolution}}
    mockEvents.length = 0
    const result = render(<Port {...route(did, '1')} />, {wrapper: wrapper()})
    expect(result.getByText(expected)).toBeTruthy()
    expect(mockEvents).toContainEqual(['seen', {sections: ['reports']}])
    expect(mockEvents).toContainEqual([
      'preview',
      {report, allowReportRecordSnapshot: true},
    ])
    expect(mockEvents).toContainEqual(['summary', {report, resolution}])
    expect(mockEvents).toContainEqual(['status', {report}])
    result.unmount()
  }
})
