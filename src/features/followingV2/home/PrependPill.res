module Style = NativeStyle

let headerGap = 16.

let strip = Style.Array([
  RescriptUi.absolute,
  RescriptUi.overflowHidden,
  RescriptUi.z10,
  Style.Object(
    dict{
      "top": JsValue.toUnknown(0.),
      "left": JsValue.toUnknown(0.),
      "right": JsValue.toUnknown(0.),
      "paddingTop": JsValue.toUnknown(headerGap),
      "paddingBottom": JsValue.toUnknown(RescriptUi.hitSlop20.bottom),
    },
  ),
])

type props = {
  visible: bool,
  count: float,
  authors: array<NewPostsPill.author>,
  onPress: unit => unit,
}

@react.componentWithProps
let make = ({visible, count, authors, onPress}: props) => {
  let mode = MainScrollProvider.useHomeHeaderMode()
  let {headerHeight} = ShellLayout.useShellLayout()
  let {top: pinnedHeight} = NativeSafeArea.useInsets()
  let follow = Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
    let height = Reanimated.get(headerHeight)
    Style.Object(
      dict{
        "transform": JsValue.toUnknown([
          dict{"translateY": height + Reanimated.get(mode) * (pinnedHeight - height)},
        ]),
      },
    )
  })
  <Reanimated.View pointerEvents=#"box-none" style={Style.Array([strip, follow])}>
    <NewPostsPill
      testID="followingPrependPill"
      visible
      count
      authors
      label={Lingui.pluralText(count, {one: "Show # new post", other: "Show # new posts"})}
      onPress
    />
  </Reanimated.View>
}

let \"PrependPill" = make
