import type {ModerationOpts} from '@bsky/sdk/moderation'
import type {Context, ReactNode} from 'react'
export const moderationOptsContext: Context<ModerationOpts | undefined>
export const moderationOptsOverrideContext: Context<ModerationOpts | undefined>
export function Provider(props: {children?: ReactNode}): ReactNode
export function useModerationOpts(): ModerationOpts | undefined
