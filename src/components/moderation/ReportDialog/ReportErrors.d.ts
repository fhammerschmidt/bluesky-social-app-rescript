export type ReportErrorKind =
  | 'account-takedown'
  | 'invalid-reason-type'
  | 'service-unavailable'
  | 'unexpected'

export type ReportErrorClassification = {
  kind: ReportErrorKind
  shouldReport: boolean
  fingerprint: string[]
  tags: Record<string, string | number>
}

export declare function classifyReportError(
  error: unknown,
): ReportErrorClassification
