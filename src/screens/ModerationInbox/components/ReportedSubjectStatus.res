module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
type props = {report: InboxModerationTypes.reportStatus}

let \"ReportedSubjectStatus" = React.component(({report}: props) => {
  let t = RescriptUi.useTheme()
  let {i18n} = Lingui.useLingui()
  let labels = ReportedSubjectStatusLabels.getReportedSubjectStatusLabels(report)
  if Array.length(labels) == 0 {
    React.null
  } else {
    <Bindings.NativeView
      testID="moderationInboxReportedSubjectStatus" style={Style.Array([RescriptUi.gap2xs])}
    >
      <RescriptUi.Text
        style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_high)])}
      >
        {Lingui.trans(Lingui.msgTag`Current status:`)}
      </RescriptUi.Text>
      {React.array(
        labels->Array.map(label =>
          React.jsxKeyed(
            RescriptUi.Text.make,
            {
              style: Style.Array([RescriptUi.textMd]),
              children: React.string(Lingui.translate(i18n, label)),
            },
            ~key=Lingui.id(label),
            (),
          )
        ),
      )}
    </Bindings.NativeView>
  }
})

let make = \"ReportedSubjectStatus"
