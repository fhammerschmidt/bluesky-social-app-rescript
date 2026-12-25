module AtUri = RescriptAtproto.AtUri
module Types = InboxModerationTypes
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {
  report: BskyRecordSnapshot.report,
  enforcement?: Types.enforcement,
  allowOwnRecordSnapshot?: bool,
  allowReportRecordSnapshot?: bool,
}

let getSubjectLink = subject => {
  if (
    Types.hasConvo(subject) &&
    typeof(Bindings.JsObject.get(Bindings.JsValue.toUnknown(subject), "convoId")) == #string
  ) {
    Bindings.JsValue.isTruthy(Types.convoId(subject))
      ? Some(
          PreviewContent.Route({
            screen: "MessagesConversation",
            params: dict{"conversation": Bindings.JsValue.toUnknown(Types.convoId(subject))},
          }),
        )
      : None
  } else if (
    Types.hasDid(subject) &&
    typeof(Bindings.JsObject.get(Bindings.JsValue.toUnknown(subject), "did")) == #string
  ) {
    Some(
      PreviewContent.Route({
        screen: "Profile",
        params: dict{"name": Bindings.JsValue.toUnknown(Types.did(subject))},
      }),
    )
  } else {
    switch Types.parsedUri(subject) {
    | Some(uri) =>
      let name = AtUri.host(uri)
      let rkey = AtUri.rkey(uri)
      let params = dict{
        "name": Bindings.JsValue.toUnknown(name),
        "rkey": Bindings.JsValue.toUnknown(rkey),
      }
      switch AtUri.collection(uri) {
      | "app.bsky.feed.post" => Some(PreviewContent.Route({screen: "PostThread", params}))
      | "app.bsky.graph.list" => Some(PreviewContent.Route({screen: "ProfileList", params}))
      | "app.bsky.feed.generator" => Some(PreviewContent.Route({screen: "CustomFeed", params}))
      | "app.bsky.graph.starterpack" => Some(PreviewContent.Route({screen: "StarterPack", params}))
      | "app.bsky.actor.status" =>
        Some(
          PreviewContent.Route({
            screen: "Profile",
            params: dict{"name": Bindings.JsValue.toUnknown(name)},
          }),
        )
      | _ => None
      }
    | _ => None
    }
  }
}

@get external rawEnforcement: props => Nullable.t<Types.enforcement> = "enforcement"

let \"ReportSubjectPreview" = React.component((props: props) => {
  let {report, ?allowOwnRecordSnapshot, ?allowReportRecordSnapshot} = props
  let enforcement = rawEnforcement(props)
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let session = BadgeUi.useSession()
  let currentAccount = BadgeUi.currentAccount(session)
  let hasSession = session.hasSession
  let subjectLabel = UseReportSubjectLabel.useReportSubjectLabel(report.subject)
  let uri = Types.parsedUri(report.subject)
  let to = getSubjectLink(report.subject)
  let openLabel = Types.hasConvo(report.subject)
    ? l(Lingui.msgTag`Open chat`)
    : l(Lingui.msgTag`Open content`)
  let allowOwnRecordSnapshot = allowOwnRecordSnapshot->Option.getOr(false)
  let allowReportRecordSnapshot = allowReportRecordSnapshot->Option.getOr(false)
  let fallback = () => <>
    <RescriptUi.Text emoji=true style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold])}>
      {React.string(subjectLabel)}
    </RescriptUi.Text>
    <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
      {Lingui.trans(Lingui.msgTag`Content unavailable`)}
    </RescriptUi.Text>
    {switch to {
    | Some(to) if currentAccount->Option.flatMap(BadgeUi.accountStatus) !== Some("takendown") =>
      <Bindings.NativeView style={Style.Array([RescriptUi.alignStart])}>
        <PreviewContent.OpenLink
          testID="moderationInboxOpenContent" to label=openLabel size=#tiny color=#secondary
        >
          <ModerationDialogUi.ButtonText>{React.string(openLabel)}</ModerationDialogUi.ButtonText>
        </PreviewContent.OpenLink>
      </Bindings.NativeView>
    | _ => React.null
    }}
  </>
  let preview = if Types.hasConvo(report.subject) {
    <ChatSubjectPreview report />
  } else if (
    Option.isNone(uri) &&
    Types.hasDid(report.subject) &&
    typeof(Bindings.JsObject.get(Bindings.JsValue.toUnknown(report.subject), "did")) == #string
  ) {
    let did = Types.did(report.subject)
    let account =
      allowOwnRecordSnapshot &&
      hasSession &&
      Some(Types.did(report.subject)) === currentAccount->Option.map(account => account.did)
        ? AccountData.getAccountPreview(Bindings.JsValue.toUnknown(report))
        : None
    <AccountSubjectPreview did account=?account />
  } else {
    switch uri {
    | Some(uri) =>
      switch AtUri.collection(uri) {
      | "app.bsky.feed.post" =>
        <PostSubjectPreview
          report enforcement uri subjectLabel allowOwnRecordSnapshot allowReportRecordSnapshot
        />
      | "app.bsky.graph.starterpack" =>
        <StarterPackSubjectPreview report uri allowReportRecordSnapshot />
      | "app.bsky.feed.generator" => <FeedSubjectPreview report uri allowReportRecordSnapshot />
      | "app.bsky.graph.list" => <ListSubjectPreview report uri allowReportRecordSnapshot />
      | "app.bsky.actor.status" => <StatusSubjectPreview report uri allowReportRecordSnapshot />
      | "site.standard.document"
      | "site.standard.publication"
      | "place.stream.livestream"
      | "social.grain.gallery" =>
        <AtmosphereSubjectPreview report uri subjectLabel />
      | _ => fallback()
      }
    | _ => fallback()
    }
  }
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.pLg,
      RescriptUi.gapSm,
      RescriptUi.roundedMd,
      RescriptUi.border,
      Style.Object(t.atoms.bg),
      Style.Object(t.atoms.border_contrast_low),
    ])}
  >
    {preview}
  </Bindings.NativeView>
})

let make = \"ReportSubjectPreview"
