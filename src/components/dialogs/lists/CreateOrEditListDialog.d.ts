import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'

export type InitialListValues = {
  name?: string
  description?: string
  avatar?: string
}

export declare function CreateOrEditListDialog(props: {
  control: DialogControlProps
  list?: app.bsky.graph.defs.ListView
  purpose?: app.bsky.graph.defs.ListPurpose
  onSave?: (uri: string) => void
  initialValues?: InitialListValues
}): React.ReactElement
