type childrenProps = {children?: React.element}
type emptyProps = {key?: string}

type group = {
  @as("Provider") provider: React.component<childrenProps>,
  @as("Portal") portal: React.component<childrenProps>,
  @as("Outlet") outlet: React.component<emptyProps>,
}

@module("#/components/Portal") external createGroup: unit => group = "createPortalGroup"
