module RootView: {
  let make: React.component<SelectTypes.root>
}

module TriggerView: {
  let make: React.component<SelectTypes.trigger>
}

module ValueTextView: {
  let make: React.component<SelectTypes.value<'a>>
}

module IconView: {
  let make: React.component<SelectTypes.icon>
}

module ContentView: {
  let make: React.component<SelectTypes.content<'a>>
}

module ItemView: {
  let make: React.component<SelectTypes.item>
}

module ItemTextView: {
  let make: React.component<SelectTypes.itemText>
}

module ItemIndicatorView: {
  let make: React.component<SelectTypes.itemIndicator>
}

module SeparatorView: {
  let make: React.component<SelectTypes.empty>
}

let useItemContext: unit => SelectTypes.itemContext
let \"Root": React.component<SelectTypes.root>
let \"Trigger": React.component<SelectTypes.trigger>
let \"ValueText": React.component<SelectTypes.value<'a>>
let \"Icon": React.component<SelectTypes.icon>
let \"Content": React.component<SelectTypes.content<'a>>
let \"Item": React.component<SelectTypes.item>
let \"ItemText": React.component<SelectTypes.itemText>
let \"ItemIndicator": React.component<SelectTypes.itemIndicator>
let \"Separator": React.component<SelectTypes.empty>
