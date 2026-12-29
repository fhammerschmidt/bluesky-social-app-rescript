@tag("inline")
type menu =
  | @as(false) Sheet
  | @as(true)
  Native({
      control: DialogTypes.control,
      setTriggerOnPress: option<unit => unit> => unit,
    })

let context = React.createContext(Sheet)
ReactElements.setContextDisplayName(context, "InlineMenuContext")

let itemPositionContext: React.Context.t<InlineMenuTypes.position> = React.createContext({
  ExpoComposeMenu.index: 0,
  count: 1,
})

ReactElements.setContextDisplayName(itemPositionContext, "InlineMenuItemPositionContext")

let useInlineMenuContext = () => React.useContext(context)

let useNativeMenuContext = () =>
  switch React.useContext(context) {
  | Native({control, setTriggerOnPress}) => (control, setTriggerOnPress)
  | Sheet => JsExn.throw(JsError.make("useNativeMenuContext must be used in an inline menu"))
  }

module Provider = {
  let make = React.Context.provider(context)
}

module ItemPositionProvider = {
  let make = React.Context.provider(itemPositionContext)
}
