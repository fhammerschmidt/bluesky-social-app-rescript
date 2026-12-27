// Vendored from https://github.com/kirillzyusko/react-native-keyboard-controller/blob/main/src/components/KeyboardStickyView/index.tsx
// Converted to Reanimated to support minimumOffset clamping.
type offset = {closed?: float, opened?: float}

type props = {
  children: React.element,
  offset?: offset,
  style?: NativeStyle.t,
  enabled?: bool,
  minimumOffset?: float,
  onLayout?: NativeEvents.layoutEvent => unit,
}

@react.componentWithProps
let make = ({children, ?offset, ?style, ?enabled, ?minimumOffset, ?onLayout}: props) => {
  let closed = offset->Option.flatMap(value => value.closed)->Option.getOr(0.0)
  let opened = offset->Option.flatMap(value => value.opened)->Option.getOr(0.0)
  let enabled = enabled->Option.getOr(true)
  let {height, progress} = NativeKeyboardController.useAnimation()
  let animatedStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
    let offset = closed + (opened - closed) * progress->Reanimated.get
    let translateY = if enabled {
      let height = height->Reanimated.get
      let height = switch minimumOffset {
      | Some(minimumOffset) => Math.min(height, -minimumOffset)
      | None => height
      }
      height + offset
    } else {
      closed
    }
    NativeStyle.Object(dict{"transform": JsValue.toUnknown([{"translateY": translateY}])})
  })
  <Reanimated.View
    style={NativeStyle.Array([animatedStyle, style->Option.getOr(NativeStyle.Undefined)])} ?onLayout
  >
    {children}
  </Reanimated.View>
}

let \"KeyboardStickyView" = make
