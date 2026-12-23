// Temporary TypeScript boundary until remaining callers move to ReScript.
import {type DialogControlProps} from '#/components/Dialog'
import {type DraftSummary} from './state/schema'
export function DraftsListDialog(props: {
  control: DialogControlProps
  onSelectDraft: (draft: DraftSummary) => void
}): React.JSX.Element
