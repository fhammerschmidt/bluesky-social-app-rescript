import {type I18n} from '@lingui/core'

import {type chat} from '#/lexicons'
import type * as bsky from '#/types/bsky'
export type UserMessageInfo = {
  message: string | null
  sentAt: string
  reportableMessage?: chat.bsky.convo.defs.MessageView
  isBlockedMessage: boolean
}
export function isDidBlockedInConvo(props: {
  did: string | undefined
  members: chat.bsky.actor.defs.ProfileViewBasic[]
  primaryProfile?: bsky.profile.AnyProfileView
}): boolean
export function getMessageInfo(props: {
  convo: chat.bsky.convo.defs.ConvoView
  currentAccountDid: string | undefined
  primaryProfile?: bsky.profile.AnyProfileView
  i18n: I18n
}): UserMessageInfo | null
