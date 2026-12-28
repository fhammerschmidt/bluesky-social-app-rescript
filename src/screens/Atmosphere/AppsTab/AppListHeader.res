@react.component
let make = (~title) => {
  let theme = RescriptUi.useTheme()
  <RescriptUi.Text
    role=#heading
    ariaLevel=2
    numberOfLines=1.0
    style={NativeStyle.Array([
      RescriptUi.pxLg,
      RescriptUi.textXl,
      RescriptUi.fontBold,
      RescriptUi.leadingSnug,
      NativeStyle.Object(theme.atoms.text),
    ])}
  >
    {React.string(title)}
  </RescriptUi.Text>
}
