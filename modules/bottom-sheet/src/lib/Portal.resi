type childrenProps = {children?: React.element}
type outletProps = {}

type group = {
  @as("Provider") provider: React.component<childrenProps>,
  @as("Outlet") outlet: React.component<outletProps>,
  @as("Portal") portal: React.component<childrenProps>,
}

let createPortalGroup: unit => group
let createPortalGroup_INTERNAL: unit => group
