type countProps = {count: float}

type props = {
  count: float,
  isToggled: bool,
  hasBeenToggled: bool,
  renderCount: countProps => React.element,
}

let \"CountWheel": React.component<props>
let make: React.component<props>
