module Style = NativeStyle

@module("#/alf")
external breakpointWidthContext: React.Context.t<option<float>> = "BreakpointWidthContext"

module BreakpointWidth = {
  let make = React.Context.provider(breakpointWidthContext)
}

module Logo = {
  type props = {fill: string, style: Style.t}
  @module("#/view/icons/Logomark") external make: React.component<props> = "Logomark"
}

@get external defaultPrevented: RescriptUi.gestureEvent => bool = "defaultPrevented"

@get @return(nullable)
external onPress: dict<unknown> => option<RescriptUi.gestureEvent => unit> = "onPress"

@get external style: dict<unknown> => Style.t = "style"
@module("#/components/Button") external rawButton: React.component<dict<unknown>> = "Button"

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size: [#lg]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

type media = {isMobile: bool, isTabletOrMobile: bool}

@module("#/lib/hooks/useWebMediaQueries")
external useWebMediaQueries: unit => media = "useWebMediaQueries"

type colors = {background: string, border: string}

type palette = {
  view: Style.t,
  viewLight: Style.t,
  colors: colors,
  textLight: Style.t,
  link: Style.t,
}

@module("#/lib/hooks/usePalette") external usePalette: [#default] => palette = "usePalette"

@module("#/lib/hooks/useColorSchemeStyle")
external useColorSchemeStyle: (Style.t, Style.t) => Style.t = "useColorSchemeStyle"

module LegacyText = {
  type props = {@as("type") kind?: [#"2xl-medium"], style: Style.t, children: React.element}
  @module("#/view/com/util/text/Text") external make: React.component<props> = "Text"
}
