import {type MessageDescriptor} from '@lingui/core'

import {type tools} from '#/lexicons'
export function getNoticeLabels(
  data: tools.ozone.inbox.getActionedSubject.$OutputBody,
): {
  header: MessageDescriptor
  blockHeader: MessageDescriptor
  date: tools.ozone.inbox.defs.ActionView['createdAt'] | undefined
  appealResolved: boolean
  appealSummary: MessageDescriptor
}
