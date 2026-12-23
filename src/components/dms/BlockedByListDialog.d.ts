import {type ModerationCause} from '@bsky/sdk/moderation'

import {type DialogControlProps} from '#/components/Dialog'
export function BlockedByListDialog(props: {
  control: DialogControlProps
  listBlocks: ModerationCause[]
}): React.ReactNode
