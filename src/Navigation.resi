type destination<'params> = NavigationActionTypes.destination<'params>
type primaryTab = [#Home | #Search | #Messages | #Notifications]
let isNavigationReady: unit => bool
let navigate: destination<'params> => promise<unit>
let navigateToPath: string => promise<unit>
let reset: unit => promise<unit>
let resetToTab: primaryTab => unit

type props = {children?: React.element, restricted?: bool}
let make: React.component<props>
let \"RoutesContainer": React.component<props>

let \"FlatNavigator": React.component<
  NavigationTree.FlatNavigatorView.props<NavigationStack.layoutCallback>,
>

let \"TabsNavigator": React.component<
  NavigationTree.TabsNavigatorView.props<NavigationStack.layoutCallback>,
>
