import {type tools} from '#/lexicons'
export function ReportSubjectPreview(props: {
  report: Pick<
    tools.ozone.inbox.getReport.$OutputBody['report'],
    'subject' | 'record'
  >
  enforcement?: tools.ozone.inbox.defs.EnforcementView
  allowOwnRecordSnapshot?: boolean
  allowReportRecordSnapshot?: boolean
}): React.ReactElement
export const make: typeof ReportSubjectPreview
