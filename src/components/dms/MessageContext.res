type props = {children: React.element}
let context = React.createContext(false)
@set external setDisplayName: (React.Context.t<bool>, string) => unit = "displayName"
context->setDisplayName("MessageContext")

let \"MessageContextProvider" = (props: props) =>
  React.jsx(context->React.Context.provider, {value: true, children: props.children})

let useIsWithinMessage = () => React.useContext(context)

let \"MessageContextProvider" = React.component(\"MessageContextProvider")
