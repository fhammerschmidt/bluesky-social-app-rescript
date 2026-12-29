let useMenuControl: unit => DialogTypes.control

module RootView: {
  let make: React.component<InlineMenuTypes.rootProps>
}

module TriggerView: {
  let make: React.component<InlineMenuTypes.triggerProps>
}

module OuterView: {
  let make: React.component<InlineMenuTypes.outerProps>
}

module ItemView: {
  let make: React.component<InlineMenuTypes.itemProps>
}

module ItemTextView: {
  let make: React.component<InlineMenuTypes.itemTextProps>
}

module ItemIconView: {
  let make: React.component<InlineMenuTypes.itemIconProps>
}

module ItemRadioView: {
  let make: React.component<InlineMenuTypes.itemRadioProps>
}

module LabelTextView: {
  let make: React.component<InlineMenuTypes.labelProps>
}

module DividerView: {
  type props = {}
  let make: React.component<props>
}

let \"Root": React.component<InlineMenuTypes.rootProps>
let \"Trigger": React.component<InlineMenuTypes.triggerProps>
let \"Outer": React.component<InlineMenuTypes.outerProps>
let \"Item": React.component<InlineMenuTypes.itemProps>
let \"ItemText": React.component<InlineMenuTypes.itemTextProps>
let \"ItemIcon": React.component<InlineMenuTypes.itemIconProps>
let \"ItemRadio": React.component<InlineMenuTypes.itemRadioProps>
let \"LabelText": React.component<InlineMenuTypes.labelProps>
let \"Divider": React.component<DividerView.props>
