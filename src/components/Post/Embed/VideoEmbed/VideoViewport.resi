type props = {
  children: React.element,
  sendPosition: float => unit,
  isAnyViewActive: bool,
}

let \"ViewportObserver": React.component<props>
type nearScreenProps = {children: React.element}
let \"OnlyNearScreen": React.component<nearScreenProps>

module Observer: {
  let make: React.component<props>
}

module NearScreen: {
  let make: React.component<nearScreenProps>
}
