// App-specific composition contracts, not third-party native bindings.
module Style = Bindings.NativeStyle

@module("#/state/preferences") external useAutoplayDisabled: unit => bool = "useAutoplayDisabled"

@module("#/state/preferences/large-alt-badge")
external useLargeAltBadgeEnabled: unit => bool = "useLargeAltBadgeEnabled"

@module("#/components/dms/MessageContext")
external useIsWithinMessage: unit => bool = "useIsWithinMessage"

module OverlayButton = {
  type props = {
    label: string,
    accessibilityHint: string,
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module RetryButton = {
  type props = {
    onPress: unit => unit,
    size: [#small],
    color: [#secondary_inverted],
    label: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module ButtonText = {
  type props = {children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module AltBadge = {
  type props = {
    text: string,
    position?: [#"top-left" | #"top-right" | #"bottom-left" | #"bottom-right"],
  }

  @module("#/components/AltBadgeWithDialog")
  external make: React.component<props> = "AltBadgeWithDialog"
}

module HoverButton = {
  type props = {
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    onPress: unit => unit,
    style: Bindings.NativeStyle.t,
    hoverStyle: Bindings.NativeStyle.t,
    children: React.element,
  }

  @module("#/view/com/util/PressableWithHover")
  external make: React.component<props> = "PressableWithHover"
}

@module("#/state/preferences") external useSubtitlesEnabled: unit => bool = "useSubtitlesEnabled"

@module("#/state/preferences")
external useSetSubtitlesEnabled: unit => bool => unit = "useSetSubtitlesEnabled"

module Loader = {
  type props = {fill: string, size: [#lg]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module PlayButton = {
  type props = {style: Style.t, onPress: unit => unit, label: string, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "Button"
}
