import {type $Typed} from '@atproto/lex'

import {
  type ParsedReportSubject,
  type ReportSubject,
} from '#/components/moderation/ReportDialog/types'
import {type com} from '#/lexicons'

export declare function parseReportSubject(
  subject: ReportSubject,
): ParsedReportSubject | undefined

/**
 * Every distinct record in `refs` that can be reported, in response order.
 *
 * `subject` is the exact ref to hand the dialog, so that it cannot reselect
 * another one. `parsedSubject` is what the dialog derives from it, e.g. for
 * its copy. A repeated URI keeps its first valid ref.
 */
export declare function getAssociatedReportSubjects(
  refs: readonly com.atproto.repo.strongRef.Main[] | undefined,
): {
  subject: $Typed<com.atproto.repo.strongRef.Main>
  parsedSubject: ParsedReportSubject
}[]
