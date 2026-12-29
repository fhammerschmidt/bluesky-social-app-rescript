module Style = NativeStyle

let useCardBackgroundColor = () => {
  let theme = RescriptUi.useTheme()
  let atom = RescriptUi.themeName(theme) === "light" ? theme.atoms.bg : theme.atoms.bg_contrast_25
  RescriptUi.backgroundColor(atom)
}

@react.component
let make = () => {
  let theme = RescriptUi.useTheme()
  switch RescriptUi.themeName(theme) {
  | "light" => React.null
  | name =>
    <NativeView
      pointerEvents=#none
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.inset0,
        Style.Object(theme.atoms.bg_contrast_25),
        Style.Object(dict{"opacity": JsValue.toUnknown(name === "dark" ? 0.6 : 0.8)}),
      ])}
    />
  }
}

let \"CardBackgroundTint" = make
