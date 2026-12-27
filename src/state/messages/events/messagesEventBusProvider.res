type props = {children: React.element}

module Inner = {
  @react.componentWithProps
  let make = ({children}: props) => {
    let chatClient = ListQueryContext.useChatClient()
    let (bus, _) = React.useState(() => MessagesEventBusAgent.make({chatClient: chatClient}))
    React.useEffect2(() => {
      bus.updateClient(chatClient)
      None
    }, (bus, chatClient))
    React.useEffect1(() => {
      bus.resume()
      Some(bus.suspend)
    }, [bus])
    React.useEffect1(() => {
      let sub = NativeApi.AppState.addChangeListener(next =>
        if next === #active {
          bus.resume()
        } else {
          bus.background()
        }
      )
      Some(() => NativeApi.AppState.remove(sub))
    }, [bus])
    <ChatEventBus.Provider value={Null.make(bus)}>{children}</ChatEventBus.Provider>
  }
}

@react.componentWithProps
let \"MessagesEventBusProvider" = ({children}: props) => {
  let account = ListQueryContext.useSession().currentAccount
  if JsValue.isTruthy(account) {
    <Inner>{children}</Inner>
  } else {
    <ChatEventBus.Provider value={Null.null}>{children}</ChatEventBus.Provider>
  }
}

let \"MessagesEventBusProviderInner" = Inner.make
let useMessagesEventBus = ChatEventBus.useMessagesEventBus

let make = \"MessagesEventBusProvider"
