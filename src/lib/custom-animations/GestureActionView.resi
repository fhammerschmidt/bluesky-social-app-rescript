type action = {color: string, action: unit => unit, threshold: float, icon: TEMPLATE.icon}
type actions = {leftFirst?: action, leftSecond?: action, rightFirst?: action, rightSecond?: action}
type props = {children: React.element, actions: actions}
let make: React.component<props>
let \"GestureActionView": React.component<props>
