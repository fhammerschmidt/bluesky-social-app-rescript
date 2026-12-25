@module("@radix-ui/react-focus-guards") external useFocusGuards: unit => unit = "useFocusGuards"

module Scope = {
  type props = {loop: bool, trapped: bool, asChild: bool, children: React.element}
  @module("@radix-ui/react-focus-scope") external make: React.component<props> = "FocusScope"
}

module RemoveScrollBar = {
  type props = {}
  @module("react-remove-scroll-bar") external make: React.component<props> = "RemoveScrollBar"
}
