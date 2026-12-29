type props = {uri: string, enabled: bool}

@react.componentWithProps
let make = ({uri, enabled}: props) => {
  let reduceTransparency = ReactResponsive.useMediaQuery({
    query: "(prefers-reduced-transparency: reduce)",
  })
  if !enabled || reduceTransparency {
    React.null
  } else {
    <NativeView
      testID="photoCardBlur"
      pointerEvents=#none
      style={NativeStyle.Array([
        RescriptUi.absolute,
        RescriptUi.inset0,
        RescriptUi.overflowHidden,
        RescriptUi.web(
          NativeStyle.Object(
            dict{
              "maskImage": JsValue.toUnknown(
                "linear-gradient(transparent 62%, rgba(0,0,0,0.15) 72%, rgba(0,0,0,0.65) 85%, black)",
              ),
            },
          ),
        ),
      ])}
    >
      <ExpoImage.Thumbnail
        source={{uri: Nullable.make(uri)}}
        contentFit=#cover
        blurRadius=10.0
        accessibilityIgnoresInvertColors=true
        style={NativeStyle.Array([
          RescriptUi.absolute,
          NativeStyle.Object(dict{"inset": JsValue.toUnknown(-20.0)}),
        ])}
      />
    </NativeView>
  }
}
