type props = RepostButtonMenu.props
@module("#/env") external isIpad: bool = "IS_IPAD"

let \"RepostButton" = React.component((props: props) =>
  isIpad
    ? React.jsx(
        RepostButtonMenu.make,
        JsObject.copyWithOverrides(props, dict{"longPressToQuote": JsValue.toUnknown(true)}),
      )
    : React.jsx(RepostButtonDialog.make, JsObject.copy(props))
)

let \"RepostButton" = React.memo(\"RepostButton")
let make = \"RepostButton"
