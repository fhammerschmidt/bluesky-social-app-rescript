module ActionView = ToastPresentation.ActionView
let \"Action" = ActionView.make
module IconView = ToastPresentation.IconView
let \"Icon" = IconView.make
module TextView = ToastPresentation.TextView
let \"Text" = TextView.make
module ConfigView = ToastPresentation.ConfigView
let \"ToastConfigProvider" = ConfigView.make
module OuterView = ToastPresentation.OuterView

module Outlet = {
  @react.componentWithProps
  let make = (_: ToastTypes.outletProps) => {
    let offset = RescriptUi.padding(RescriptUi.pXl)
    <Sonner.WebOutlet
      position=#"bottom-left" gap={RescriptUi.gapValue(RescriptUi.gapSm)} offset mobileOffset=offset
    />
  }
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
  Sonner.webShow(element, ToastContent.options(fields, id, ~web=true))->ignore
}

let showText = (content, options) => show(React.string(content), Some(options))
