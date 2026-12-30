type props = RepostButtonMenu.props
@module("#/env") external isIpad: bool = "IS_IPAD"

let \"RepostButton" = React.component((props: props) =>
  isIpad
    ? <RepostButtonMenu
        {...JsObject.copyWithOverrides(props, dict{"longPressToQuote": JsValue.toUnknown(true)})}
      />
    : <RepostButtonDialog {...JsObject.copy(props)} />
)

let \"RepostButton" = React.memo(\"RepostButton")
let make = \"RepostButton"
