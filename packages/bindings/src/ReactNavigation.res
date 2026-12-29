@module("@react-navigation/native") external useIsFocused: unit => bool = "useIsFocused"

@module("@react-navigation/native")
external useFocusEffect: (unit => unit) => unit = "useFocusEffect"

@module("@react-navigation/native")
external useFocusEffectCleanup: (unit => unit => unit) => unit = "useFocusEffect"

type navigation
@send external isFocused: navigation => bool = "isFocused"
@send external replace: (navigation, string) => unit = "replace"

@send external canGoBack: navigation => bool = "canGoBack"
@send external goBack: navigation => unit = "goBack"

@send
external navigateWithPop: (navigation, string, option<'params>, {"pop": bool}) => unit = "navigate"

@module("@react-navigation/native")
external usePreventRemove: (bool, unit => unit) => unit = "usePreventRemove"

type action
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
@send external dispatch: (navigation, action) => unit = "dispatch"

@send external replaceWithParams: (navigation, string, 'params) => unit = "replace"

@send external push: (navigation, string, 'params) => unit = "push"

type state
@get @return(nullable) external stateKey: state => option<string> = "key"

@send
external resetToTab: (navigation, {index: int, routes: array<{name: string}>}) => unit = "reset"

@module("@react-navigation/native") @scope("StackActions")
external stackPopToTop: unit => action = "popToTop"

@send external getState: navigation => state = "getState"

@send external navigate: (navigation, string) => unit = "navigate"
@send external navigateWithParams: (navigation, string, 'params) => unit = "navigate"
@send external popToTop: navigation => unit = "popToTop"

@send external setGestureEnabled: (navigation, {"gestureEnabled": bool}) => unit = "setOptions"

type lifecycleEvent = [#focus | #beforeRemove | #blur]

@send
external addLifecycleListener: (navigation, lifecycleEvent, unit => unit) => unit => unit =
  "addListener"

@send
external removeLifecycleListener: (navigation, lifecycleEvent, unit => unit) => unit =
  "removeListener"

@send external replaceParams: (navigation, 'params) => unit = "replaceParams"
@send external setParams: (navigation, 'params) => unit = "setParams"
// Some navigation callers intentionally destructure the already-bound function.
@get external navigateFunction: navigation => string => unknown = "navigate"

@send external goBackResult: navigation => unknown = "goBack"

@module("@react-navigation/native")
external useFocusEffectOptionalCleanup: (unit => option<unit => unit>) => unit = "useFocusEffect"

type route<'params> = {params: 'params}

@module("@react-navigation/native")
external useRoute: unit => route<'params> = "useRoute"

@send external pushRoute: (navigation, string) => unit = "push"

@send @return(nullable) external getParent: navigation => option<navigation> = "getParent"
@send @return(nullable) external getStateOptional: navigation => option<state> = "getState"
@get external routeNames: state => option<array<string>> = "routeNames"

@module("@react-navigation/native") @scope("StackActions")
external stackPush: (string, option<'params>) => action = "push"

@module("@react-navigation/native") @scope("StackActions")
external stackReplace: (string, option<'params>) => action = "replace"

// Navigation can expose partially rehydrated stack states; the actual route
// records are forwarded untouched to the caller.
type stateRoute
@get external stateRoutes: state => array<stateRoute> = "routes"
@get @return(nullable) external stateRoutesOptional: state => option<array<stateRoute>> = "routes"
@get @return(nullable) external stateIndex: state => option<int> = "index"
@get external routeName: stateRoute => string = "name"
@get @return(nullable) external routeState: stateRoute => option<state> = "state"
@get @return(nullable) external routeParams: stateRoute => option<dict<unknown>> = "params"
type defaultRoute = {name: string, params: option<dict<unknown>>}
external routeFromDefault: defaultRoute => stateRoute = "%identity"

type existingRoute = {name: string, params?: dict<string>}
type flatState = {index: int, routes: array<existingRoute>}
type nestedState = {index: int, routes: array<{name: string, state: flatState}>}
// These are native React Navigation state object shapes, not wrappers.
external stateFromFlat: flatState => state = "%identity"
external stateFromNested: nestedState => state = "%identity"

@module("@react-navigation/native")
external useNavigationState: (option<state> => 'a) => 'a = "useNavigationState"

type linkingActionOptions = {screens?: dict<{initialRouteName: string}>}

@module("@react-navigation/native")
external getActionFromState: (state, option<linkingActionOptions>) => option<action> =
  "getActionFromState"

type stateEvent = {data: {state: state}}

@send
external addStateListener: (navigation, @as("state") _, stateEvent => unit) => unit => unit =
  "addListener"

@send
external addStateListenerCallback: (navigation, @as("state") _, unit => unit) => unit => unit =
  "addListener"

@send
external removeStateListenerCallback: (navigation, @as("state") _, unit => unit) => unit =
  "removeListener"

@send external setTitle: (navigation, {title: string}) => unit = "setOptions"

@send
external addUnsafeActionListener: (
  navigation,
  @as("__unsafe_action__") _,
  unit => unit,
) => unit => unit = "addListener"

@send
external removeUnsafeActionListener: (
  navigation,
  @as("__unsafe_action__") _,
  unit => unit,
) => unit = "removeListener"

// The native container owns the ref and calls its bound methods asynchronously.
type containerRef

@module("@react-navigation/native")
external createContainerRef: unit => containerRef = "createNavigationContainerRef"

@send external isReady: containerRef => bool = "isReady"
@send @return(nullable) external getRootState: containerRef => option<state> = "getRootState"

@send @return(nullable)
external getCurrentRoute: containerRef => option<stateRoute> = "getCurrentRoute"

@send external dispatchContainer: (containerRef, action) => unit = "dispatch"
@send external containerCanGoBack: containerRef => bool = "canGoBack"

@send
external addContainerStateListener: (containerRef, @as("state") _, unit => unit) => unit => unit =
  "addListener"

@send
external removeContainerStateListener: (containerRef, @as("state") _, unit => unit) => unit =
  "removeListener"

@module("@react-navigation/native") @scope("CommonActions")
external commonNavigate: (string, 'params) => action = "navigate"

type theme
@module("@react-navigation/native") external defaultTheme: theme = "DefaultTheme"
@module("@react-navigation/native") external darkTheme: theme = "DarkTheme"

type linking = {
  "prefixes": array<string>,
  "getPathFromState": option<state> => string,
  "getStateFromPath": string => option<state>,
  "getActionFromState": (state, option<linkingActionOptions>) => option<action>,
}

module Container = {
  type props = {
    @as("ref") containerRef: containerRef,
    linking: option<linking>,
    theme: theme,
    onStateChange: unit => unit,
    onReady: unit => unit,
    navigationInChildEnabled: bool,
    children: option<React.element>,
  }

  @module("@react-navigation/native") external make: React.component<props> = "NavigationContainer"
}

@module("@react-navigation/native") @scope("CommonActions")
external commonNavigateName: string => action = "navigate"

@module("@react-navigation/native") @scope("CommonActions")
external commonNavigateDestination: 'destination => action = "navigate"

@module("@react-navigation/native") @scope("CommonActions")
external commonReset: 'state => action = "reset"

@module("@react-navigation/native") @scope("StackActions")
external stackReplaceName: string => action = "replace"

@send external dispatchWithState: (navigation, state => action) => unit = "dispatch"
type routeRecord<'params> = {name: string, params: 'params}
external routeFromRecord: routeRecord<'params> => stateRoute = "%identity"
