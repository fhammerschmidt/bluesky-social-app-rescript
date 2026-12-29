// Based on @react-navigation/native-stack/src/navigators/createNativeStackNavigator.ts
// MIT License
// Copyright (c) 2017 React Navigation Contributors
module Stack = NavigationStack
module Nav = ReactNavigation
module Ui = RescriptUi

module SignupQueued = {
  @module("#/screens/SignupQueued")
  external make: React.component<SettingsScreenUi.emptyProps> = "SignupQueued"
}

module Onboarding = {
  @module("#/screens/Onboarding")
  external make: React.component<SettingsScreenUi.emptyProps> = "Onboarding"
}

module PolicyUpdateOverlay = {
  @module("#/components/PolicyUpdateOverlay")
  external make: React.component<SettingsScreenUi.emptyProps> = "PolicyUpdateOverlay"
}

type readiness = RequiresLogin | SignupQueued | LoggedOutOverlay | Onboarding | Ready

let readiness = (
  ~hasSession,
  ~requiresAuth,
  ~account: option<SessionAccount.t>,
  ~showLoggedOut,
  ~onboardingActive,
) =>
  if !hasSession && (requiresAuth || AppEnv.isNative) {
    RequiresLogin
  } else if (
    hasSession && account->Option.flatMap(account => account.signupQueued)->Option.getOr(false)
  ) {
    SignupQueued
  } else if showLoggedOut {
    LoggedOutOverlay
  } else if onboardingActive {
    Onboarding
  } else {
    Ready
  }

// Keep Home + focused + five most-recent remaining screens. Routes remain
// in navigation state, so browser history and back/forward are unchanged.
external qrParams: dict<unknown> => AppQrUrls.params = "%identity"
let maxCachedScreens = 5

let mountDescriptors = (
  recent: React.ref<array<string>>,
  state: Stack.state,
  activeRoute: Stack.route,
  descriptors: Stack.descriptors,
) => {
  let focusedKey = activeRoute.key
  let routeKeys = state.routes->Array.map(route => route.key)->Set.fromArray
  let lru = Array.concat(
    [focusedKey],
    recent.current->Array.filter(key => key !== focusedKey && Set.has(routeKeys, key)),
  )
  recent.current = lru
  let mounted = Set.fromArray([focusedKey])
  state.routes
  ->Array.find(route => route.name === "Home")
  ->Option.forEach(route => {
    if route.key !== "" {
      mounted->Set.add(route.key)->ignore
    }
  })
  let cached = ref(0)
  for key of Array.asIterable(lru) {
    if cached.contents >= maxCachedScreens {
      break
    }
    if !Set.has(mounted, key) {
      Set.add(mounted, key)->ignore
      cached.contents = cached.contents + 1
    }
  }
  let result = dict{}
  NativeControl.forInKeys(descriptors, key => {
    let descriptor = Dict.getUnsafe(descriptors, key)
    Dict.set(
      result,
      key,
      Set.has(mounted, key)
        ? descriptor
        : Stack.renderOverride(descriptor, {render: () => <NativeView />}),
    )
  })
  result
}

@react.componentWithProps
let make = (props: Stack.navigatorProps) => {
  let {state, describe, descriptors, navigation, navigationContent} = Stack.useNavigationBuilder(
    Stack.stackRouter,
    {
      id: Stack.id(props),
      initialRouteName: Stack.initialRouteName(props),
      routeNamesChangeBehavior: Stack.routeNamesChangeBehavior(props),
      children: Stack.children(props),
      layout: Stack.layout(props),
      screenListeners: Stack.screenListeners(props),
      screenOptions: Stack.screenOptions(props),
      screenLayout: Stack.screenLayout(props),
      unstableRouter: Stack.unstableRouter(props),
    },
  )
  React.useEffect3(() =>
    if Option.isSome(Stack.listener(navigation)) {
      Some(
        Stack.addTabPressListener(navigation, event => {
          let isFocused = Stack.isFocused(navigation)
          NativeView.requestAnimationFrame(
            () =>
              if state.index > 0 && isFocused && !event.defaultPrevented {
                Nav.dispatch(
                  navigation,
                  JsObject.copyWithOverrides(
                    Nav.stackPopToTop(),
                    dict{"target": JsValue.toUnknown(state.key)},
                  ),
                )
              },
          )->ignore
        }),
      )
    } else {
      None
    }
  , (navigation, state.index, state.key))
  let recent = React.useRef([])
  let {hasSession, currentAccount} = SessionContexts.useSession()
  let activeRoute = Array.getUnsafe(state.routes, state.index)
  let activeDescriptor = Dict.getUnsafe(descriptors, activeRoute.key)
  let requiresAuth = Stack.options(activeDescriptor).requireAuth->Option.getOr(false)
  let onboarding = ShellOnboarding.useOnboardingState()
  let {showLoggedOut} = LoggedOutState.useLoggedOutView()
  let {setShowLoggedOut} = LoggedOutState.useLoggedOutViewControls()
  let {isMobile} = UseWebMediaQueries.useWebMediaQueries()
  let {leftNavMinimal} = Breakpoints.useLayoutBreakpoints()
  switch readiness(
    ~hasSession,
    ~requiresAuth,
    ~account=currentAccount,
    ~showLoggedOut,
    ~onboardingActive=onboarding.isActive,
  ) {
  | RequiresLogin => <LoggedOut />
  | SignupQueued => <SignupQueued />
  | LoggedOutOverlay => <LoggedOut onDismiss={() => setShowLoggedOut(false)} />
  | Onboarding => <Onboarding />
  | Ready =>
    let finalDescriptors = AppEnv.isWeb
      ? mountDescriptors(recent, state, activeRoute, descriptors)
      : descriptors
    let rest = JsObject.omitBabelRest(
      props,
      [
        "id",
        "initialRouteName",
        "UNSTABLE_routeNamesChangeBehavior",
        "children",
        "layout",
        "screenListeners",
        "screenOptions",
        "screenLayout",
        "UNSTABLE_router",
      ],
    )
    let showBottomBar = hasSession ? isMobile : leftNavMinimal
    React.jsx(
      navigationContent,
      {
        children: <>
          <NativeView role=#main style=Ui.flex1>
            {React.jsx(
              Stack.View.make,
              Stack.viewProps(rest, {state, navigation, descriptors: finalDescriptors, describe}),
            )}
          </NativeView>
          {AppEnv.isWeb
            ? <>
                {showBottomBar ? <BottomBarWeb /> : <LeftNav routeName=activeRoute.name />}
                {!isMobile
                  ? <RightNav
                      routeName=activeRoute.name
                      routeParams=?{activeRoute.params->Option.map(qrParams)}
                    />
                  : ReactElements.falseNode}
              </>
            : ReactElements.falseNode}
          {hasSession ? <PolicyUpdateOverlay /> : ReactElements.falseNode}
        </>,
      },
    )
  }
}

let createNativeStackNavigatorWithAuth = config => Stack.createFactory(make)(config)
