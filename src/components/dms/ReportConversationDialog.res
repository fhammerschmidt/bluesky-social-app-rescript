type props = {
  control: BadgeUi.dialogControl,
  convoId: string,
  did: string,
  onAfterSubmit?: GlobalDialogControls.submitted => unit,
}

@react.componentWithProps
let make = ({control, convoId, did, ?onAfterSubmit}: props) =>
  <ReportDialog control subject={ReportSubject.convo(~convoId, ~did)} ?onAfterSubmit />

let \"ReportConversationDialog" = make
