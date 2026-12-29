type props = {uri: string, enabled: bool}

// Native cards intentionally render only the gradient (scrolling cost).
@react.componentWithProps
let make = (_props: props) => React.null
