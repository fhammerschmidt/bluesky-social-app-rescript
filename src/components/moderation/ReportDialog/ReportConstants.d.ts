import {type ParsedReportSubject} from '#/components/moderation/ReportDialog/types'
import {type com, type tools} from '#/lexicons'

export declare const DMCA_LINK: 'https://bsky.social/about/support/copyright'
export declare const SUPPORT_PAGE: 'https://bsky.social/about/support'
export declare const NCII_FORM: 'https://forms.bsky.app/f/ncii'
export declare const REPORT_MOD_TOOL_NAME: string
export declare const NEW_TO_OLD_REASON_MAPPING: Record<string, string>
export declare const NEW_TO_OLD_REASONS_MAP: Record<
  tools.ozone.report.defs.ReasonType,
  com.atproto.moderation.defs.ReasonType
>
export declare const OLD_TO_NEW_REASONS_MAP: Record<
  Exclude<
    com.atproto.moderation.defs.ReasonType,
    tools.ozone.report.defs.ReasonType
  >,
  tools.ozone.report.defs.ReasonType
>
export declare const OTHER_REPORT_REASONS: Set<tools.ozone.report.defs.ReasonType>
export declare const BSKY_LABELER_ONLY_REPORT_REASONS: Set<tools.ozone.report.defs.ReasonType>
export declare const BSKY_LABELER_ONLY_SUBJECT_TYPES: Set<
  ParsedReportSubject['type']
>
