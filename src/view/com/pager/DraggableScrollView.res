module Style = NativeStyle

type props = {
  ref?: ReactRef.t<NativeView.scrollView>,
  style?: Style.t,
  testID?: string,
  horizontal?: bool,
  contentContainerStyle?: Style.t,
  showsHorizontalScrollIndicator?: bool,
  decelerationRate?: [#fast | #normal],
  snapToOffsets?: array<float>,
  onLayout?: NativeEvents.sizeEvent => unit,
  onContentSizeChange?: (float, float) => unit,
  onScroll?: NativeEvents.scrollEvent => unit,
  scrollEventThrottle?: float,
  children?: React.element,
}

@react.componentWithProps
let make = (props: props) => {
  let {?ref, ?style} = props
  let {refs} = UseDraggableScrollView.useDraggableScroll({outerRef: ?ref, cursor: "grab"})
  let rest = JsObject.omitBabelRest(props, ["ref", "style"])
  let target = dict{
    "ref": JsValue.toUnknown(refs),
    "style": JsValue.toUnknown(
      Style.Array([
        style->Option.getOr(Style.Undefined),
        RescriptUi.web(RescriptUi.userSelectNone),
      ]),
    ),
    "horizontal": JsValue.toUnknown(true),
  }
  let raw = if AppEnv.isWeb {
    JsObject.copyOwnEnumerableTo(target, rest)
    target
  } else {
    JsObject.assignOne(target, rest)
  }
  React.jsx(NativeView.rawScroll, raw)
}

let \"DraggableScrollView" = make
