module Style = NativeStyle

@module("#/lib/constants") external cardAspectRatio: float = "CARD_ASPECT_RATIO"
let expCurve = "cubic-bezier(0.16, 1, 0.3, 1)"
let transitionCurve = "cubic-bezier(0.17, 0.73, 0.14, 1)"
let webStyle = fields => AlfSdk.webStyle(Style.Object(fields))
let nativeStyle = fields => AlfSdk.nativeStyle(Style.Object(fields))

let transition = property =>
  webStyle(
    dict{
      "transitionProperty": JsValue.toUnknown(property),
      "transitionTimingFunction": JsValue.toUnknown(transitionCurve),
      "transitionDuration": JsValue.toUnknown("100ms"),
    },
  )

let animation = animation => webStyle(dict{"animation": JsValue.toUnknown(animation)})

let animationForwards = animation =>
  webStyle(
    dict{
      "animation": JsValue.toUnknown(animation),
      "animationFillMode": JsValue.toUnknown("forwards"),
    },
  )

let atoms = dict{
  ...AlfSdk.atoms,
  "h_full_vh": webStyle(dict{"height": JsValue.toUnknown("100vh")}),
  "util_screen_outer": Style.Array([
    webStyle(dict{"minHeight": JsValue.toUnknown("100dvh")}),
    nativeStyle(dict{"height": JsValue.toUnknown("100%")}),
  ]),
  "bg_transparent": Style.Object(dict{"backgroundColor": JsValue.toUnknown("transparent")}),
  "aspect_square": Style.Object(dict{"aspectRatio": JsValue.toUnknown(1.0)}),
  "aspect_card": Style.Object(dict{"aspectRatio": JsValue.toUnknown(cardAspectRatio)}),
  "transition_none": webStyle(dict{"transitionProperty": JsValue.toUnknown("none")}),
  "transition_timing_default": webStyle(
    dict{
      "transitionTimingFunction": JsValue.toUnknown(transitionCurve),
      "transitionDuration": JsValue.toUnknown("100ms"),
    },
  ),
  "transition_all": transition("all"),
  "transition_color": transition(
    "color, background-color, border-color, text-decoration-color, fill, stroke",
  ),
  "transition_opacity": transition("opacity"),
  "transition_transform": transition("transform"),
  "transition_delay_50ms": webStyle(dict{"transitionDelay": JsValue.toUnknown("50ms")}),
  "fade_in": animation("fadeIn ease-out 0.15s"),
  "fade_out": animationForwards("fadeOut ease-out 0.15s"),
  "zoom_in": animation("zoomIn ease-out 0.1s"),
  "zoom_out": animation("zoomOut ease-out 0.1s"),
  "slide_in_left": animation("slideInLeft cubic-bezier(0.16, 1, 0.3, 1) 0.5s"),
  "slide_out_left": animationForwards("slideOutLeft ease-in 0.15s"),
  "zoom_fade_in": animation(`zoomIn ${expCurve} 0.3s, fadeIn ${expCurve} 0.3s`),
  "sr_only": webStyle(
    dict{
      "position": JsValue.toUnknown("absolute"),
      "width": JsValue.toUnknown(1),
      "height": JsValue.toUnknown(1),
      "padding": JsValue.toUnknown(0),
      "margin": JsValue.toUnknown(-1),
      "overflow": JsValue.toUnknown("hidden"),
      "clip": JsValue.toUnknown("rect(0,0,0,0)"),
      "whiteSpace": JsValue.toUnknown("nowrap"),
      "borderWidth": JsValue.toUnknown(0),
    },
  ),
  "scrollbar_offset": AlfSdk.platformStyle({
    web: Style.Object(
      dict{
        "transform": JsValue.toUnknown([{"translateX": LayoutConstants.scrollbarOffset}]),
      },
    ),
    native: Style.Object(dict{"transform": JsValue.toUnknown([])}),
  }),
}
