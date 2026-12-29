module Style = NativeStyle

module BannerImage = {
  @react.component
  let make = (~source: option<string>) => {
    let theme = RescriptUi.useTheme()
    let (loaded, setLoaded) = React.useState(() => false)
    <NativeView
      style={Style.Array([
        RescriptUi.relative,
        RescriptUi.wFull,
        RescriptUi.overflowHidden,
        RescriptUi.roundedLg,
        Style.Object(theme.atoms.bg_contrast_25),
        Style.Object(dict{"aspectRatio": JsValue.toUnknown(2.15)}),
      ])}
      accessible=false
      importantForAccessibility=#"no-hide-descendants"
    >
      {loaded ? ReactElements.falseNode : <AtmosphereBackground />}
      {switch source {
      | Some(source) if source !== "" =>
        <ExpoImage.StringSource
          source
          contentFit=#cover
          style={Style.Array([
            RescriptUi.absolute,
            RescriptUi.inset0,
            Style.Object(dict{"opacity": JsValue.toUnknown(loaded ? 1.0 : 0.0)}),
          ])}
          onLoad={() => setLoaded(_ => true)}
          onError={() => setLoaded(_ => false)}
          accessible=false
        />
      | _ => ReactElements.undefined
      }}
    </NativeView>
  }
}

@react.component
let make = (~source=?) => <BannerImage key={source->Option.getOr("placeholder")} source />
