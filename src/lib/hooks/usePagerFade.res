module Style = NativeStyle
let pageFadeDistance = 100.0
type result = {style: Style.t, onLayout: option<NativeEvents.sizeEvent => unit>}

let usePagerFade = dragProgress => {
  let {gtMobile} = RescriptUi.useBreakpoints()
  let (pageWidth, setPageWidth) = ReactState.useFloatState(0.0)
  let interpolate = Reanimated.interpolateClampedValue
  let style = Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
    let opacity = if !gtMobile || pageWidth === 0.0 {
      1.0
    } else {
      let progress = Reanimated.get(dragProgress)
      let distance = Math.abs(progress - Math.round(progress)) * pageWidth
      interpolate(distance, [0.0, pageFadeDistance], [1.0, 0.0], #clamp)
    }
    Style.Object(dict{"opacity": JsValue.toUnknown(opacity)})
  })
  let onLayout = gtMobile
    ? Some((event: NativeEvents.sizeEvent) => setPageWidth(event.nativeEvent["layout"].width))
    : None
  {style, onLayout}
}
