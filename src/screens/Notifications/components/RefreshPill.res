module Style = NativeStyle

let headerGap = 16.

let strip = Style.Array([
  RescriptUi.fixed,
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
  isScrolledDown: bool,
  headerHeight: float,
  titleHeight: Reanimated.sharedValue<float>,
  onPress: unit => unit,
}

// Keep the actual platform boolean in the UI capture, not the environment module.
@inline(never) let readIsWeb = () => AppEnv.isWeb

@react.componentWithProps
let make = ({visible, isScrolledDown, headerHeight, titleHeight, onPress}: props) => {
  let {translate} = Lingui.useLingui()
  let mode = MainScrollProvider.useHomeHeaderMode()
  let {top: pinnedHeight} = NativeSafeArea.useInsets()
  let isWeb = readIsWeb()
  let follow = Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
    let translateY = isWeb
      ? headerHeight
      : headerHeight + Reanimated.get(mode) * (pinnedHeight - Reanimated.get(titleHeight))
    Style.Object(dict{"transform": JsValue.toUnknown([dict{"translateY": translateY}])})
  })
  <Reanimated.View pointerEvents=#"box-none" style={Style.Array([strip, follow])}>
    <RescriptUi.LayoutCenter pointerEvents=#"box-none">
      <NewPostsPill
        testID="notificationsRefreshPill"
        visible
        variant=#new
        showArrow=isScrolledDown
        text=?{isScrolledDown
          ? None
          : Some(
              translate(
                Lingui.msg({
                  message: "Refresh",
                  comment: "Pill on the notifications list, shown when there are new notifications to load.",
                }),
              ),
            )}
        label={translate(Lingui.msgTag`Load new notifications`)}
        onPress
      />
    </RescriptUi.LayoutCenter>
  </Reanimated.View>
}

let \"RefreshPill" = make
