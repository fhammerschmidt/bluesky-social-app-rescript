import {type I18n} from '@lingui/core'

import {type chat} from '#/lexicons'
import type * as bsky from '#/types/bsky'
export type UserReactionInfo = {
  message: string
  createdAt: string
  isBlocked: boolean
}
export function getReactionInfo(props: {
  convo: chat.bsky.convo.defs.ConvoView
  currentAccountDid: string | undefined
  primaryProfile?: bsky.profile.AnyProfileView
  i18n: I18n
}): UserReactionInfo | null
