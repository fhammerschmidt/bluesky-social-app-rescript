import {type DialogControlProps, useDialogControl} from '#/components/Dialog'
import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'

export {useDialogControl as usePromptControl}
export function VerificationRemovePrompt(props: {
  control: DialogControlProps
  profile: bsky.profile.AnyProfileView
  verifications: app.bsky.actor.defs.VerificationView[]
  onConfirm?: () => void
}): React.ReactNode
