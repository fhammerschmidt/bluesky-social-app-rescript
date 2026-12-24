module Outer = {
  type props = {noBottomBorder: bool, children: React.element}
  @module("#/components/Layout") @scope("Header") external make: React.component<props> = "Outer"
}

module BackButton = {
  @module("#/components/Layout") @scope("Header")
  external make: React.component<dict<unknown>> = "BackButton"
}

module MenuButton = {
  @module("#/components/Layout") @scope("Header")
  external make: React.component<dict<unknown>> = "MenuButton"
}

module Content = {
  type props = {align: [#left], children: React.element}
  @module("#/components/Layout") @scope("Header") external make: React.component<props> = "Content"
}

module SubtitleText = {
  type props = {children: React.element}

  @module("#/components/Layout") @scope("Header")
  external make: React.component<props> = "SubtitleText"
}
