type props = {
  children: React.element,
  did: string,
  disable?: bool,
  inline?: bool,
  style?: NativeStyle.t,
}

@react.componentWithProps
let make = ({children}: props) => children

let \"ProfileHoverCard" = make
