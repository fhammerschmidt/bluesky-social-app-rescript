module Style = NativeStyle
module Ui = RescriptUi
module ActionView = ToastPresentation.ActionView
let \"Action" = ActionView.make
module IconView = ToastPresentation.IconView
let \"Icon" = IconView.make
module TextView = ToastPresentation.TextView
let \"Text" = TextView.make
module ConfigView = ToastPresentation.ConfigView
let \"ToastConfigProvider" = ConfigView.make

module OuterView = {
  @react.componentWithProps
  let make = ({children}: ToastTypes.children) =>
    <NativeView
      style={Style.Array([
        Ui.pxXl,
        Ui.wFull,
        Style.Object(
          dict{
            "maxWidth": JsValue.toUnknown(500.0 + Ui.spaceXl * 2.0),
            "alignSelf": JsValue.toUnknown("center"),
          },
        ),
      ])}
    >
      <ToastPresentation.OuterView>{children}</ToastPresentation.OuterView>
    </NativeView>
}

module Outlet = {
  @react.componentWithProps
  let make = (_: ToastTypes.outletProps) =>
    <Sonner.NativeOutlet pauseWhenPageIsHidden=true gap={Ui.gapValue(Ui.gapSm)} />
}

let \"Outer" = OuterView.make
let \"ToastOutlet" = Outlet.make
let \"DURATION" = ToastContent.duration
let api = ToastSonner.api

let show = (content, options: option<ToastTypes.options>) => {
  let options = options->Option.getOr({})
  let kind = options.kind->Option.getOr(#default)
  let fields = JsObject.omitBabelRest(options, ["type"])
  let id = Nanoid.nonSecure()
  let element = ToastContent.render(content, id, kind, OuterView.make)
  Sonner.custom(api, element, ToastContent.options(fields, id, ~web=false))->ignore
}

let showText = (content, options) => show(React.string(content), Some(options))
