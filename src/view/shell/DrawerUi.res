module Style = NativeStyle
module Navigation = ReactNavigation
type navItem = [BottomBarUi.navItem | #feeds | #atmosphere | #lists | #saved | #settings]
type surface = [#drawer | #drawerHeader]
type metric = {item: navItem, surface: surface}
@send external navClick: (PostUi.analytics, @as("nav:click") _, metric) => unit = "metric"

@module("#/lib/routes/navigation")
external navigationAction: TabToNavItem.sidebarTab => Navigation.action = "getTabNavigationAction"

@module("#/lib/routes/navigation")
external navigationActionWithProfile: (
  TabToNavItem.sidebarTab,
  option<string>,
) => Navigation.action = "getTabNavigationAction"

@module("#/lib/routes/navigation")
external resetAction: TabToNavItem.sidebarTab => Navigation.action = "getTabResetAction"

let navigateInsideTab = (navigation, state, tab: TabToNavItem.sidebarTab) => {
  let tabName = (tab :> string)
  switch NavigationRoutes.getTabState(Some(state), tabName) {
  | NavigationRoutes.InsideAtRoot => Events.emitSoftReset()
  | Inside =>
    let target =
      Navigation.stateRoutes(state)
      ->Array.find(route => Navigation.routeName(route) === tabName ++ "Tab")
      ->Option.flatMap(Navigation.routeState)
      ->Option.flatMap(Navigation.stateKey)
    let action = switch target {
    | Some(target) if target !== "" =>
      JsObject.copyWithOverrides(
        Navigation.stackPopToTop(),
        dict{"target": JsValue.toUnknown(target)},
      )
    | _ => resetAction(tab)
    }
    Navigation.dispatch(navigation, action)
  | Outside => Navigation.dispatch(navigation, navigationAction(tab))
  }
}

let pressTab = (
  ~navigation,
  ~setDrawerOpen,
  ~currentAccount: option<SessionAccount.t>,
  ~analytics,
  ~surface,
  tab: TabToNavItem.sharedNavTab,
) => {
  navClick(analytics, {item: (TabToNavItem.navItem(tab) :> navItem), surface})
  let state = Navigation.getState(navigation)
  setDrawerOpen(false)
  if AppEnv.isWeb {
    Navigation.dispatch(
      navigation,
      navigationActionWithProfile(
        tab :> TabToNavItem.sidebarTab,
        currentAccount->Option.map(account => account.handle),
      ),
    )
  } else {
    navigateInsideTab(navigation, state, tab :> TabToNavItem.sidebarTab)
  }
}

type secondaryTab = [#Atmosphere | #Feeds | #Lists | #Bookmarks | #Settings]

let secondaryItem = (tab: secondaryTab): navItem =>
  switch tab {
  | #Atmosphere => #atmosphere
  | #Feeds => #feeds
  | #Lists => #lists
  | #Bookmarks => #saved
  | #Settings => #settings
  }

let navigateSecondary = (~navigation, ~setDrawerOpen, tab: secondaryTab) => {
  let tab = (tab :> TabToNavItem.sidebarTab)
  if AppEnv.isWeb {
    Navigation.dispatch(navigation, navigationAction(tab))
  } else {
    navigateInsideTab(navigation, Navigation.getState(navigation), tab)
  }
  setDrawerOpen(false)
}

type feedbackParams = {email: option<string>, handle: option<string>}
@module("#/lib/constants") external feedbackUrl: feedbackParams => string = "FEEDBACK_FORM_URL"
@module("#/lib/constants") external unreadCap: float = "UNREAD_NOTIFICATION_CAP"

@module("#/alf") @scope(("atoms", "pt_xl")) external paddingTopXl: float = "paddingTop"
@module("#/alf") @scope(("atoms", "gap_sm")) external gapSmValue: float = "gap"

module OtaNotice = {
  type props = {style: Style.t}

  @module("#/components/OTAChannelNotice")
  external make: React.component<props> = "OTAChannelNotice"
}

let icon = (icon: TEMPLATE.icon, theme: RescriptUi.theme) =>
  React.jsx(
    icon,
    dict{"width": JsValue.toUnknown(26.), "style": JsValue.toUnknown([theme.atoms.text])},
  )

@inline(never)
let countOrZero = (profile, getter) =>
  profile
  ->Nullable.toOption
  ->Option.flatMap(value => getter(value)->Nullable.toOption)
  ->Option.getOr(0.)

@inline(never)
let positiveCount = (profile, getter) => {
  let count = countOrZero(profile, getter)
  JsValue.isTruthy(count) ? count : 0.
}

let cap = i18n => Lingui.number(i18n, unreadCap - 1.)
type inviteMetric = {logContext: [#Drawer]}

@send
external inviteOpen: (PostUi.analytics, @as("invite:dialog:open") _, inviteMetric) => unit =
  "metric"

// The original React Compiler retains the formatted number until i18n identity or count changes.
@inline(never)
let useFormattedCount = (i18n, count) =>
  React.useMemo2(() => Format.formatCount(i18n, count), (i18n, count))
