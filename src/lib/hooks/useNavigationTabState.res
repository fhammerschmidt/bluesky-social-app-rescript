let useNavigationTabState = () =>
  ReactNavigation.useNavigationState(state => {
    let inside = tab => NavigationRoutes.getTabState(state, tab) !== Outside
    let flags: NavigationRoutes.tabFlags = {
      isAtHome: inside("Home"),
      isAtSearch: inside("Search"),
      isAtAtmosphere: inside("Atmosphere"),
      isAtFeeds: inside("Feeds"),
      isAtLists: inside("Lists"),
      isAtBookmarks: inside("Bookmarks"),
      isAtSettings: inside("Settings"),
      isAtNotifications: inside("Notifications"),
      isAtMyProfile: inside("MyProfile"),
      isAtMessages: inside("Messages"),
    }

    // React Navigation's pre-hydration selector can leave all tabs inactive.
    if (
      !flags.isAtHome &&
      !flags.isAtSearch &&
      !flags.isAtAtmosphere &&
      !flags.isAtFeeds &&
      !flags.isAtLists &&
      !flags.isAtNotifications &&
      !flags.isAtBookmarks &&
      !flags.isAtSettings &&
      !flags.isAtMyProfile &&
      !flags.isAtMessages
    ) {
      {...flags, isAtHome: true}
    } else {
      flags
    }
  })
