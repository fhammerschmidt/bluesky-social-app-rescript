import {type AtUri} from '@atproto/syntax'

import {type tools} from '#/lexicons'
export function StarterPackSubjectPreview(props: {
  report: Pick<
    tools.ozone.inbox.getReport.$OutputBody['report'],
    'subject' | 'record'
  >
  uri: AtUri
  allowReportRecordSnapshot?: boolean
}): React.ReactElement
export const make: typeof StarterPackSubjectPreview
