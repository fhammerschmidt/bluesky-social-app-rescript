module Lingui = Bindings.Lingui
type props = {report: BskyRecordSnapshot.report}
@get external convoId: InboxModerationTypes.subject => string = "convoId"

let \"ChatSubjectPreview" = React.component(({report}: props) => {
  let {translate: l} = Lingui.useLingui()
  let title = UseReportSubjectLabel.useReportSubjectLabel(report.subject)
  let conversation =
    InboxModerationTypes.hasConvo(report.subject) &&
    typeof(Bindings.JsObject.get(Bindings.JsValue.toUnknown(report.subject), "convoId")) == #string
      ? Some(convoId(report.subject))
      : None
  let to = switch conversation {
  | Some(conversation) if Bindings.JsValue.isTruthy(conversation) =>
    Some(
      PreviewContent.Route({
        screen: "MessagesConversation",
        params: dict{"conversation": Bindings.JsValue.toUnknown(conversation)},
      }),
    )
  | _ => None
  }
  <PreviewContent
    testID="moderationInboxChatPreview"
    title
    metadataText={[l(Lingui.msgTag`Message content is not included in this report.`)]}
    to=?to
    moderation=Nullable.undefined
    openLabel={l(Lingui.msgTag`Open chat`)}
  />
})

let make = \"ChatSubjectPreview"
