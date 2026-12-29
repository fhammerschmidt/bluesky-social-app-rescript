module Style = NativeStyle
module Ui = RescriptUi

type props = {}

@react.componentWithProps
let make = (_: props) => {
  let theme = Ui.useTheme()
  let shadows = [
    ("shadow_sm", theme.atoms.shadow_sm),
    ("shadow_md", theme.atoms.shadow_md),
    ("shadow_lg", theme.atoms.shadow_lg),
  ]
  <NativeView style={Style.Array([Ui.gapMd])}>
    {React.jsx(Typography.\"H1", {children: React.string("Shadows")})}
    <NativeView style={Style.Array([Ui.flexRow, Ui.gap5xl])}>
      {React.array(
        shadows->Array.map(((label, shadow)) =>
          <NativeView
            key=label
            style={Style.Array([
              Ui.flex1,
              Ui.justifyCenter,
              Ui.pxLg,
              Ui.py2xl,
              Style.Object(theme.atoms.bg),
              Style.Object(shadow),
            ])}
          >
            <Typography.TextView>{React.string(label)}</Typography.TextView>
          </NativeView>
        ),
      )}
    </NativeView>
  </NativeView>
}

let \"Shadows" = make
