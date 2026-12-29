type props = {children: React.element}

@react.componentWithProps
let make = ({children}: props) => children

let \"Provider" = make
let noop = (_: string) => ()

let useHotkeysContext = () =>
  React.useMemo0((): ReactHotkeys.scopes => {enableScope: noop, disableScope: noop})
