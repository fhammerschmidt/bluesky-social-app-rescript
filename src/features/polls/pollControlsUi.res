module Style = Bindings.NativeStyle

type haptics
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"
@send external selection: haptics => unit = "selection"

module ToolbarButton = {
  type props = {
    testID: string,
    onPress: unit => unit,
    label: string,
    accessibilityHint: string,
    style: Style.t,
    variant: [#ghost],
    shape: [#round],
    color: [#primary],
    disabled: bool,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module SaveButton = {
  type props = {
    testID: string,
    label: string,
    size: [#large],
    color: [#primary],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module RadioItem = {
  type props = {
    key?: string,
    highlightRow: bool,
    name: string,
    label: string,
    children: SettingsScreenUi.Toggle.itemState => React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
}

module EndDatePicker = {
  type options = {skipped?: bool}
  type props = {value: Date.t, onChange: (Date.t, option<options>) => unit, minimumDate: Date.t}
  @module("#/features/polls/EndDatePicker") external make: React.component<props> = "EndDatePicker"
}

module Admonition = {
  type props = {@as("type") kind: [#error], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}
