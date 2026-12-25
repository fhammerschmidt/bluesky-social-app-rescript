type props = {report: InboxModerationTypes.reportRow}

let \"YourReportRow" = React.component(({report}: props) => {
  let {i18n} = Bindings.Lingui.useLingui()
  let subjectLabel = UseReportSubjectLabel.useReportSubjectLabel(report.subject)
  let actionLabel = ReportActionLabel.getReportActionLabel({
    status: report.status,
    lastActionTaken: ?report.lastActionTaken,
  })
  <RescriptUi.LayoutCenter>
    <ReportRow
      subject=subjectLabel
      action=?{actionLabel->Option.map(Bindings.Lingui.translate(i18n, _))}
      date={Date.fromString(report.updatedAt)}
      to={PreviewContent.Route({
        screen: "ModerationInboxReportDetails",
        params: dict{
          "moderationService": Bindings.JsValue.toUnknown(report.src),
          "id": Bindings.JsValue.toUnknown(Float.toString(report.id)),
        },
      })}
      unread={!report.isRead}
    />
  </RescriptUi.LayoutCenter>
})

let make = \"YourReportRow"
