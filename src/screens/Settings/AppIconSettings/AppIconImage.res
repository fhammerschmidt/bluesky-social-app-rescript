module Style = Bindings.NativeStyle

type props = {icon: AppIconTypes.icon, size?: float}

let \"AppIconImage" = React.component(({icon, ?size}: props) => {
  let size = size->Option.getOr(50.)
  let t = RescriptUi.useTheme()
  <Bindings.ExpoImage.IconImage
    source={AppIconUi.platformAsset({ios: icon.iosImage(), android: icon.androidImage()})}
    style={Style.Array([
      Style.Object(
        dict{"width": Bindings.JsValue.toUnknown(size), "height": Bindings.JsValue.toUnknown(size)},
      ),
      AppIconUi.platformStyle({
        ios: Style.Object(dict{"borderRadius": Bindings.JsValue.toUnknown(size /. 5.)}),
        android: RescriptUi.roundedFull,
      }),
      AppIconUi.curveContinuous,
      Style.Object(AppIconUi.borderContrastMedium(t.atoms)),
      RescriptUi.border,
    ])}
    accessibilityIgnoresInvertColors=true
  />
})

let make = \"AppIconImage"
