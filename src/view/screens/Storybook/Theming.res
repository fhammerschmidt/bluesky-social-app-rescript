module Style = NativeStyle
module Ui = RescriptUi

type props = {}

@react.componentWithProps
let make = (_: props) => {
  let theme = Ui.useTheme()
  let backgrounds = [
    ("theme.atoms.bg", theme.atoms.bg),
    ("theme.atoms.bg_contrast_25", theme.atoms.bg_contrast_25),
    ("theme.atoms.bg_contrast_50", theme.atoms.bg_contrast_50),
    ("theme.atoms.bg_contrast_100", theme.atoms.bg_contrast_100),
    ("theme.atoms.bg_contrast_200", theme.atoms.bg_contrast_200),
    ("theme.atoms.bg_contrast_300", theme.atoms.bg_contrast_300),
  ]
  <NativeView style={Style.Array([Style.Object(theme.atoms.bg), Ui.gapLg, Ui.pXl])}>
    <StorybookPalette />
    <Typography.TextView style={Style.Array([Ui.fontSemiBold, Ui.ptXl, Ui.pxMd])}>
      {React.string("theme.atoms.text")}
    </Typography.TextView>
    <NativeView
      style={Style.Array([Ui.flex1, Style.Object(theme.atoms.border_contrast_high), Ui.borderT])}
    />
    <Typography.TextView
      style={Style.Array([Ui.fontSemiBold, Style.Object(theme.atoms.text_contrast_high), Ui.pxMd])}
    >
      {React.string("theme.atoms.text_contrast_high")}
    </Typography.TextView>
    <NativeView
      style={Style.Array([Ui.flex1, Style.Object(theme.atoms.border_contrast_medium), Ui.borderT])}
    />
    <Typography.TextView
      style={Style.Array([
        Ui.fontSemiBold,
        Style.Object(theme.atoms.text_contrast_medium),
        Ui.pxMd,
      ])}
    >
      {React.string("theme.atoms.text_contrast_medium")}
    </Typography.TextView>
    <NativeView
      style={Style.Array([Ui.flex1, Style.Object(theme.atoms.border_contrast_low), Ui.borderT])}
    />
    <Typography.TextView
      style={Style.Array([Ui.fontSemiBold, Style.Object(theme.atoms.text_contrast_low), Ui.pxMd])}
    >
      {React.string("theme.atoms.text_contrast_low")}
    </Typography.TextView>
    <NativeView
      style={Style.Array([Ui.flex1, Style.Object(theme.atoms.border_contrast_low), Ui.borderT])}
    />
    <NativeView style={Style.Array([Ui.wFull, Ui.gapMd])}>
      {React.array(
        backgrounds->Array.map(((label, background)) =>
          <NativeView
            key=label style={Style.Array([Style.Object(background), Ui.justifyCenter, Ui.pMd])}
          >
            <Typography.TextView>{React.string(label)}</Typography.TextView>
          </NativeView>
        ),
      )}
    </NativeView>
  </NativeView>
}

let \"Theming" = make
