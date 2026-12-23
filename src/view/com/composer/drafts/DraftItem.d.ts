// Temporary TypeScript boundary until remaining callers move to ReScript.
import {type DraftSummary} from './state/schema'
export function DraftItem(props: {
  draft: DraftSummary
  onSelect: (draft: DraftSummary) => void
  onDelete: (draft: DraftSummary) => void
}): React.JSX.Element
