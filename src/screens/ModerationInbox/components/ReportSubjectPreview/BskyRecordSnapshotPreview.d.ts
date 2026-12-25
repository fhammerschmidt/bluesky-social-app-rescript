import {type AtUri} from '@atproto/syntax'

import {type com, type tools} from '#/lexicons'
export function BskyRecordSnapshotPreview(props: {
  report: Pick<
    tools.ozone.inbox.getReport.$OutputBody['report'],
    'subject' | 'record'
  >
  uri: AtUri
  subjectLabel: string
  liveLabels?: com.atproto.label.defs.Label[]
  liveCid?: string
}): React.ReactElement
export const make: typeof BskyRecordSnapshotPreview
