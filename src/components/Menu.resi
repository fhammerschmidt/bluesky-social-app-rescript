let useMenuControl: unit => DialogTypes.control
let useMenuContext: unit => MenuTypes.context

module RootView: {
  let make: React.component<MenuTypes.rootProps>
}

module TriggerView: {
  let make: React.component<MenuTypes.triggerProps>
}

module OuterView: {
  let make: React.component<MenuTypes.outerProps>
}

module ItemView: {
  let make: React.component<MenuTypes.itemProps>
}

module ItemTextView: {
  let make: React.component<MenuTypes.itemTextProps>
}

module ItemIconView: {
  let make: React.component<MenuTypes.itemIconProps>
}

module ItemRadioView: {
  let make: React.component<MenuTypes.itemRadioProps>
}

module ContainerItemView: {
  let make: React.component<MenuTypes.containerItemProps>
}

module LabelTextView: {
  let make: React.component<MenuTypes.labelProps>
}

module GroupView: {
  let make: React.component<MenuTypes.groupProps>
}

module DividerView: {
  type props = {}
  let make: React.component<props>
}

let \"Root": React.component<MenuTypes.rootProps>
let \"Trigger": React.component<MenuTypes.triggerProps>
let \"Outer": React.component<MenuTypes.outerProps>
let \"Item": React.component<MenuTypes.itemProps>
let \"ItemText": React.component<MenuTypes.itemTextProps>
let \"ItemIcon": React.component<MenuTypes.itemIconProps>
let \"ItemRadio": React.component<MenuTypes.itemRadioProps>
let \"ContainerItem": React.component<MenuTypes.containerItemProps>
let \"LabelText": React.component<MenuTypes.labelProps>
let \"Group": React.component<MenuTypes.groupProps>
let \"Divider": React.component<DividerView.props>
