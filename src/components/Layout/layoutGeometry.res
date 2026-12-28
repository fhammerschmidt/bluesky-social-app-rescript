module Style = NativeStyle

@unboxed type translation = Pixels(float) | Css(string)
type transform = {translateX: translation}

let offsetStyle = offset => Style.Object(
  dict{
    "transform": JsValue.toUnknown([
      {translateX: Pixels(offset)},
      {translateX: AppEnv.isWeb ? Css(LayoutConstants.scrollbarOffset) : Pixels(0.)},
    ]),
  },
)
