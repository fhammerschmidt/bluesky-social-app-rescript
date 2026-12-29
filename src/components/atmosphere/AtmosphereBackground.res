module Style = NativeStyle

module Glow = {
  @react.component
  let make = (~color, ~opacity, ~cx, ~cy, ~r) => {
    let id = React.useId()
    <>
      <NativeSvg.Defs>
        <NativeSvg.RadialGradient id cx cy r>
          <NativeSvg.Stop offset={NativeSvg.Text("0")} stopColor=color stopOpacity=opacity />
          <NativeSvg.Stop offset={NativeSvg.Text("1")} stopColor=color stopOpacity=0.0 />
        </NativeSvg.RadialGradient>
      </NativeSvg.Defs>
      <NativeSvg.StringRect width="100%" height="100%" fill={`url(#${id})`} />
    </>
  }
}

@react.component
let make = () => {
  let theme = RescriptUi.useTheme()
  let isLight = RescriptUi.themeName(theme) === "light"
  <NativeView
    style={Style.Array([RescriptUi.absolute, RescriptUi.inset0, RescriptUi.pointerEventsNone])}
    accessible=false
    importantForAccessibility=#"no-hide-descendants"
  >
    <NativeSvg.StringRoot width="100%" height="100%">
      <Glow
        color={theme.palette.primary_500} opacity={isLight ? 0.3 : 0.5} cx="0%" cy="0%" r="50%"
      />
      <Glow color="#7C5CFF" opacity={isLight ? 0.3 : 0.45} cx="100%" cy="0%" r="50%" />
    </NativeSvg.StringRoot>
  </NativeView>
}

let \"AtmosphereGlowBackground" = make
