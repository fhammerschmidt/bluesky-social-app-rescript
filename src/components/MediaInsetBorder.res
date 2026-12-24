module Style = Bindings.NativeStyle

@module("#/env") external isHighDpi: bool = "IS_HIGH_DPI"

/** Applies a thin border within the media bounding box. */
type props = {children?: React.element, style?: Style.t, opaque?: bool}

@get external styleValue: props => Style.t = "style"

let \"MediaInsetBorder" = React.component((props: props) => {
  let children = props.children
  let style = styleValue(props)
  let opaque = props.opaque
  let theme = RescriptUi.useTheme()
  let isLight = RescriptUi.themeName(theme) == "light"
  let sheet = Bindings.NativeApi.StyleSheet.value
  <Fill
    style={Style.Array([
      RescriptUi.roundedMd,
      Style.Object(
        dict{
          "borderWidth": Bindings.JsValue.toUnknown(
            RescriptUi.platformNativeWebNumber({
              native: sheet.hairlineWidth,
              // High-DPI web screens use a half-pixel border.
              web: isHighDpi ? 0.5 : sheet.hairlineWidth,
            }),
          ),
        },
      ),
      opaque->Option.getOr(false)
        ? Style.Array([Style.Object(theme.atoms.border_contrast_low)])
        : Style.Array([
            Style.Object(
              isLight
                ? theme.atoms.border_contrast_low
                : RescriptUi.borderContrastHigh(theme.atoms),
            ),
            Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0.6)}),
          ]),
      RescriptUi.pointerEventsNone,
      // Clipping allows iOS to use native border rendering rather than an image.
      RescriptUi.overflowHidden,
      style,
    ])}
  >
    {children->Option.getOr(Bindings.ReactElements.undefined)}
  </Fill>
})

let make = \"MediaInsetBorder"
