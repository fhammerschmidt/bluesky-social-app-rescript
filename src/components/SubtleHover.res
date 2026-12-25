module Style = Bindings.NativeStyle

@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/env") external isWebTouchDevice: bool = "IS_WEB_TOUCH_DEVICE"
type props = {style?: Style.t, hover: bool, web?: bool, native?: bool}
@get external rawStyle: props => Style.t = "style"

let \"SubtleHover" = React.component((props: props) => {
  let {hover, ?web, ?native} = props
  let t = RescriptUi.useTheme()
  let opacity = switch RescriptUi.themeName(t) {
  | "dark" => Some(0.4)
  | "dim" => Some(0.45)
  | "light" => Some(0.5)
  | _ => None
  }
  let element =
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.inset0,
        RescriptUi.pointerEventsNone,
        RescriptUi.transitionOpacity,
        Style.Object(RescriptUi.bgContrast50(t.atoms)),
        rawStyle(props),
        // Keep Safari's hover overlay on its own GPU layer to avoid layout shift.
        RescriptUi.web(Style.Object(dict{"willChange": Bindings.JsValue.toUnknown("opacity")})),
        Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(hover ? opacity : Some(0.0))}),
      ])}
    />
  if isWeb && web->Option.getOr(true) {
    isWebTouchDevice ? React.null : element
  } else if isNative && native->Option.getOr(false) {
    element
  } else {
    React.null
  }
})

let make = \"SubtleHover"
