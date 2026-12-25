module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
type props = {header: string, children?: React.element, date?: Date.t}

module Heading = {
  type props = {accessibilityRole: [#header], style: Style.t, children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "H1"
}

let \"ActionSummaryText" = React.component(({header, ?children, ?date}: props) => {
  let t = RescriptUi.useTheme()
  let {i18n} = Lingui.useLingui()
  <Bindings.NativeView style={Style.Array([RescriptUi.gapXs])}>
    <Heading
      accessibilityRole=#header
      style={Style.Array([RescriptUi.textXl, RescriptUi.fontSemiBold, RescriptUi.leadingTight])}
    >
      {React.string(header)}
    </Heading>
    {switch children {
    | Some(children) if Bindings.JsValue.isTruthy(children) =>
      <RescriptUi.Text
        style={Style.Array([RescriptUi.textMd, Style.Object(t.atoms.text_contrast_high)])}
      >
        {children}
      </RescriptUi.Text>
    | _ => React.null
    }}
    {switch date {
    | Some(date) if Bindings.JsValue.isTruthy(date) =>
      <RescriptUi.Text
        style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_medium)])}
      >
        {React.string(
          Lingui.dateTimeWithOptions(i18n, date, {dateStyle: #medium, timeStyle: #short}),
        )}
      </RescriptUi.Text>
    | _ => React.null
    }}
  </Bindings.NativeView>
})

let make = \"ActionSummaryText"
