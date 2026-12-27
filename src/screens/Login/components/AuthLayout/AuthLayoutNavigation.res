type navigation = {goBack: unit => unit}
let context = React.createContext((Null.null: Null.t<navigation>))

module Provider = {
  let make = React.Context.provider(context)
}
