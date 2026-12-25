type props = {report: BskyRecordSnapshot.report}

let \"ChatSubjectPreview" = React.component(({report}: props) => {
  let {translate: l} = Lingui.useLingui()
  let title = UseReportSubjectLabel.useReportSubjectLabel(report.subject)
  let conversation =
    InboxModerationTypes.hasConvo(report.subject) &&
    typeof(JsObject.get(JsValue.toUnknown(report.subject), "convoId")) == #string
      ? Some(InboxModerationTypes.convoId(report.subject))
      : None
  let to = switch conversation {
  | Some(conversation) if JsValue.isTruthy(conversation) =>
    Some(
      PreviewContent.Route({
        screen: "MessagesConversation",
        params: dict{"conversation": JsValue.toUnknown(conversation)},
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
