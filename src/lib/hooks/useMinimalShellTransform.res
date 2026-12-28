module Style = NativeStyle

// Separate hooks avoid creating unused worklets.
let useMinimalShellFooterTransform = () => {
  let {footerMode} = MinimalMode.useMinimalShellMode()
  let {footerHeight} = ShellLayout.useShellLayout()
  let interpolate = Reanimated.interpolateValue
  Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
    let mode = Reanimated.get(footerMode)
    Style.Object(
      dict{
        "pointerEvents": JsValue.toUnknown(mode === 0. ? "auto" : "none"),
        "opacity": JsValue.toUnknown(Math.pow(1. - mode, ~exp=2.)),
        "transform": JsValue.toUnknown([
          {"translateY": interpolate(mode, [0., 1.], [0., Reanimated.get(footerHeight)])},
        ]),
      },
    )
  })
}

let useMinimalShellFabTransform = () => {
  let {footerMode} = MinimalMode.useMinimalShellMode()
  let interpolate = Reanimated.interpolateValue
  Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "transform": JsValue.toUnknown([
        {"translateY": interpolate(Reanimated.get(footerMode), [0., 1.], [-44., 0.])},
      ]),
    },
  ))
}
