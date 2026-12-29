// The native emoji picker uses a different implementation. These web-only
// entrypoints intentionally throw if rendered on native, like the original.
let unavailable = () => JsExn.throw(JsError.make("EmojiPopup is not implemented on native"))

module RootView = {
  @react.componentWithProps
  let make = (_props: EmojiPickerTypes.rootProps) => unavailable()
}

module TriggerView = {
  @react.componentWithProps
  let make = (_props: MenuTypes.triggerProps) => unavailable()
}

module PickerView = {
  @react.componentWithProps
  let make = (_props: EmojiPickerTypes.pickerProps) => unavailable()
}

let \"Root" = RootView.make
let \"Trigger" = TriggerView.make
let \"Picker" = PickerView.make
