module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module Types = InboxModerationTypes
type props = {report: Types.reportSummary, resolution: Nullable.t<Types.resolution>}
@module("#/lib/constants") @scope("webLinks") external community: string = "community"

let \"ReportActionSummary" = React.component(({report, resolution}: props) => {
  let {i18n, translate: l} = Lingui.useLingui()
  let isPost =
    Types.parsedUri(report.subject)
    ->Option.map(uri => RescriptAtproto.AtUri.collection(uri) == "app.bsky.feed.post")
    ->Option.getOr(false)
  let outcome = resolution->Nullable.toOption->Option.map(resolution => resolution.outcome)
  let action = resolution->Nullable.toOption->Option.flatMap(resolution => resolution.actionTaken)
  let noAction = outcome === Some("noAction")
  let restored =
    !noAction && (action === Some("contentRestored") || action === Some("accountRestored"))
  let actionTaken =
    !noAction && !restored && (outcome === Some("actionTaken") || Bindings.JsValue.isTruthy(action))
  let actionLabel = ReportActionLabel.getReportActionLabel({
    status: report.status,
    lastActionTaken: ?action,
    resolutionOutcome: ?outcome,
  })
  let header = actionLabel->Option.map(Lingui.translate(i18n, _))
  let date = Date.fromString(
    switch resolution
    ->Nullable.toOption
    ->Option.flatMap(resolution => resolution.resolvedAt->Nullable.toOption) {
    | Some(date) => date
    | None => report.status == "resolved" ? report.updatedAt : report.createdAt
    },
  )
  switch header {
  | Some(header) if Bindings.JsValue.isTruthy(header) =>
    let message = if report.status == "pending" && !Bindings.JsValue.isTruthy(resolution) {
      Lingui.msg({
        message: "Thanks for your report. We’ll look into it and take action in accordance with our <0>Community Guidelines</0>.",
      })
    } else if restored && action === Some("accountRestored") {
      Lingui.msg({
        message: "The account you reported has been restored after another review. You can mute or block it if you’d rather not see its content. Read our <0>Community Guidelines</0>.",
      })
    } else if restored {
      Lingui.msg({
        message: "The content you reported has been restored after another review. If you’d rather not see it, you can mute or block the account. Read our <0>Community Guidelines</0>.",
      })
    } else if isPost && noAction {
      Lingui.msg({
        message: "We reviewed your report and found that this doesn’t break our rules. You can mute or block the account if you’d rather not see the post. Read our <0>Community Guidelines</0>.",
      })
    } else if noAction {
      Lingui.msg({
        message: "We reviewed your report and found that this doesn’t break our rules. Read our <0>Community Guidelines</0>.",
      })
    } else if isPost && actionTaken {
      Lingui.msg({
        message: "Thanks for helping keep Bluesky safe. This post violated our <0>Community Guidelines</0>.",
      })
    } else if actionTaken {
      Lingui.msg({
        message: "Thanks for helping keep Bluesky safe. We reviewed your report and took action. Read our <0>Community Guidelines</0>.",
      })
    } else {
      Lingui.msg({message: "Your report has been resolved. Read our <0>Community Guidelines</0>."})
    }
    let link =
      <ModerationDialogUi.InlineLinkText
        to=community
        label={l(Lingui.msgTag`Read our Community Guidelines`)}
        style={Style.Array([RescriptUi.textMd])}
      />
    <ActionSummaryText header date>
      {Lingui.transWithComponents(message, dict{"0": link})}
    </ActionSummaryText>
  | _ => React.null
  }
})

let make = \"ReportActionSummary"
