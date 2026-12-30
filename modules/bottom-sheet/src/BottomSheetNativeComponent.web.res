@react.componentWithProps
let make = (_props: BottomSheetTypes.props) =>
  JsExn.throw(JsError.make("BottomSheetNativeComponent is not available on web"))

let \"BottomSheetNativeComponent" = BottomSheetTypes.withStatics(make, {dismissAll: async () => ()})
