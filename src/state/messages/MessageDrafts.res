type state = dict<string>

@tag("type")
type action =
  | @as("set") Set({convoId: string, draft: string}) | @as("clear") Clear({convoId: string})

type context = {state: state, dispatch: action => unit}

let context: React.Context.t<Null.t<context>> = React.createContext(Null.null)
ReactState.setContextDisplayName(context, "MessageDraftsContext")

module Provider = {
  let make = React.Context.provider(context)
}

let useMessageDraftsContext = () =>
  switch React.useContext(context) {
  | Null.Value(context) => context
  | Null.Null =>
    JsError.throwWithMessage("useMessageDrafts must be used within a MessageDraftsContext")
  }

type draft = {getDraft: unit => string, clearDraft: unit => unit}

let useMessageDraft = () => {
  let {currentConvoId} = CurrentConvoId.useCurrentConvoId()
  let {state, dispatch} = useMessageDraftsContext()
  React.useMemo3(() => {
    getDraft: () =>
      switch currentConvoId {
      | Some(id) if id !== "" => Dict.get(state, id)->Option.getOr("")
      | _ => ""
      },
    clearDraft: () =>
      switch currentConvoId {
      | Some(convoId) if convoId !== "" => dispatch(Clear({convoId: convoId}))
      | _ => ()
      },
  }, (state, dispatch, currentConvoId))
}

let useSaveMessageDraft = message => {
  let {currentConvoId} = CurrentConvoId.useCurrentConvoId()
  let {dispatch} = useMessageDraftsContext()
  let getMessage = React.useEffectEvent(() => message)
  React.useEffect2(() => Some(
    () =>
      switch currentConvoId {
      | Some(convoId) if convoId !== "" => dispatch(Set({convoId, draft: getMessage()}))
      | _ => ()
      },
  ), (currentConvoId, dispatch))
}

let reducer = (state: state, action: action) => {
  let (convoId, draft) = switch action {
  | Set({convoId, draft}) => (convoId, draft)
  | Clear({convoId}) => (convoId, "")
  }
  let next = JsObject.copy(state)
  Dict.set(next, convoId, draft)
  next
}

type props = {children: React.element}

@react.componentWithProps
let make = ({children}: props) => {
  let (state, dispatch) = React.useReducer(reducer, dict{})
  let value = React.useMemo1(() => Null.make({state, dispatch}), [state])
  <Provider value>{children}</Provider>
}

let \"MessageDraftsProvider" = make
