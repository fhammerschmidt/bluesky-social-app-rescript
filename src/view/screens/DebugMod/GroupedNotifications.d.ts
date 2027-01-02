import {type JSX} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'

import {type app} from '#/lexicons'

export type LabelTarget = 'account' | 'profile' | 'post' | 'embed'
type PostView = app.bsky.feed.defs.PostView

export declare function GroupedNotifications(props: {
  /**
   * The scenario's target account, with its account or profile labels, and
   * blocked, muted or followed as the scenario says.
   */
  profile: app.bsky.actor.defs.ProfileViewBasic
  /**
   * A post by the target, with the scenario's post or embed labels.
   */
  post: PostView
  moderationOpts: ModerationOpts
  /**
   * Unset for block and mute scenarios, which only apply to the target.
   */
  labelTarget: LabelTarget | undefined
  label: string
  isSelfLabel: boolean
}): JSX.Element
