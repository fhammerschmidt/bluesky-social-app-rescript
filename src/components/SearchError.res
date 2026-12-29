module Ui = RescriptUi
module Style = NativeStyle

@react.component
let make = (~title=?, ~children=?) => {
  let {gtMobile} = Ui.useBreakpoints()
  let theme = Ui.useTheme()
  <Layout.ContentView>
    <NativeView
      style={Style.Array([
        Ui.alignCenter,
        Ui.gap4xl,
        Ui.pxXl,
        Style.Object(dict{"paddingVertical": JsValue.toUnknown(150.)}),
      ])}
    >
      {React.jsx(
        SvgIconTimesLarge.\"TimesLarge_Stroke2_Corner0_Rounded",
        dict{
          "width": JsValue.toUnknown(32.),
          "style": JsValue.toUnknown(Style.Array([Style.Object(Ui.textContrastLow(theme.atoms))])),
        },
      )}
      <NativeView
        style={Style.Array([
          Ui.alignCenter,
          Style.Object(dict{"maxWidth": JsValue.toUnknown(gtMobile ? 394. : 294.)}),
          gtMobile ? Ui.gapMd : Ui.gapSm,
        ])}
      >
        <Typography
          style={Style.Array([Ui.fontSemiBold, Ui.textLg, Ui.textCenter, Ui.leadingSnug])}
        >
          {title->Option.map(React.string)->Option.getOr(React.null)}
        </Typography>
        {children->Option.getOr(React.null)}
      </NativeView>
    </NativeView>
  </Layout.ContentView>
}

let \"SearchError" = make
