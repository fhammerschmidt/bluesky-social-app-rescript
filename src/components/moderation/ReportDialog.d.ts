import {type ReactElement} from 'react'

import {type useGlobalDialogsControlContext} from '#/components/dialogs/GlobalDialogControls'
import {type ReportDialogProps, type ReportSubject} from './ReportDialog/types'
export {
  useCopyForSubject,
  useGetCopyForSubject,
} from './ReportDialog/ReportCopy'
export {type ReportSubject} from './ReportDialog/types'
export {
  getAssociatedReportSubjects,
  parseReportSubject,
} from './ReportDialog/utils/parseReportSubject'
export {useDialogControl as useReportDialogControl} from '#/components/Dialog'
export declare function useGlobalReportDialogControl(): ReturnType<
  typeof useGlobalDialogsControlContext
>['reportDialogControl']
export declare function GlobalReportDialog(): ReactElement
export declare function ReportDialog(
  props: Omit<ReportDialogProps, 'subject'> & {subject?: ReportSubject},
): ReactElement
