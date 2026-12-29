type action = {color: string, action: unit => unit, threshold: float, icon: TEMPLATE.icon}
type actions = {leftFirst?: action, leftSecond?: action, rightFirst?: action, rightSecond?: action}
type props = {children: React.element, actions: actions}

@react.componentWithProps
let make = ({children}: props) => children

let \"GestureActionView" = make
