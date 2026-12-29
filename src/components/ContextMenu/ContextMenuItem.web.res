// Web ContextMenu always re-exported the same Menu.Item function. Its public
// native/web contract accepts an optional event and native-only render props.
@module("../Menu")
external make: React.component<ContextMenuTypes.itemProps> = "Item"

let \"Item" = make
