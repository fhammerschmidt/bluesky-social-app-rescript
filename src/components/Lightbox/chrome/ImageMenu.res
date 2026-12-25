module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui
module Animated = Bindings.Reanimated
@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isIpad: bool = "IS_IPAD"
type props = {onPressShare: unit => unit, onPressSave: unit => unit}
type styles = {card: Style.t, item: Style.t, itemPressed: Style.t, itemText: Style.t}
let itemText = "#f9fafb"

let styles: styles = Bindings.NativeApi.StyleSheet.create({
  card: Style.Object(
    dict{
      "padding": JsValue.toUnknown(8),
      "borderRadius": JsValue.toUnknown(16),
      "borderWidth": JsValue.toUnknown(0.5),
      "borderColor": JsValue.toUnknown("#232e3e"),
      "backgroundColor": JsValue.toUnknown("#000000"),
      "shadowColor": JsValue.toUnknown("#000"),
      "shadowOffset": JsValue.toUnknown({"width": 0, "height": 4}),
      "shadowOpacity": JsValue.toUnknown(0.16),
      "shadowRadius": JsValue.toUnknown(20),
      "elevation": JsValue.toUnknown(8),
    },
  ),
  item: Style.Object(
    dict{
      "height": JsValue.toUnknown(44),
      "paddingHorizontal": JsValue.toUnknown(12),
      "borderRadius": JsValue.toUnknown(8),
      "flexDirection": JsValue.toUnknown("row"),
      "alignItems": JsValue.toUnknown("center"),
      "gap": JsValue.toUnknown(6),
    },
  ),
  itemPressed: Style.Object(
    dict{"backgroundColor": JsValue.toUnknown("rgba(255, 255, 255, 0.08)")},
  ),
  itemText: Style.Object(
    dict{
      "fontSize": JsValue.toUnknown(15),
      "fontWeight": JsValue.toUnknown("500"),
      "lineHeight": JsValue.toUnknown(19.5),
      "color": JsValue.toUnknown(itemText),
    },
  ),
})

let springIn: Animated.springConfig = {damping: 18., mass: 0.6, stiffness: 240.}
let timingOut: Animated.timingConfig = {duration: 150.}

module Card = {
  type props = {
    anchor: Bindings.NativeDimensions.rect,
    progress: Animated.sharedValue<float>,
    children: React.element,
  }

  let \"MenuCard" = React.component(({anchor, progress, children}: props) => {
    // Capture only the workletized interpolate function, never its package namespace.
    let interpolate = Animated.interpolateValue
    let animatedStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
      dict{
        "opacity": JsValue.toUnknown(progress->Animated.get),
        "transform": JsValue.toUnknown([
          {"scale": interpolate(progress->Animated.get, [0., 1.], [0.9, 1.])},
        ]),
      },
    ))
    <Animated.StyledView
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.selfStart,
        styles.card,
        Style.Object(
          dict{
            "top": JsValue.toUnknown(anchor.y + anchor.height + 6.),
            "left": JsValue.toUnknown(anchor.x),
            "transformOrigin": JsValue.toUnknown("top left"),
          },
        ),
        animatedStyle,
      ])}
    >
      {children}
    </Animated.StyledView>
  })

  let make = \"MenuCard"
}

module Item = {
  type props = {
    icon: React.component<Bindings.NativeSvg.props>,
    label: string,
    onPress: unit => unit,
  }

  let \"MenuItem" = React.component(@directive("'use memo'") ({icon, label, onPress}: props) =>
    <Bindings.NativePressable.Pressed
      accessibilityRole=#button
      accessibilityLabel=label
      accessibilityHint=""
      onPress
      style={state => Style.Array([styles.item, state.pressed ? styles.itemPressed : Style.False])}
    >
      {React.jsx(icon, dict{"width": JsValue.toUnknown(18), "fill": JsValue.toUnknown(itemText)})}
      <RescriptUi.Text style=styles.itemText>{React.string(label)}</RescriptUi.Text>
    </Bindings.NativePressable.Pressed>
  )

  let make = \"MenuItem"
}

let \"ImageMenu" = React.component(({onPressShare, onPressSave}: props) => {
  let l = Lingui.useLingui().translate
  let triggerRef = React.useRef(Nullable.null)
  let (isMounted, setIsMounted) = Bindings.ReactState.useBoolState(false)
  let (anchor, setAnchor) = Bindings.ReactState.useNullRectState(Null.null)
  let {width: windowWidth, height: windowHeight} = Bindings.NativeDimensions.useWindowDimensions()
  let progress = Animated.useSharedValue(0.)
  React.useEffect3(() => {
    if isMounted {
      triggerRef.current
      ->Nullable.toOption
      ->Option.forEach(
        node =>
          Bindings.NativeView.measureInWindow(
            node,
            (x, y, width, height) => setAnchor(Null.Value({x, y, width, height})),
          ),
      )
    }
    None
  }, (isMounted, windowWidth, windowHeight))
  let openMenu = () =>
    triggerRef.current
    ->Nullable.toOption
    ->Option.forEach(node =>
      Bindings.NativeView.measureInWindow(
        node,
        (x, y, width, height) => {
          setAnchor(Null.Value({x, y, width, height}))
          setIsMounted(true)
          progress->Animated.set(Animated.withSpring(1., springIn))
        },
      )
    )
  let close = () =>
    progress->Animated.set(
      Animated.withTimingFinished(0., timingOut, @directive("'worklet'") finished => {
        if finished->Option.getOr(false) {
          Animated.scheduleOnRNBool(setIsMounted, false)
        }
      }),
    )
  let pendingActionRef = React.useRef(Null.null)
  let runAction = action => {
    if isIos {
      // A share sheet presented above this iOS Modal would be dismissed with it.
      // Wait until onDismiss before invoking the pending action.
      pendingActionRef.current = Null.Value(action)
      close()
    } else {
      close()
      action()
    }
  }
  let onModalDismiss = () => {
    let action = pendingActionRef.current
    pendingActionRef.current = Null.null
    switch action {
    | Null.Value(action) => action()
    | Null => ()
    }
  }
  <>
    <Bindings.NativeView.Trigger ref=triggerRef collapsable=false>
      <CircleChromeButton
        icon=SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded"
        iconStyle={Style.Object(dict{"transform": JsValue.toUnknown([{"rotate": "90deg"}])})}
        label={l(Lingui.msg({message: "Image options"}))}
        onPress=openMenu
      />
    </Bindings.NativeView.Trigger>
    <Bindings.NativeControls.DismissibleModal
      transparent=true
      visible=isMounted
      animationType=#none
      onRequestClose=close
      onDismiss=onModalDismiss
      supportedOrientations={isIpad
        ? [#portrait, #"portrait-upside-down", #"landscape-left", #"landscape-right"]
        : [#portrait, #landscape]}
      statusBarTranslucent=true
    >
      <Bindings.NativePressable.BackdropAction
        accessibilityRole=#button
        accessibilityLabel={l(Lingui.msg({message: "Close menu"}))}
        accessibilityHint=""
        style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
        onPress=close
      />
      {switch anchor {
      | Null.Value(anchor) =>
        <Card anchor progress>
          <Item
            icon=SvgIconArrowShareRight.\"ArrowShareRight_Stroke2_Corner2_Rounded"
            label={l(Lingui.msg({message: "Share image"}))}
            onPress={() => runAction(onPressShare)}
          />
          <Item
            icon=SvgIconDownload.\"Download_Stroke2_Corner0_Rounded"
            label={l(Lingui.msg({message: "Save image"}))}
            onPress={() => runAction(onPressSave)}
          />
        </Card>
      | Null => React.null
      }}
    </Bindings.NativeControls.DismissibleModal>
  </>
})

let make = \"ImageMenu"
