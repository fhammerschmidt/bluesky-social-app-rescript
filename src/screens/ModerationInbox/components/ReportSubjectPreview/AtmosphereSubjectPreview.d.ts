import {type AtUri} from '@atproto/syntax'

import {type tools} from '#/lexicons'
export function AtmosphereSubjectPreview(props: {
  report: Pick<
    tools.ozone.inbox.getReport.$OutputBody['report'],
    'subject' | 'record'
  >
  uri: AtUri
  subjectLabel: string
}): React.ReactElement
export const make: typeof AtmosphereSubjectPreview
