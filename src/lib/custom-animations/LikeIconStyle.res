let filled = (color, size): NativeSvg.props =>
  dict{
    "style": JsValue.toUnknown(NativeStyle.Object(dict{"color": JsValue.toUnknown(color)})),
    "width": JsValue.toUnknown(size),
  }

let outline = (color, size): NativeSvg.props =>
  dict{
    "style": JsValue.toUnknown(
      NativeStyle.Array([
        NativeStyle.Object(dict{"color": JsValue.toUnknown(color)}),
        NativeStyle.Object(dict{"pointerEvents": JsValue.toUnknown("none")}),
      ]),
    ),
    "width": JsValue.toUnknown(size),
  }

let circle = (backgroundColor, size) => NativeStyle.Object(
  dict{
    "position": JsValue.toUnknown("absolute"),
    "backgroundColor": JsValue.toUnknown(backgroundColor),
    "top": JsValue.toUnknown(0.0),
    "left": JsValue.toUnknown(0.0),
    "width": JsValue.toUnknown(size),
    "height": JsValue.toUnknown(size),
    "zIndex": JsValue.toUnknown(-1.0),
    "pointerEvents": JsValue.toUnknown("none"),
    "borderRadius": JsValue.toUnknown(size / 2.0),
    "opacity": JsValue.toUnknown(0.0),
  },
)
