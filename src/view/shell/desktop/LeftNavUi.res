module Navigation = ReactNavigation
type navItem = DrawerUi.navItem
type metric = {item: navItem, surface: [#leftNav]}
@send external navClick: (PostUi.analytics, @as("nav:click") _, metric) => unit = "metric"
type icons = {inactive: TEMPLATE.icon, active: TEMPLATE.icon}

let tab = (item: navItem): TabToNavItem.sidebarTab =>
  switch item {
  | #home => #Home
  | #search => #Search
  | #chat => #Messages
  | #notifications => #Notifications
  | #profile => #MyProfile
  | #atmosphere => #Atmosphere
  | #feeds => #Feeds
  | #lists => #Lists
  | #saved => #Bookmarks
  | #settings => #Settings
  }

let isCurrentProfile = (route, currentAccount: option<SessionAccount.t>) =>
  NavigationRoutes.isCurrentProfileRoute({
    routeName: Navigation.routeName(route),
    profileName: ?{
      Navigation.routeName(route) === "Profile"
        ? Some(NavigationRoutes.profileParams(route).name)
        : None
    },
    currentHandle: ?{currentAccount->Option.map(account => account.handle)},
  })

let modifiedClick = event =>
  BrowserNavigation.clickCtrlKey(event) ||
  BrowserNavigation.clickMetaKey(event) ||
  BrowserNavigation.clickAltKey(event)

let navigatePath = (navigation, href) => {
  let (screen, params) = Routes.router.matchPath(href)
  Navigation.navigateWithPop(navigation, screen, Some(params), {"pop": true})
}

let profileHref = (account: SessionAccount.t) =>
  AvatarPreviewUi.makeProfileLink({did: account.did, handle: account.handle})

type otherAccount = {account: SessionAccount.t, profile: option<ProfileModeration.view>}

type switcher = {
  onPressSwitchAccount: (SessionAccount.t, SessionContextTypes.loginContext) => promise<unit>,
  pendingDid: Nullable.t<string>,
}

@module("#/lib/hooks/useAccountSwitcher")
external useAccountSwitcher: unit => switcher = "useAccountSwitcher"

type mentionParams = {mention: option<string>, logContext: [#Fab]}
type composer = {openComposer: mentionParams => unit}

@module("#/lib/hooks/useOpenComposer")
external useOpenComposer: unit => composer = "useOpenComposer"

type buttonLabel = {label: string}
type buttonPresentation = {style: NativeStyle.t, children: React.element}

// Radix owns an open native host prop object; add the app-owned button label
// and authoritative presentation without narrowing its existing fields.
@val @scope("Object")
external buttonTriggerProps: (buttonLabel, 'trigger, buttonPresentation) => Button.nodeProps =
  "assign"

let nullableProfile = profile =>
  switch profile {
  | Some(profile) => Nullable.make(profile)
  | None => Nullable.undefined
  }

let label = (translate, item: navItem) =>
  switch item {
  | #home => translate(Lingui.msgTag`Home`)
  | #search => translate(Lingui.msgTag`Explore`)
  | #chat => translate(Lingui.msgTag`Chat`)
  | #notifications => translate(Lingui.msgTag`Notifications`)
  | #profile => translate(Lingui.msgTag`Profile`)
  | #atmosphere => translate(Lingui.msgTag`Atmosphere`)
  | #feeds => translate(Lingui.msgTag`Feeds`)
  | #lists => translate(Lingui.msgTag`Lists`)
  | #saved => translate(Lingui.msg({message: "Saved", context: "link to bookmarks screen"}))
  | #settings => translate(Lingui.msgTag`Settings`)
  }

let icons = (item: navItem): icons =>
  switch item {
  | #home => {
      inactive: SvgIconHome.\"HomeOpen_Stroke2_Corner0_Rounded",
      active: SvgIconHome.\"HomeOpen_Filled_Corner0_Rounded",
    }
  | #search => {
      inactive: SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded",
      active: SvgIconMagnifyingGlass.\"MagnifyingGlass_Filled_Stroke2_Corner0_Rounded",
    }
  | #chat => {
      inactive: SvgIconMessage.\"Message_Stroke2_Corner0_Rounded",
      active: SvgIconMessage.\"Message_Stroke2_Corner0_Rounded_Filled",
    }
  | #notifications => {
      inactive: SvgIconBell.\"Bell_Stroke2_Corner0_Rounded",
      active: SvgIconBell.\"Bell_Filled_Corner0_Rounded",
    }
  | #profile => {
      inactive: SvgIconUserCircle.\"UserCircle_Stroke2_Corner0_Rounded",
      active: SvgIconUserCircle.\"UserCircle_Filled_Corner0_Rounded",
    }
  | #atmosphere => {
      inactive: SvgIconEarth.\"Earth_Stroke2_Corner0_Rounded",
      active: SvgIconEarth.\"Earth_Stroke2_Corner0_Rounded",
    }
  | #feeds => {
      inactive: SvgIconHashtag.\"Hashtag_Stroke2_Corner0_Rounded",
      active: SvgIconHashtag.\"Hashtag_Filled_Corner0_Rounded",
    }
  | #lists => {
      inactive: SvgIconBulletList.\"BulletList_Stroke2_Corner0_Rounded",
      active: SvgIconBulletList.\"BulletList_Filled_Corner0_Rounded",
    }
  | #saved => {
      inactive: SvgIconBookmark.\"Bookmark_Stroke2_Corner0_Rounded",
      active: SvgIconBookmark.\"Bookmark_Filled_Corner0_Rounded",
    }
  | #settings => {
      inactive: SvgIconSettings.\"SettingsGear2_Stroke2_Corner0_Rounded",
      active: SvgIconSettings.\"SettingsGear2_Filled_Corner0_Rounded",
    }
  }
