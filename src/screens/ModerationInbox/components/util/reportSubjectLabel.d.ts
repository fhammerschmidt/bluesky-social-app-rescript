import {type MessageDescriptor} from '@lingui/core'

import {type tools} from '#/lexicons'
export type ReportSubject =
  tools.ozone.inbox.getReport.$OutputBody['report']['subject']
export function getReportSubjectLabel(
  subject: ReportSubject,
  options?: {authorName?: string; starterPackName?: string},
): MessageDescriptor
