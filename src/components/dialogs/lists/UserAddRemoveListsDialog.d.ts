import {type DialogControlProps} from '#/components/Dialog'
import type * as bsky from '#/types/bsky'

export type UserAddRemoveListsDialogProps = {
  control: DialogControlProps
  profile: bsky.profile.AnyProfileView | undefined
  onAdd?: (listUri: string) => void
  onRemove?: (listUri: string) => void
}

export declare function UserAddRemoveListsDialog(
  props: UserAddRemoveListsDialogProps,
): React.ReactElement
