import {Text} from 'react-native'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render, screen} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {ActionSummaryText as Summary} from './ActionSummaryText'
import {ReportedSubjectStatus as Status} from './ReportedSubjectStatus'
import {getReportedSubjectStatusLabels} from './util/reportedSubjectStatusLabels'
const mockTheme = {
  atoms: {
    text_contrast_high: {color: '#345'},
    text_contrast_medium: {color: '#456'},
  },
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/components/Typography', () => {
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {Text, H1: Text}
})
beforeEach(() => i18n.loadAndActivate({locale: 'en', messages: {}}))
describe('inbox summary and status UI', () => {
  it('summary preserves date/time format and independent locale, optional child and accessibility role', () => {
    const locale = setupI18n({locale: 'de', messages: {de}})
    const date = new Date('2025-01-02T01:02:03Z')
    const a = render(
      <I18nProvider i18n={locale}>
        <Summary header="Summary" date={date}>
          <Text>Body</Text>
        </Summary>
      </I18nProvider>,
    )
    expect(screen.getByText('Summary').props.accessibilityRole).toBe('header')
    expect(screen.getByText('Body')).toBeTruthy()
    expect(
      screen.getByText(
        locale.date(date, {dateStyle: 'medium', timeStyle: 'short'}),
      ),
    ).toBeTruthy()
    a.unmount()
    render(
      <I18nProvider i18n={locale}>
        <Summary header="Empty" />
      </I18nProvider>,
    )
    expect(screen.queryByText('Body')).toBeNull()
    expect(
      screen.queryByText(
        locale.date(date, {dateStyle: 'medium', timeStyle: 'short'}),
      ),
    ).toBeNull()
  })
  it('reported status hides empty and translates each separate ordered status with the current provider', () => {
    const locale = setupI18n({locale: 'de', messages: {de}})
    const a = render(
      <I18nProvider i18n={locale}>
        <Status report={{}} />
      </I18nProvider>,
    )
    expect(
      screen.queryByTestId('moderationInboxReportedSubjectStatus'),
    ).toBeNull()
    a.unmount()
    const report = {
      accountStatus: {enforcement: 'suspended', hosting: 'deleted'},
      subjectStatus: {takendown: true, deleted: true},
    } as const
    render(
      <I18nProvider i18n={locale}>
        <Status report={report} />
      </I18nProvider>,
    )
    expect(
      screen.getByTestId('moderationInboxReportedSubjectStatus'),
    ).toBeTruthy()
    for (const label of getReportedSubjectStatusLabels(report))
      expect(screen.getByText(locale._(label))).toBeTruthy()
  })
})
