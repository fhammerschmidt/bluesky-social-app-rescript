module Style = NativeStyle

type props = {
  ref?: ReactRef.t<NativeView.node>,
  children?: React.element,
  style?: NativePressable.styleInput,
  hoverStyle: Style.t,
  onPress?: NativeEvents.gestureResponderEvent => unit,
  onLongPress?: NativeEvents.gestureResponderEvent => unit,
  testID?: string,
  accessible?: bool,
  accessibilityRole?: string,
  role?: [#link],
  accessibilityLabel?: string,
  accessibilityHint?: string,
  accessibilityState?: NativeEvents.accessibilityState,
  disabled?: bool,
  href?: string,
  dataSet?: NativeView.dataSet,
  onPointerEnter?: NativeEvents.pointerEvent => unit,
  onPointerLeave?: NativeEvents.pointerEvent => unit,
}

let hoverStyle = (base: NativePressable.styleInput, added) =>
  switch base {
  | Callback(_) => base
  | Object(value) => Array([Style.Object(value), added])
  | Registered(id) => Array([Style.Registered(id), added])
  | Array(values) => Array(Array.concat(values, [added]))
  | Null => Array([Style.Null, added])
  | Undefined => Array([Style.Undefined, added])
  | False => Array([Style.False, added])
  }

@react.componentWithProps
let make = (props: props) => {
  let {?ref, ?children, ?style, hoverStyle: added} = props
  let {state: hovered, onIn, onOut} = UseInteractionState.useInteractionState()
  let rest = JsObject.omitBabelRest(props, ["ref", "children", "style", "hoverStyle"])
  let style = style->Option.getOr(NativePressable.Undefined)
  React.jsx(
    NativePressable.Hover.make,
    NativePressable.Hover.pressProps(
      rest,
      {
        style: hovered ? hoverStyle(style, added) : style,
        onHoverIn: onIn,
        onHoverOut: onOut,
        ref,
        children: children->Option.getUnsafe,
      },
    ),
  )
}

let \"PressableWithHover" = make
