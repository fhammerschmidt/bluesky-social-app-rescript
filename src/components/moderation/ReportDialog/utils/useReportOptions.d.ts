import {type tools} from '#/lexicons'
export type ReportCategory =
  | 'childSafety'
  | 'violencePhysicalHarm'
  | 'sexualAdultContent'
  | 'harassmentHate'
  | 'misleading'
  | 'ruleBreaking'
  | 'selfHarm'
  | 'other'
export type ReportCategoryConfig = {
  key: ReportCategory
  title: string
  description: string
  options: ReportOption[]
}
export type ReportOption = {
  title: string
  reason: tools.ozone.report.defs.ReasonType
}
export function useReportOptions(): {
  categories: ReportCategoryConfig[]
  getCategory(reasonName: ReportCategory): ReportCategoryConfig
}
