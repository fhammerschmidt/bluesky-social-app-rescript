module Lingui = Bindings.Lingui
module Types = InboxModerationTypes

let getReportedSubjectStatusLabels = ({accountStatus, subjectStatus}: Types.reportStatus) => {
  let labels = []
  let account = accountStatus->Nullable.toOption
  let enforcement = account->Option.flatMap(account => account.Types.enforcement->Nullable.toOption)
  let hosting = () => account->Option.flatMap(account => account.Types.hosting->Nullable.toOption)
  let firstHosting = hosting()
  if enforcement === Some("takendown") || firstHosting === Some("takendown") {
    labels->Array.push(Lingui.msgTag`Account taken down`)->ignore
  }
  if enforcement === Some("suspended") || firstHosting === Some("suspended") {
    labels->Array.push(Lingui.msgTag`Account suspended`)->ignore
  }
  if hosting() === Some("deleted") {
    labels->Array.push(Lingui.msgTag`Account deleted`)->ignore
  } else if hosting() === Some("deactivated") {
    labels->Array.push(Lingui.msgTag`Account deactivated`)->ignore
  }
  let subject = subjectStatus->Nullable.toOption
  if subject->Option.map(value => value.Types.takendown)->Bindings.JsValue.isTruthy {
    labels->Array.push(Lingui.msgTag`Content taken down by moderation`)->ignore
  }
  if subject->Option.map(value => value.Types.deleted)->Bindings.JsValue.isTruthy {
    labels->Array.push(Lingui.msgTag`Content deleted`)->ignore
  }
  labels
}
