// Temporary TypeScript boundary until remaining callers move to ReScript.
import {type DraftSummary} from './state/schema'
export function DraftsButton(props: {
  onSelectDraft: (draft: DraftSummary) => void
  onSaveDraft: () => Promise<{success: boolean}>
  onDiscard: () => void
  isEmpty: boolean
  isDirty: boolean
  isEditingDraft: boolean
  isSaving: boolean
  canSaveDraft: boolean
  hasPoll: boolean
  textLength: number
}): React.JSX.Element
