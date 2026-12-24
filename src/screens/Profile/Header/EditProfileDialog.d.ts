import type * as Dialog from '#/components/Dialog'
import {type app} from '#/lexicons'
export function EditProfileDialog(props: {
  profile: app.bsky.actor.defs.ProfileViewDetailed
  control: Dialog.DialogControlProps
  onUpdate?: () => void
}): React.ReactElement
