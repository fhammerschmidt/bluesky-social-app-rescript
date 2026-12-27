type props = {children: React.element}

@react.componentWithProps
let make = ({children}: props) =>
  <CurrentConvoId>
    <MessageDrafts>
      <MessagesEventBusProvider>
        <ListConversations>{children}</ListConversations>
      </MessagesEventBusProvider>
    </MessageDrafts>
  </CurrentConvoId>

let \"MessagesProvider" = make
