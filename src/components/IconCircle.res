module Style = Bindings.NativeStyle

type size = [#"2xs" | #xs | #sm | #md | #lg | #xl | #"2xl" | #"3xl" | #"4xl"]
type props = {icon: TEMPLATE.icon, size?: size, style?: Style.t, iconStyle?: Style.t}
@get external viewStyle: props => Style.t = "style"
@get external iconStyle: props => Style.t = "iconStyle"

let \"IconCircle" = React.component((props: props) => {
  let {icon, ?size} = props
  let size = size->Option.getOr(#xl)
  let theme = RescriptUi.useTheme()
  let diameter = size == #lg ? 52 : 64
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.justifyCenter,
      RescriptUi.alignCenter,
      RescriptUi.roundedFull,
      Style.Object(
        dict{
          "width": Bindings.JsValue.toUnknown(diameter),
          "height": Bindings.JsValue.toUnknown(diameter),
          "backgroundColor": Bindings.JsValue.toUnknown(theme.palette.primary_50),
        },
      ),
      viewStyle(props),
    ])}
  >
    {React.jsx(
      icon,
      dict{
        "size": Bindings.JsValue.toUnknown(size),
        "style": Bindings.JsValue.toUnknown(
          Style.Array([
            Style.Object(dict{"color": Bindings.JsValue.toUnknown(theme.palette.primary_500)}),
            iconStyle(props),
          ]),
        ),
      },
    )}
  </Bindings.NativeView>
})

let make = \"IconCircle"
