let useContextMenuControl: unit => DialogTypes.control

module ProviderView: {
  let make: React.component<ContextMenuProvider.props>
}

module RootView: {
  let make: React.component<MenuTypes.rootProps>
}

module TriggerView: {
  let make: React.component<ContextMenuTypes.triggerProps>
}

module Auxiliary: {
  let make: React.component<ContextMenuTypes.auxiliaryProps>
}

module OuterView: {
  let make: React.component<ContextMenuTypes.outerProps>
}

module ItemView: {
  let make: React.component<ContextMenuTypes.itemProps>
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

module LabelTextView: {
  let make: React.component<MenuTypes.labelProps>
}

module DividerView: {
  let make: React.component<Menu.DividerView.props>
}

let \"Provider": React.component<ContextMenuProvider.props>
let \"Root": React.component<MenuTypes.rootProps>
let \"Trigger": React.component<ContextMenuTypes.triggerProps>
let \"AuxiliaryView": React.component<ContextMenuTypes.auxiliaryProps>
let \"Outer": React.component<ContextMenuTypes.outerProps>
let \"Item": React.component<ContextMenuTypes.itemProps>
let \"ItemText": React.component<MenuTypes.itemTextProps>
let \"ItemIcon": React.component<MenuTypes.itemIconProps>
let \"ItemRadio": React.component<MenuTypes.itemRadioProps>
let \"LabelText": React.component<MenuTypes.labelProps>
let \"Divider": React.component<Menu.DividerView.props>
