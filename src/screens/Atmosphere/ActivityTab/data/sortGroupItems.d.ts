import {type ModerationOpts} from '@bsky/sdk/moderation'

import {type ActivityGroupItem} from './rows'
export function sortGroupItems<
  T extends Pick<ActivityGroupItem, 'content' | 'moderation'>,
>(items: T[], moderationOpts: ModerationOpts): T[]
