import {type CommonNavigationDestination} from '#/lib/routes/types'

export type ModerationPushPayload = {
  reason: 'moderation-inbox'
  version: '1'
  recipientDid: string
  serviceDid: string
} & (
  | {section: 'reports'; reportId: string}
  | {section: 'subjects'; subject: string}
  | {section: 'accountStatus'}
)

export function parseModerationPush(
  value: unknown,
): ModerationPushPayload | null
export function moderationPushDestination(
  payload: ModerationPushPayload,
): CommonNavigationDestination
