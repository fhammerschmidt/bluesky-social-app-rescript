import {type ModerationDecision} from '@bsky/sdk/moderation'

import {type app} from '#/lexicons'
import {type Colors} from './StoryMediaModel'
export interface StoryMediaProps {
  embed: NonNullable<app.bsky.feed.defs.PostView['embed']>
  moderation: ModerationDecision | undefined
  colors: Colors
}
export function StoryMedia(props: StoryMediaProps): React.ReactNode
export const make: typeof StoryMedia
