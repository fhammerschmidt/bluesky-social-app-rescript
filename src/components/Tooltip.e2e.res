module SheetCompatProviderView = {
  @react.componentWithProps
  let make = ({children}: TooltipTypes.children) => children
}

module OuterView = {
  @react.componentWithProps
  let make = ({children}: TooltipTypes.outer) => children
}

module TargetView = {
  @react.componentWithProps
  let make = ({children}: TooltipTypes.children) => children
}

module ContentView = {
  @react.componentWithProps
  let make = (_: TooltipTypes.content) => React.null
}

module BubbleTextView = {
  @react.componentWithProps
  let make = (_: TooltipTypes.content) => React.null
}

let \"SheetCompatProvider" = SheetCompatProviderView.make
let \"Provider" = SheetCompatProviderView.make
let \"Outer" = OuterView.make
let \"Target" = TargetView.make
let \"Content" = ContentView.make
let \"BubbleText" = BubbleTextView.make
