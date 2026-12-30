import {type ParsedReportSubject} from './types'
export declare function useCopyForSubject(subject: ParsedReportSubject): {
  title: string
  subtitle: string
}
export declare function useGetCopyForSubject(): (
  subject: ParsedReportSubject,
) => {title: string; subtitle: string}
