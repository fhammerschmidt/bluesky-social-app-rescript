type props = {...LogoTypes.props, allowVariants?: bool}

let \"LogoImpl" = (props: props, ref: ReactRef.t<NativeSvg.instance>) => {
  let {?allowVariants, ?fill, ?style, ?width} = props
  let theme = Common.useTheme()
  let rest = JsObject.omitBabelRest(props, ["allowVariants", "fill", "ref"])
  let gradient = fill->Option.mapOr(false, value => value === JsValue.toUnknown("sky"))
  let styles = Flatten.flatten(style->Option.getOr(NativeStyle.Undefined))
  let resolvedFill = if gradient {
    JsValue.toUnknown("url(#sky)")
  } else {
    switch fill {
    | Some(value) if JsValue.isTruthy(value) => value
    | _ =>
      switch NativeStyle.colorValue(styles) {
      | Some(color) if JsValue.isTruthy(color) => color
      | _ => JsValue.toUnknown(theme.palette.primary_500)
      }
    }
  }
  let size = LogoTypes.size(width, Some(10))
  switch UseLogoVariant.useLogoVariant(allowVariants) {
  | Kawaii =>
    <ExpoImage.LabeledAsset
      source={if size > 100. {
        ExpoImage.requireAsset("../../../assets/kawaii.png")
      } else {
        ExpoImage.requireAsset("../../../assets/kawaii_smol.png")
      }}
      accessibilityLabel="Bluesky"
      accessibilityHint=""
      accessibilityIgnoresInvertColors=true
      style={NativeStyle.Array([
        NativeStyle.Object(
          dict{"height": JsValue.toUnknown(size), "aspectRatio": JsValue.toUnknown(1.4)},
        ),
      ])}
    />
  | Default =>
    let definition = if gradient {
      <NativeSvg.Defs>
        <NativeSvg.LinearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
          <NativeSvg.StringStop offset="0" stopColor="#0A7AFF" stopOpacity="1" />
          <NativeSvg.StringStop offset="1" stopColor="#59B9FF" stopOpacity="1" />
        </NativeSvg.LinearGradient>
      </NativeSvg.Defs>
    } else {
      ReactElements.falseNode
    }
    React.jsxs(
      NativeSvg.svg,
      dict{
        "fill": JsValue.toUnknown("none"),
        "ref": JsValue.toUnknown(ref),
        "viewBox": JsValue.toUnknown("0 0 64 57"),
        ...rest,
        "style": JsValue.toUnknown(
          NativeStyle.Array([
            NativeStyle.Object(
              dict{
                "width": JsValue.toUnknown(size),
                "height": JsValue.toUnknown(size * (57. / 64.)),
              },
            ),
            NativeStyle.Object(styles),
          ]),
        ),
        "children": JsValue.toUnknown([
          definition,
          <NativeSvg.PaintPath
            d="M13.873 3.805C21.21 9.332 29.103 20.537 32 26.55v15.882c0-.338-.13.044-.41.867-1.512 4.456-7.418 21.847-20.923 7.944-7.111-7.32-3.819-14.64 9.125-16.85-7.405 1.264-15.73-.825-18.014-9.015C1.12 23.022 0 8.51 0 6.55 0-3.268 8.579-.182 13.873 3.805ZM50.127 3.805C42.79 9.332 34.897 20.537 32 26.55v15.882c0-.338.13.044.41.867 1.512 4.456 7.418 21.847 20.923 7.944 7.111-7.32 3.819-14.64-9.125-16.85 7.405 1.264 15.73-.825 18.014-9.015C62.88 23.022 64 8.51 64 6.55c0-9.818-8.578-6.732-13.873-2.745Z"
            fill={resolvedFill}
          />,
        ]),
      },
    )
  }
}

let make = ReactState.forwardRefWithRefs(\"LogoImpl")
let \"Logo" = make
