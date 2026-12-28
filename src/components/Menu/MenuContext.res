let context: React.Context.t<Nullable.t<MenuTypes.context>> = React.createContext(Nullable.null)
ReactState.setContextDisplayName(context, "MenuContext")

let itemContext: React.Context.t<Nullable.t<MenuTypes.itemContext>> = React.createContext(
  Nullable.null,
)

ReactState.setContextDisplayName(itemContext, "MenuItemContext")

let useMenuContext = () =>
  switch React.useContext(context) {
  | Nullable.Value(value) => value
  | _ => JsError.throwWithMessage("useMenuContext must be used within a Context.Provider")
  }

let useMenuItemContext = () =>
  switch React.useContext(itemContext) {
  | Nullable.Value(value) => value
  | _ => JsError.throwWithMessage("useMenuItemContext must be used within a Context.Provider")
  }

module Provider = {
  let make = React.Context.provider(context)
}

module ItemProvider = {
  let make = React.Context.provider(itemContext)
}
