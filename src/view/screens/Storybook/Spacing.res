module Style = NativeStyle
module Ui = RescriptUi

type props = {}

@react.componentWithProps
let make = (_: props) => {
  let theme = Ui.useTheme()
  let samples = [
    ("2xs (2px)", Ui.pt2xs),
    ("xs (4px)", Ui.ptXs),
    ("sm (8px)", Ui.ptSm),
    ("md (12px)", Ui.ptMd),
    ("lg (16px)", Ui.ptLg),
    ("xl (20px)", Ui.ptXl),
    ("2xl (24px)", Ui.pt2xl),
    ("3xl (28px)", Ui.pt3xl),
    ("4xl (32px)", Ui.pt4xl),
    ("5xl (40px)", Ui.pt5xl),
  ]
  <NativeView style={Style.Array([Ui.gapMd])}>
    {React.jsx(Typography.\"H1", {children: React.string("Spacing")})}
    {React.array(
      samples->Array.map(((label, padding)) =>
        <NativeView key=label style={Style.Array([Ui.flexRow, Ui.alignCenter])}>
          <Typography.TextView style={Style.Object(dict{"width": JsValue.toUnknown(80.)})}>
            {React.string(label)}
          </Typography.TextView>
          <NativeView
            style={Style.Array([Ui.flex1, padding, Style.Object(theme.atoms.bg_contrast_300)])}
          />
        </NativeView>
      ),
    )}
  </NativeView>
}

let \"Spacing" = make
