import {type CommonNavigationDestination} from '#/lib/routes/types'

export {FlatNavigator, TabsNavigator} from '#/lib/routes/NavigationTree'
export function RoutesContainer(
  props: React.PropsWithChildren<{restricted?: boolean}>,
): React.JSX.Element
export function isNavigationReady(): boolean
export function navigate(
  destination: CommonNavigationDestination,
): Promise<void>
export function navigateToPath(path: string): Promise<void>
export function reset(): Promise<void>
export function resetToTab(
  tabName: 'Home' | 'Search' | 'Messages' | 'Notifications',
): void
