import {type Client} from '@atproto/lex'
import {type ModerationOpts} from '@bsky/sdk/moderation'

import {type Notification, type UnreadCheck} from './types'

export function fetchUnreadCheckPage(input: {
  client: Client
  limit: number
  moderationOpts: ModerationOpts | undefined
}): Promise<{notifications: Notification[]}>

export function summarizeUnreadCheck(
  notifications: Notification[],
  requestedAt: number,
): UnreadCheck

export function markUnreadCheckSeen(
  check: UnreadCheck | undefined,
  seenAt: number,
): UnreadCheck | undefined

export function shouldFilterNotif(
  notification: Notification,
  moderationOpts: ModerationOpts | undefined,
): boolean
