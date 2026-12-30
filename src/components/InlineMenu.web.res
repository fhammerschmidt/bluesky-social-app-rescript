module Types = InlineMenuTypes
let useMenuControl = Menu.useMenuControl

module RootView = {
  let make = Menu.RootView.make
}

module TriggerView = {
  let make = Menu.TriggerView.make
}

module ItemView = {
  @module("#/components/Menu") external make: React.component<Types.itemProps> = "Item"
}

module ItemTextView = {
  @module("#/components/Menu") external make: React.component<Types.itemTextProps> = "ItemText"
}

module ItemIconView = {
  @module("#/components/Menu") external make: React.component<Types.itemIconProps> = "ItemIcon"
}

module ItemRadioView = {
  let make = Menu.ItemRadioView.make
}

module LabelTextView = {
  @module("#/components/Menu") external make: React.component<Types.labelProps> = "LabelText"
}

module DividerView = {
  type props = {}
  @module("#/components/Menu") external make: React.component<props> = "Divider"
}

module OuterView = {
  @react.componentWithProps
  let make = ({?children, ?style, ?showCancel, ?popover, ?onCloseAutoFocus}: Types.outerProps) => {
    let sections = InlineMenuSections.getSections(
      children,
      ~labelText=LabelTextView.make,
      ~divider=DividerView.make,
    )
    <InlineMenuSections.MenuOuter
      sections item=ItemView.make ?style ?showCancel ?popover ?onCloseAutoFocus
    />
  }
}

let \"Root" = RootView.make
let \"Trigger" = TriggerView.make
let \"Outer" = OuterView.make
let \"Item" = ItemView.make
let \"ItemText" = ItemTextView.make
let \"ItemIcon" = ItemIconView.make
let \"ItemRadio" = ItemRadioView.make
let \"LabelText" = LabelTextView.make
let \"Divider" = DividerView.make
