import {type ComponentType} from 'react'

import {type tools} from '#/lexicons'
export const ReportedSubjectStatus: ComponentType<{
  report: Pick<
    tools.ozone.inbox.getReport.ReportView,
    'accountStatus' | 'subjectStatus'
  >
}>
export const make: typeof ReportedSubjectStatus
