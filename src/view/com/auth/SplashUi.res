type props = {
  onDismiss?: unit => unit,
  onPressSignin: unit => unit,
  onPressCreateAccount: unit => unit,
}

module Style = NativeStyle

module Logo = {
  type props = {width: float, fill?: string, style?: Style.t, allowVariants?: bool}
  @module("#/view/icons/Logo") external make: React.component<props> = "Logo"
}

module Logotype = {
  type props = {width: float, fill: string, style?: Style.t}
  @module("#/view/icons/Logotype") external make: React.component<props> = "Logotype"
}

module Button = {
  type props = {
    testID: string,
    onPress: unit => unit,
    label: string,
    accessibilityHint: string,
    size: [#large],
    color?: [#primary | #secondary | #secondary_inverted],
    variant?: [#solid],
    style?: Style.t,
    hoverStyle?: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Center = {
  type props = {style: Style.t, ignoreTabletLayoutOffset: bool, children: React.element}
  @module("#/components/Layout") external make: React.component<props> = "Center"
}

module FooterLink = {
  type props = {label: string, to: string, children: React.element}
  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module ClipOverlay = {
  let make = StarterPackLandingScreen.\"AppClipOverlay"
}
