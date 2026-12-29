type props = ScrollForwarderProps.props

@react.componentWithProps
let make = ({?children}: props) => children->Option.getUnsafe

let \"ScrollForwarderView" = make
