import {type ReactNode} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'
export function StepProfiles(props: {
  moderationOpts: ModerationOpts
  optedOutDids: Set<string>
}): ReactNode
