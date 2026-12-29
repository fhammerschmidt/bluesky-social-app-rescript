type providerProps = {children: React.element}
let \"Provider": React.component<providerProps>

type active = {
  active: bool,
  setActive: unit => unit,
  currentActiveView: Null.t<string>,
  sendPosition: float => unit,
}

let useActiveVideoWeb: unit => active

let make: React.component<providerProps>
