module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue

type props = {
  active: bool,
  activeLabel: string,
  inactiveLabel: string,
  activeIcon: TEMPLATE.icon,
  inactiveIcon: TEMPLATE.icon,
  onPress: unit => unit,
}

let \"ControlButton" = React.component((
  {active, activeLabel, inactiveLabel, activeIcon, inactiveIcon, onPress}: props,
) => {
  let t = RescriptUi.useTheme()
  <VideoEmbedUi.HoverButton
    accessibilityRole=#button
    accessibilityLabel={active ? activeLabel : inactiveLabel}
    accessibilityHint=""
    onPress
    style={Style.Array([
      RescriptUi.pXs,
      RescriptUi.roundedFull,
      RescriptUi.web(Style.Object(dict{"transition": JsValue.toUnknown("background-color 0.1s")})),
    ])}
    hoverStyle={Style.Object(
      dict{"backgroundColor": JsValue.toUnknown("rgba(255, 255, 255, 0.2)")},
    )}
  >
    {React.jsx(
      active ? activeIcon : inactiveIcon,
      dict{
        "fill": JsValue.toUnknown(t.palette->RescriptUi.white),
        "width": JsValue.toUnknown(20),
        "aria-hidden": JsValue.toUnknown(true),
      },
    )}
  </VideoEmbedUi.HoverButton>
})

let make = \"ControlButton"
