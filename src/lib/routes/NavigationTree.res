module Stack = NavigationStack
module Registry = NavigationStack.Registry
module Ui = RescriptUi
module Nav = ReactNavigation

let homeTab = CreateNativeStackNavigatorWithAuth.createNativeStackNavigatorWithAuth(None)
let searchTab = CreateNativeStackNavigatorWithAuth.createNativeStackNavigatorWithAuth(None)
let notificationsTab = CreateNativeStackNavigatorWithAuth.createNativeStackNavigatorWithAuth(None)
let myProfileTab = CreateNativeStackNavigatorWithAuth.createNativeStackNavigatorWithAuth(None)
let messagesTab = CreateNativeStackNavigatorWithAuth.createNativeStackNavigatorWithAuth(None)
let secondaryTab = CreateNativeStackNavigatorWithAuth.createNativeStackNavigatorWithAuth(None)
let flat = CreateNativeStackNavigatorWithAuth.createNativeStackNavigatorWithAuth(None)
let tab = Stack.createBottomTabNavigator()

@module("#/features/followingV2/home/FollowingHomeRoute")
external homeScreen: Registry.screenComponent = "HomeScreen"

@module("#/screens/Search") external searchScreen: Registry.screenComponent = "SearchScreen"

@module("#/screens/Notifications/NotificationsScreen")
external notificationsScreen: Registry.screenComponent = "NotificationsScreen"

@module("#/view/screens/Profile") external profileScreen: Registry.screenComponent = "ProfileScreen"

@module("#/screens/Messages/ChatList")
external messagesScreen: Registry.screenComponent = "MessagesScreen"

@module("#/screens/Messages/components/splitView/MessagesSplitViewLayout")
external splitLayout: Registry.screenLayout = "renderMessagesSplitViewLayout"

let screenOptions = (theme: Ui.theme): Stack.navigatorOptions => {
  fullScreenGestureEnabled: true,
  headerShown: false,
  contentStyle: NativeStyle.Object(theme.atoms.bg),
}

let title = (message, unread) =>
  Headings.bskyTitle(Lingui.translate(Lingui.global, message), unread)

module SecondaryTab = {
  @react.component
  let make = (~initialRouteName) => {
    let theme = Ui.useTheme()
    React.jsx(
      Stack.navigator(secondaryTab),
      {
        screenOptions: screenOptions(theme),
        initialRouteName,
        children: NavigationRegistry.commonScreens(secondaryTab, None),
      },
    )
  }
}

module AtmosphereTab = {
  @react.component let make = () => <SecondaryTab initialRouteName="Atmosphere" />
}

module FeedsTab = {
  @react.component let make = () => <SecondaryTab initialRouteName="Feeds" />
}

module ListsTab = {
  @react.component let make = () => <SecondaryTab initialRouteName="Lists" />
}

module BookmarksTab = {
  @react.component let make = () => <SecondaryTab initialRouteName="Bookmarks" />
}

module SettingsTab = {
  @react.component let make = () => <SecondaryTab initialRouteName="Settings" />
}

let navigateTab = (navigation, tab: TabToNavItem.sidebarTab) => {
  let state = Nav.getState(navigation)
  let name = (tab :> string) ++ "Tab"
  switch NavigationRoutes.getTabState(Some(state), tab :> string) {
  | InsideAtRoot => Events.emitSoftReset()
  | Inside =>
    let target =
      Nav.stateRoutes(state)
      ->Array.find(route => Nav.routeName(route) === name)
      ->Option.flatMap(Nav.routeState)
      ->Option.flatMap(Nav.stateKey)
    switch target {
    | Some(target) if target !== "" =>
      Nav.dispatch(
        navigation,
        JsObject.copyWithOverrides(Nav.stackPopToTop(), dict{"target": JsValue.toUnknown(target)}),
      )
    | _ => Nav.resetToTab(navigation, {index: 0, routes: [{name: name}]})
    }
  | Outside => Nav.navigate(navigation, name)
  }
}

module NativeTabBar = {
  @react.componentWithProps
  let make = (props: Stack.tabBarProps) => {
    let {gtMobile} = Breakpoints.useBreakpoints()
    let {hasSession, currentAccount} = SessionContexts.useSession()
    let onboarding = ShellOnboarding.useOnboardingState()
    let {showLoggedOut} = LoggedOutState.useLoggedOutView()
    let {footerHeight} = ShellLayout.useShellLayout()
    let currentRouteName = Nav.routeName(
      NavigationRoutes.getCurrentRoute(Some(Stack.tabBarState(props))),
    )
    let mode = NativeTabBarVisibility.mode({
      gtMobile,
      hasSession,
      signupQueued: currentAccount
      ->Option.flatMap(account => account.signupQueued)
      ->Option.getOr(false),
      showLoggedOut,
      onboardingActive: onboarding.isActive,
      isVideoFeed: currentRouteName === "VideoFeed",
      isFullScreen: AppEnv.isAndroid && currentRouteName === "PostImage",
    })
    React.useEffect2(() => {
      if mode !== NativeTabBarVisibility.BottomBar {
        Reanimated.set(footerHeight, 0.)
      }
      None
    }, (mode, footerHeight))
    let navigation = Stack.tabBarNavigation(props)
    switch mode {
    | Hidden => React.null
    | TabletSidebar =>
      <LeftNav routeName=currentRouteName onNavigateTab={navigateTab(navigation, _)} />
    | BottomBar => <BottomBar navigation />
    }
  }
}

module HomeTab = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    let {gtMobile} = Breakpoints.useBreakpoints()
    let blurred: Registry.staticOptions = if Ui.isLiquidGlass && !gtMobile {
      {
        headerShown: true,
        headerTransparent: true,
        headerTitle: "",
        headerBackVisible: false,
        scrollEdgeEffects: {top: #soft},
      }
    } else {
      {}
    }
    React.jsxs(
      Stack.navigator(homeTab),
      {
        screenOptions: screenOptions(theme),
        initialRouteName: "Home",
        children: React.array([
          React.jsx(
            Registry.screen(homeTab),
            {name: "Home", getComponent: () => homeScreen, options: Registry.Static(blurred)},
          ),
          React.jsx(
            Registry.screen(homeTab),
            {name: "Start", getComponent: () => homeScreen, options: Registry.Static(blurred)},
          ),
          NavigationRegistry.commonScreens(homeTab, None),
        ]),
      },
    )
  }
}

module SearchTab = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    React.jsxs(
      Stack.navigator(searchTab),
      {
        screenOptions: screenOptions(theme),
        initialRouteName: "Search",
        children: React.array([
          React.jsx(Registry.screen(searchTab), {name: "Search", getComponent: () => searchScreen}),
          NavigationRegistry.commonScreens(searchTab, None),
        ]),
      },
    )
  }
}

module NotificationsTab = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    React.jsxs(
      Stack.navigator(notificationsTab),
      {
        screenOptions: screenOptions(theme),
        initialRouteName: "Notifications",
        children: React.array([
          React.jsx(
            Registry.screen(notificationsTab),
            {
              name: "Notifications",
              getComponent: () => notificationsScreen,
              options: Registry.Static({requireAuth: true}),
            },
          ),
          NavigationRegistry.commonScreens(notificationsTab, None),
        ]),
      },
    )
  }
}

module MyProfileTab = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    React.jsxs(
      Stack.navigator(myProfileTab),
      {
        screenOptions: screenOptions(theme),
        initialRouteName: "MyProfile",
        children: React.array([
          React.jsx(
            Registry.screen(myProfileTab),
            {
              name: "MyProfile",
              getComponent: () => profileScreen,
              initialParams: {"name": "me", "hideBackButton": true},
            },
          ),
          NavigationRegistry.commonScreens(myProfileTab, None),
        ]),
      },
    )
  }
}

module MessagesTab = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    React.jsxs(
      Stack.navigator(messagesTab),
      {
        screenOptions: screenOptions(theme),
        initialRouteName: "Messages",
        children: React.array([
          React.jsx(
            Registry.screen(messagesTab),
            {
              name: "Messages",
              getComponent: () => messagesScreen,
              options: Registry.Dynamic(
                ({route}) => {
                  requireAuth: true,
                  animationTypeForReplace: Registry.animationParams(route)
                  ->Option.flatMap(params => params.animation)
                  ->Option.getOr(#push),
                },
              ),
            },
          ),
          NavigationRegistry.commonScreens(messagesTab, None),
        ]),
      },
    )
  }
}

module TabsNavigatorView = {
  @react.component
  let make = (~layout) => {
    let tabBar = React.useCallback0(props => React.jsx(NativeTabBar.make, props))
    let screen = (name, component) =>
      React.jsx(Registry.screen(tab), {name, getComponent: () => Registry.component(component)})
    React.jsxs(
      Stack.navigator(tab),
      {
        initialRouteName: "HomeTab",
        backBehavior: #initialRoute,
        screenOptions: {headerShown: false, lazy: true},
        tabBar,
        layout,
        children: React.array([
          screen("HomeTab", HomeTab.make),
          screen("SearchTab", SearchTab.make),
          screen("MessagesTab", MessagesTab.make),
          screen("NotificationsTab", NotificationsTab.make),
          screen("MyProfileTab", MyProfileTab.make),
          screen("AtmosphereTab", AtmosphereTab.make),
          screen("FeedsTab", FeedsTab.make),
          screen("ListsTab", ListsTab.make),
          screen("BookmarksTab", BookmarksTab.make),
          screen("SettingsTab", SettingsTab.make),
        ]),
      },
    )
  }
}

module FlatNavigatorView = {
  @react.component
  let make = (~layout) => {
    let theme = Ui.useTheme()
    let numUnread = Unread.useUnreadNotifications()
    let unread = Some(numUnread)
    let screenListeners = UseWebScrollRestoration.useWebScrollRestoration()
    let screen = (name, component, options) =>
      React.jsx(
        Registry.screen(flat),
        {name, getComponent: () => component, options: Registry.Static(options)},
      )
    React.jsxs(
      Stack.navigator(flat),
      {
        layout,
        ?screenListeners,
        screenOptions: screenOptions(theme),
        children: React.array([
          screen("Home", homeScreen, {title: title(Lingui.msgTag`Home`, unread)}),
          screen("Search", searchScreen, {title: title(Lingui.msgTag`Explore`, unread)}),
          screen(
            "Notifications",
            notificationsScreen,
            {title: title(Lingui.msgTag`Notifications`, unread), requireAuth: true},
          ),
          React.jsx(
            Registry.screen(flat),
            {
              name: "Messages",
              getComponent: () => messagesScreen,
              options: Registry.Static({
                title: title(Lingui.msgTag`Messages`, unread),
                requireAuth: true,
              }),
              layout: splitLayout,
            },
          ),
          screen("Start", homeScreen, {title: title(Lingui.msgTag`Home`, unread)}),
          NavigationRegistry.commonScreens(flat, unread),
        ]),
      },
    )
  }
}

let \"TabsNavigator" = TabsNavigatorView.make
let \"FlatNavigator" = FlatNavigatorView.make
