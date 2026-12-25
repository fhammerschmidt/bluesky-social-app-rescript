module Style = Bindings.NativeStyle
type props = {style?: Style.t}
@get external styleValue: props => Style.t = "style"

let \"Divider" = React.component((props: props) => {
  let t = RescriptUi.useTheme()
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.wFull,
      RescriptUi.borderT,
      Style.Object(t.atoms.border_contrast_low),
      styleValue(props),
    ])}
  />
})

let make = \"Divider"
