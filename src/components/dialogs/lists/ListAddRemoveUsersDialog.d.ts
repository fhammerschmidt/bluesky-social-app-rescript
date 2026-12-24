import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'

export declare function ListAddRemoveUsersDialog(props: {
  control: DialogControlProps
  list: app.bsky.graph.defs.ListView
  onChange?: (
    type: 'add' | 'remove',
    profile: bsky.profile.AnyProfileView,
  ) => void | undefined
}): React.JSX.Element

export {ListAddRemoveUsersDialog as make}
