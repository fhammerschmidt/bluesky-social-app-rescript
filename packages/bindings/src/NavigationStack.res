// Native Stack's open SDK objects are forwarded untouched. Only the fields
// consumed by the application are projected here.
type navigatorProps = dict<unknown>
type route = {key: string, name: string, params?: dict<unknown>}
type state = {index: int, key: string, routes: array<route>}
type options = {requireAuth?: bool}
type descriptor
@get external options: descriptor => options = "options"
type descriptors = dict<descriptor>
type describe
type router

type builderInput = {
  id: option<unknown>,
  initialRouteName: option<string>,
  @as("UNSTABLE_routeNamesChangeBehavior") routeNamesChangeBehavior: option<unknown>,
  children: React.element,
  layout: option<unknown>,
  screenListeners: option<unknown>,
  screenOptions: option<unknown>,
  screenLayout: option<unknown>,
  @as("UNSTABLE_router") unstableRouter: option<unknown>,
}

@get external id: navigatorProps => option<unknown> = "id"
@get external initialRouteName: navigatorProps => option<string> = "initialRouteName"

@get
external routeNamesChangeBehavior: navigatorProps => option<unknown> =
  "UNSTABLE_routeNamesChangeBehavior"

@get external children: navigatorProps => React.element = "children"
@get external layout: navigatorProps => option<unknown> = "layout"
@get external screenListeners: navigatorProps => option<unknown> = "screenListeners"
@get external screenOptions: navigatorProps => option<unknown> = "screenOptions"
@get external screenLayout: navigatorProps => option<unknown> = "screenLayout"
@get external unstableRouter: navigatorProps => option<unknown> = "UNSTABLE_router"
type contentProps = {children: React.element}

type result = {
  state: state,
  describe: describe,
  descriptors: descriptors,
  navigation: ReactNavigation.navigation,
  @as("NavigationContent") navigationContent: React.component<contentProps>,
}

@module("@react-navigation/native") external stackRouter: router = "StackRouter"

@module("@react-navigation/native")
external useNavigationBuilder: (router, builderInput) => result = "useNavigationBuilder"

type tabPressEvent = {defaultPrevented: bool}

@get @return(nullable)
external listener: ReactNavigation.navigation => option<unknown> = "addListener"

@send
external addTabPressListener: (
  ReactNavigation.navigation,
  @as("tabPress") _,
  tabPressEvent => unit,
) => unit => unit = "addListener"

@send external isFocused: ReactNavigation.navigation => bool = "isFocused"

type viewOverrides = {
  state: state,
  navigation: ReactNavigation.navigation,
  descriptors: descriptors,
  describe: describe,
}

type viewProps

@val @scope("Object")
external viewProps: (@as(json`{}`) _, dict<unknown>, viewOverrides) => viewProps = "assign"

module View = {
  @module("@react-navigation/native-stack")
  external make: React.component<viewProps> = "NativeStackView"
}

type renderOverride = {render: unit => React.element}

@val @scope("Object")
external renderOverride: (@as(json`{}`) _, descriptor, renderOverride) => descriptor = "assign"

type staticConfig
type navigator

@module("@react-navigation/native")
external createFactory: React.component<navigatorProps> => option<staticConfig> => navigator =
  "createNavigatorFactory"

type focusEvent = {target?: string}
type screenListeners = {focus: focusEvent => unit}
type tabBarProps
@get external tabBarState: tabBarProps => ReactNavigation.state = "state"
@get external tabBarNavigation: tabBarProps => ReactNavigation.navigation = "navigation"
type layoutProps = {children: React.element}
type layoutCallback = layoutProps => React.element

type navigatorOptions = {
  headerShown: bool,
  fullScreenGestureEnabled?: bool,
  contentStyle?: NativeStyle.t,
  lazy?: bool,
}

type navigatorComponentProps = {
  initialRouteName?: string,
  backBehavior?: [#initialRoute],
  screenOptions?: navigatorOptions,
  tabBar?: tabBarProps => React.element,
  layout?: layoutCallback,
  screenListeners?: screenListeners,
  children: React.element,
}

@get external navigator: navigator => React.component<navigatorComponentProps> = "Navigator"

@module("@react-navigation/bottom-tabs")
external createBottomTabNavigator: unit => navigator = "createBottomTabNavigator"

module Registry = {
  type screenComponent
  external component: React.component<'a> => screenComponent = "%identity"
  type screenLayout

  type staticOptions = {
    title?: string,
    requireAuth?: bool,
    gestureEnabled?: bool,
    presentation?: [#fullScreenModal],
    animation?: [#slide_from_bottom],
    headerShown?: bool,
    headerTransparent?: bool,
    headerTitle?: string,
    headerBackVisible?: bool,
    scrollEdgeEffects?: {top: [#soft]},
    animationTypeForReplace?: [#push | #pop],
  }

  type optionRoute
  type titleParams = {name: string}
  type animationParams = {animation?: [#push | #pop]}
  @get external titleParams: optionRoute => titleParams = "params"
  @get @return(nullable) external animationParams: optionRoute => option<animationParams> = "params"
  type optionInput = {route: optionRoute}
  @unboxed type screenOptions = Static(staticOptions) | Dynamic(optionInput => staticOptions)

  type screenProps<'params> = {
    name: string,
    component?: screenComponent,
    getComponent?: unit => screenComponent,
    options?: screenOptions,
    initialParams?: 'params,
    layout?: screenLayout,
  }

  type groupProps = {screenLayout: screenLayout, children: React.element}
  @get external screen: navigator => React.component<screenProps<'params>> = "Screen"
  @get external group: navigator => React.component<groupProps> = "Group"
}

@module("@react-navigation/native-stack")
external createNativeStackNavigator: unit => navigator = "createNativeStackNavigator"
