import {type SidebarTab} from '#/lib/routes/tabToNavItem'

export const LEFT_NAV_STANDARD_WIDTH: 240
export const LEFT_NAV_MINIMAL_WIDTH: 80
export function DesktopLeftNav(props: {
  routeName: string
  onNavigateTab?: (tab: SidebarTab) => void
}): React.ReactNode
