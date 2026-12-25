import {type MessageDescriptor} from '@lingui/core'

import {type tools} from '#/lexicons'
export function getReportedSubjectStatusLabels(
  report: Pick<
    tools.ozone.inbox.getReport.ReportView,
    'accountStatus' | 'subjectStatus'
  >,
): MessageDescriptor[]
