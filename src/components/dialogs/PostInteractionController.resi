type props = {
  control: BadgeUi.dialogControl,
  postUri: string,
  rootPostUri: string,
  initialThreadgateView?: Threadgate.view,
}

type phase = [#waiting | #ready]

type state = {
  translate: Lingui.descriptor => string,
  phase: phase,
  isSaving: bool,
  isThreadgateOwnedByViewer: bool,
  postgateValue: PostgatePolicy.record,
  allowUIValue: array<ThreadgateTypes.setting>,
  setEditedPostgate: PostgatePolicy.record => unit,
  setEditedAllowUISettings: array<ThreadgateTypes.setting> => unit,
  onSave: unit => promise<unit>,
}

let useController: props => state
