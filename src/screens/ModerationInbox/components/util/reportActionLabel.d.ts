import {type MessageDescriptor} from '@lingui/core'

import {type tools} from '#/lexicons'
type ReportResolutionOutcome = NonNullable<
  tools.ozone.inbox.getReport.$OutputBody['resolution']
>['outcome']
export function getReportActionLabel(props: {
  status: string
  lastActionTaken?: string
  resolutionOutcome?: ReportResolutionOutcome
}): MessageDescriptor | undefined
