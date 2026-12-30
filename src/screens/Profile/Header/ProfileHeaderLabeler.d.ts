import {type ModerationOpts} from '@bsky/sdk/moderation'
import {type RichText as RichTextAPI} from '@bsky/sdk/richtext'

import {type Shadow} from '#/state/cache/types'
import {type app} from '#/lexicons'

interface Props {
  profile: app.bsky.actor.defs.ProfileViewDetailed
  labeler: app.bsky.labeler.defs.LabelerViewDetailed
  descriptionRT: RichTextAPI | null
  moderationOpts: ModerationOpts
  hideBackButton?: boolean
  isPlaceholderProfile?: boolean
}

export type LabelerButtonsProps = {
  profile: Shadow<app.bsky.actor.defs.ProfileViewDetailed>
  /** disable the subscribe button */
  minimal?: boolean
}

export function ProfileHeaderLabeler(props: Props): React.ReactNode
export function HeaderLabelerButtons(
  props: LabelerButtonsProps,
): React.ReactNode
