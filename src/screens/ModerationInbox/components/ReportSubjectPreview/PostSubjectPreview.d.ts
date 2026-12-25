import {type AtUri} from '@atproto/syntax'

import {type tools} from '#/lexicons'
type Report = Pick<
  tools.ozone.inbox.getReport.$OutputBody['report'],
  'subject' | 'record'
>
export function PostSubjectPreview(props: {
  report: Report
  enforcement?: tools.ozone.inbox.defs.EnforcementView
  uri: AtUri
  subjectLabel: string
  allowOwnRecordSnapshot?: boolean
  allowReportRecordSnapshot?: boolean
}): React.ReactElement
export const make: typeof PostSubjectPreview
