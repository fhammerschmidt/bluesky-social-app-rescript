type saveResult = {success: bool}

type props = {
  onSelectDraft: DraftTypes.summary => unit,
  onSaveDraft: unit => promise<saveResult>,
  onDiscard: unit => unit,
  isEmpty: bool,
  isDirty: bool,
  isEditingDraft: bool,
  isSaving: bool,
  canSaveDraft: bool,
  hasPoll: bool,
  textLength: float,
}

let \"DraftsButton": React.component<props>
let make: React.component<props>
