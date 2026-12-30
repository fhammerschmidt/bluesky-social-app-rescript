import {
  type ReportCategoryConfig,
  type ReportOption,
} from '#/components/moderation/ReportDialog/utils/useReportOptions'
import {type app} from '#/lexicons'

export type NciiQualification = {
  isDepicted?: boolean
}

export type ReportState = {
  selectedCategory?: ReportCategoryConfig
  selectedOption?: ReportOption
  selectedLabeler?: app.bsky.labeler.defs.LabelerViewDetailed
  details?: string
  detailsOpen: boolean
  activeStepIndex1: number
  error?: string
  /**
   * Whether to attach how far the viewer had watched to the report. Only
   * offered for posts with a video.
   */
  includeVideoTimestamp: boolean
  /**
   * Present while the selected reason is NCII. Tracks the answer to the
   * qualifying question that determines whether the report should go through
   * the external NCII report form instead of in-app submission.
   */
  ncii?: NciiQualification
}

/**
 * Resolves the NCII qualifying question into an outcome. The depicted person
 * (or their authorized representative) is directed to the external NCII
 * report form; everyone else proceeds with the normal in-app submission.
 */
export declare function getNciiQualificationOutcome(
  ncii?: NciiQualification,
): 'pending' | 'externalForm' | 'inApp' | undefined

export type ReportAction =
  | {
      type: 'selectCategory'
      option: ReportCategoryConfig
      otherOption: ReportOption
    }
  | {
      type: 'clearCategory'
    }
  | {
      type: 'selectOption'
      option: ReportOption
    }
  | {
      type: 'clearOption'
    }
  | {
      type: 'answerNciiQuestion'
      question: keyof NciiQualification
      answer: boolean
    }
  | {
      type: 'selectLabeler'
      labeler: app.bsky.labeler.defs.LabelerViewDetailed
    }
  | {
      type: 'clearLabeler'
    }
  | {
      type: 'setDetails'
      details: string
    }
  | {
      type: 'setError'
      error: string
    }
  | {
      type: 'clearError'
    }
  | {
      type: 'showDetails'
    }
  | {
      type: 'setIncludeVideoTimestamp'
      include: boolean
    }

export declare const initialState: ReportState
export declare function reducer(
  state: ReportState,
  action: ReportAction,
): ReportState
