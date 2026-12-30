@react.componentWithProps
let make = (_props: BottomSheetTypes.props) =>
  JsExn.throw(JsError.make("BottomSheet is not available on web"))

let \"BottomSheet" = make
