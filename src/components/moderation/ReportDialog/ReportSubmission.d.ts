import {type UseMutationResult} from '@tanstack/react-query'

import {type ReportState} from './ReportState'
import {type ParsedReportSubject} from './types'
export declare function useSubmitReportMutation(): UseMutationResult<
  void,
  Error,
  {
    subject: ParsedReportSubject
    state: ReportState
    videoTimestampSeconds?: number
  },
  unknown
>
