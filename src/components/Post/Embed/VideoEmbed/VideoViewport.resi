type props = {
  children: React.element,
  sendPosition: float => unit,
  isAnyViewActive: bool,
}

let \"ViewportObserver": React.component<props>
type nearScreenProps = {children: React.element}
let \"OnlyNearScreen": React.component<nearScreenProps>
