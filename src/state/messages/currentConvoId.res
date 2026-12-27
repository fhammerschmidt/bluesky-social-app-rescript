type context = {currentConvoId: option<string>, setCurrentConvoId: option<string> => unit}
let context = React.createContext({currentConvoId: None, setCurrentConvoId: _ => ()})
ReactState.setContextDisplayName(context, "CurrentConvoIdContext")

let useCurrentConvoId = () => {
  let ctx = React.useContext(context)
  if !JsValue.isTruthy(ctx) {
    JsError.throwWithMessage("useCurrentConvoId must be used within a CurrentConvoIdProvider")
  }
  ctx
}

module Provider = {
  let make = React.Context.provider(context)
}

type props = {children: React.element}

@react.componentWithProps
let \"CurrentConvoIdProvider" = ({children}: props) => {
  let (currentConvoId, dispatcher) = ReactState.useOptionalDispatchState()
  let setCurrentConvoId = ReactState.dispatchValue(dispatcher)
  let value = React.useMemo1(() => {currentConvoId, setCurrentConvoId}, [currentConvoId])
  <Provider value>{children}</Provider>
}

let make = \"CurrentConvoIdProvider"
