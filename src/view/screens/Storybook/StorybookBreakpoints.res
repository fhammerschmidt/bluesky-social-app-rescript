module Style = NativeStyle
module Ui = RescriptUi

type props = {}

@react.componentWithProps
let make = (_: props) => {
  let theme = Ui.useTheme()
  let breakpoints = Breakpoints.useBreakpoints()
  let label = switch breakpoints.activeBreakpoint {
  | Some(#gtTablet) => "desktop"
  | Some(#gtMobile) => "tablet"
  | _ => "mobile"
  }
  <NativeView>
    {React.jsx(
      Typography.\"H3",
      {style: Style.Array([Ui.pbMd]), children: React.string("Breakpoint Debugger")},
    )}
    <Typography.TextView style={Style.Array([Ui.pbMd])}>
      {React.string("Current breakpoint: ")}
      <Typography.TextView>{React.string(label)}</Typography.TextView>
    </Typography.TextView>
    <Typography.TextView
      style={Style.Array([
        Ui.pMd,
        Style.Object(theme.atoms.bg_contrast_100),
        Style.Object(dict{"fontFamily": JsValue.toUnknown("monospace")}),
      ])}
    >
      {React.string(JsObject.stringifyPretty(breakpoints, 2))}
    </Typography.TextView>
  </NativeView>
}

let \"Breakpoints" = make
