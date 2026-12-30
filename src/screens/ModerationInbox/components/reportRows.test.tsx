import {Text} from 'react-native'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {type tools} from '#/lexicons'
import {ContentBlock as Block} from './ContentBlock'
import {ReportActionSummary as Action} from './ReportActionSummary'
import {ReportRow as Row} from './ReportRow'
import {SubjectPreview as Preview} from './SubjectPreview'
import {YourReportRow as Your} from './YourReportRow'

type LinkProps = {
  children: React.ReactNode
  to: unknown
  hoverStyle: unknown
  style: unknown[]
}
type InlineProps = {children: React.ReactNode; label: string; to: string}
const mockLink = jest.fn<void, [LinkProps]>()
const mockInline = jest.fn<void, [InlineProps]>()
const mockTheme = {
  atoms: {
    bg: {backgroundColor: 'white'},
    bg_contrast_low: {backgroundColor: '#eee'},
    bg_contrast_25: {backgroundColor: '#ddd'},
    bg_contrast_50: {backgroundColor: '#ccc'},
    border_contrast_low: {borderColor: '#aaa'},
    text_contrast_high: {color: '#111'},
    text_contrast_medium: {color: '#333'},
  },
  palette: {primary_25: '#fef', primary_50: '#fdd', primary_500: '#d33'},
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/components/Typography', () => {
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {Text, H1: Text, H2: Text}
})
jest.mock('#/components/Layout', () => ({
  Center:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/Link', () => ({
  Link: (props: LinkProps) => {
    mockLink(props)
    return jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').View,
        null,
        props.children,
      )
  },
  InlineLinkText: (props: InlineProps) => {
    mockInline(props)
    return jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').Text,
        null,
        props.children,
      )
  },
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: () => ({data: undefined}),
}))
jest.mock('#/state/queries/starterPackQueries', () => ({
  useStarterPackQuery: () => ({data: undefined}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => undefined,
}))
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
const date = new Date('2025-01-02T12:00:00Z')
const route = {
  screen: 'ModerationInboxReportDetails',
  params: {id: '4294967297', moderationService: 'did:plc:abc'},
} as const
beforeEach(() => i18n.loadAndActivate({locale: 'en', messages: {}}))
it('preserves date range formatting, unread style, link target and exact year cutoff', () => {
  jest.useFakeTimers().setSystemTime(new Date('2024-02-29T12:00:00'))
  try {
    const local = locales[1]
    const dateEnd = new Date('2021-08-03T13:00:00')
    for (const [date, year] of [
      [new Date('2023-02-28T11:59:59'), 'numeric'],
      [new Date('2023-02-28T12:00:00'), undefined],
    ] as const) {
      const props = {
        subject: 'Alice',
        date,
        dateEnd,
        unread: true,
        action: 'Action',
        dateLabel: 'Posted',
        to: route,
      }
      const result = render(
        <I18nProvider i18n={local}>
          <Row {...props} />
        </I18nProvider>,
      )
      const format = (d: Date) =>
        local.date(d, {month: 'short', day: 'numeric', year})
      expect(
        result.getByText('Posted ' + format(date) + ' – ' + format(dateEnd)),
      ).toBeTruthy()
      expect(mockLink.mock.lastCall?.[0].to).toBe(route)
      expect(mockLink.mock.lastCall?.[0].hoverStyle).toEqual({
        backgroundColor: mockTheme.palette.primary_50,
      })
      expect(mockLink.mock.lastCall?.[0].style.at(-1)).toEqual({
        backgroundColor: mockTheme.palette.primary_25,
      })
      result.unmount()
    }
    const result = render(
      <I18nProvider i18n={local}>
        <Row subject="Alice" date={date} to={route} />
      </I18nProvider>,
    )
    expect(mockLink.mock.lastCall?.[0].hoverStyle).toBe(
      mockTheme.atoms.bg_contrast_25,
    )
    expect(mockLink.mock.lastCall?.[0].style.at(-1)).toStrictEqual({
      backgroundColor: undefined,
    })
    result.unmount()
  } finally {
    jest.useRealTimers()
  }
})
it('uses the independent current provider for rich resolution and exact date precedence', () => {
  const local = locales[1]
  const translate = local._.bind(local)
  const report = {
    subject: {
      uri: 'at://did:plc:abcdefghijklmnopqrstuvwx/app.bsky.feed.post/a',
    },
    status: 'pending',
    createdAt: '2026-01-01T04:05:06Z',
    updatedAt: '2026-02-02T04:05:06Z',
  }
  type Props = tools.ozone.inbox.getReport.$OutputBody
  const cases = [
    {report, resolution: undefined},
    {
      report: {...report, status: 'resolved'},
      resolution: {outcome: 'noAction', resolvedAt: '2026-03-04T05:06:07Z'},
    },
  ] as Props[]
  for (const [i, props] of cases.entries()) {
    const result = render(
      <I18nProvider i18n={local}>
        <Action {...props} />
      </I18nProvider>,
    )
    expect(
      result.getByText(
        local.date(
          new Date(i === 0 ? report.createdAt : '2026-03-04T05:06:07Z'),
          {dateStyle: 'medium', timeStyle: 'short'},
        ),
      ),
    ).toBeTruthy()
    expect(mockInline.mock.lastCall?.[0].label).toBe(translate('d6O2Sd'))
    expect(mockInline.mock.lastCall?.[0].to).toContain('community')
    result.unmount()
  }
})
it('preserves the placeholder accessibility and content header', () => {
  const local = locales[1]
  const result = render(
    <I18nProvider i18n={local}>
      <Preview />
    </I18nProvider>,
  )
  expect(
    result.UNSAFE_getByProps({importantForAccessibility: 'no-hide-descendants'})
      .props.accessibilityElementsHidden,
  ).toBe(true)
  result.unmount()
  const block = render(
    <Block header="Header">
      <Text>Body</Text>
    </Block>,
  )
  expect(block.getByText('Header').props.accessibilityRole).toBe('header')
  expect(block.getByText('Body')).toBeTruthy()
})
it('retains the original decimal ID beyond signed and unsigned 32-bit limits', () => {
  const report: tools.ozone.inbox.listReports.$OutputBody['reports'][number] = {
    id: 4294967297,
    src: 'did:plc:abc',
    isRead: false,
    status: 'pending',
    subject: {
      $type: 'com.atproto.admin.defs#repoRef',
      did: 'did:plc:abcdefghijklmnopqrstuvwx',
    },
    createdAt: '2026-01-01T04:05:06Z',
    reasonType: 'com.atproto.moderation.defs#reasonOther',
    updatedAt: '2026-01-02T04:05:06Z',
  }
  const result = render(
    <I18nProvider i18n={locales[1]}>
      <Your report={report} />
    </I18nProvider>,
  )
  expect(mockLink.mock.lastCall?.[0].to).toStrictEqual({
    screen: 'ModerationInboxReportDetails',
    params: {id: '4294967297', moderationService: report.src},
  })
  result.unmount()
})
