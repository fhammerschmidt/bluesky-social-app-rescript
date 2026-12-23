module Style = Bindings.NativeStyle
module Ui = RescriptUi
module NativeInput = Bindings.NativeTextInput
module Ref = Bindings.ReactRef
module Root = TextFieldUi.Root

type props = dict<unknown>
@get external value: props => Nullable.t<string> = "value"
@get external label: props => Nullable.t<string> = "label"
@get external onClearText: props => option<unit => unit> = "onClearText"
@get external hotkey: props => option<bool> = "hotkey"
@get external inputRef: props => Ref.t<NativeInput.target> = "ref"

module Icon = TextFieldUi.Icon

module ClearButton = {
  type props = {
    testID: string,
    onPress: option<unit => unit>,
    label: string,
    hitSlop: Ui.hitSlop,
    size: [#tiny],
    shape: [#round],
    variant: [#ghost],
    color: [#secondary],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ClearIcon = {
  type props = {icon: TEMPLATE.icon, size: [#xs]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@module("#/state/events")
external listenFocusSearch: (unit => unit) => unit => unit = "listenFocusSearch"

@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/alf") @scope("atoms") external myAuto: Style.t = "my_auto"
@module("#/alf") @scope("atoms") external inset0: Style.t = "inset_0"
