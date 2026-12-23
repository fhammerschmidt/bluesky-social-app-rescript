import type * as Dialog from '#/components/Dialog'
import type * as bsky from '#/types/bsky'

export function BotAccountAlert(props: {
  control: Dialog.DialogControlProps
  profile: bsky.profile.AnyProfileView
}): React.ReactElement
