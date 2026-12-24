@module("#/lib/hooks/useOTAUpdates")
external splash: [#light | #dark] => Bindings.ExpoUpdates.reloadScreen = "splash"

@get external errorMessage: Bindings.JsPromise.reason => string = "message"
type toastOptions = {@as("type") kind: [#error]}
@module("#/components/Toast") external showToast: (string, toastOptions) => unit = "show"

module Button = {
  type props = {
    label: string,
    disabled: bool,
    variant: [#solid],
    size: [#small],
    color: [#primary | #secondary_inverted],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}
