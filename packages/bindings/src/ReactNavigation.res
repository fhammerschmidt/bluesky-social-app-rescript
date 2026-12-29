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
