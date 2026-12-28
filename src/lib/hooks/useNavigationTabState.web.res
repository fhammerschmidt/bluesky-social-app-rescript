let useNavigationTabState = () =>
  ReactNavigation.useNavigationState(state => {
    let current = NavigationRoutes.getCurrentRoute(state)->ReactNavigation.routeName

    (
      {
        isAtHome: current === "Home",
        isAtSearch: current === "Search",
        isAtAtmosphere: current === "Atmosphere",
        isAtFeeds: current === "Feeds",
        isAtLists: current === "Lists",
        isAtBookmarks: current === "Bookmarks",
        isAtSettings: current === "Settings",
        isAtNotifications: current === "Notifications",
        isAtMyProfile: current === "MyProfile",
        isAtMessages: current === "Messages",
      }: NavigationRoutes.tabFlags
    )
  })
