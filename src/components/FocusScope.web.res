type props = {children: React.element}

@react.componentWithProps
let make = ({children}: props) =>
  <RadixFocus.Scope loop=true asChild=true trapped=true>{children}</RadixFocus.Scope>

let \"FocusScope" = make
