type childrenProps = {children?: React.element}
type outletProps = {}

type group = {
  @as("Provider") provider: React.component<childrenProps>,
  @as("Outlet") outlet: React.component<outletProps>,
  @as("Portal") portal: React.component<childrenProps>,
}

let createPortalGroup: unit => group

module ProviderView: {
  let make: React.component<childrenProps>
}

module OutletView: {
  let make: React.component<outletProps>
}

let make: React.component<childrenProps>
let \"Provider": React.component<childrenProps>
let \"Outlet": React.component<outletProps>
let \"Portal": React.component<childrenProps>
