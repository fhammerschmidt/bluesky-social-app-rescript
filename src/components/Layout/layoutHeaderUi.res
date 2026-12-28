module Outer = {
  type props = {
    noBottomBorder?: bool,
    sticky?: bool,
    headerRef?: React.ref<Nullable.t<NativeView.node>>,
    children: React.element,
  }

  @module("#/components/Layout") @scope("Header") external make: React.component<props> = "Outer"
}

module BackButton = {
  type props = {
    key?: string,
    label?: string,
    accessibilityHint?: string,
    onPress?: RescriptUi.gestureEvent => unit,
  }

  @module("#/components/Layout") @scope("Header")
  external make: React.component<props> = "BackButton"
}

module MenuButton = {
  type props = {}

  @module("#/components/Layout") @scope("Header")
  external make: React.component<props> = "MenuButton"
}

module Content = {
  type props = {align?: [#left], children?: React.element}
  @module("#/components/Layout") @scope("Header") external make: React.component<props> = "Content"
}

module SubtitleText = {
  type props = {children: React.element}

  @module("#/components/Layout") @scope("Header")
  external make: React.component<props> = "SubtitleText"
}

module Screen = {
  type props = {
    testID?: string,
    minimalShell?: bool,
    fullBleed?: bool,
    noInsetTop?: bool,
    style?: NativeStyle.t,
    children: React.element,
  }

  @module("#/components/Layout") external make: React.component<props> = "Screen"
}

module TitleText = {
  type props = {children: React.element}

  @module("#/components/Layout") @scope("Header")
  external make: React.component<props> = "TitleText"
}

module Slot = {
  type props = {children?: React.element}
  @module("#/components/Layout") @scope("Header") external make: React.component<props> = "Slot"
}

module Center = {
  type props = {
    style?: NativeStyle.t,
    onLayout?: NativeEvents.layoutEvent => unit,
    pointerEvents?: [#none],
    children?: React.element,
  }

  @module("#/components/Layout") external make: React.component<props> = "Center"
}
