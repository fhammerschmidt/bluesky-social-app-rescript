type props = {
  gtMobile: bool,
  hasSession: bool,
  signupQueued: bool,
  showLoggedOut: bool,
  onboardingActive: bool,
  isVideoFeed: bool,
  isFullScreen?: bool,
}

type mode = Hidden | TabletSidebar | BottomBar

let mode = (
  {
    gtMobile,
    hasSession,
    signupQueued,
    showLoggedOut,
    onboardingActive,
    isVideoFeed,
    ?isFullScreen,
  }: props,
) => {
  let authSurface = !hasSession || signupQueued || showLoggedOut || onboardingActive
  if isFullScreen->Option.getOr(false) || (gtMobile && authSurface) {
    Hidden
  } else if gtMobile && !authSurface && !isVideoFeed {
    TabletSidebar
  } else {
    BottomBar
  }
}

type visibility = {showTabletSidebar: bool, hideTabBar: bool}

let getNativeTabBarVisibility = props =>
  switch mode(props) {
  | Hidden => {showTabletSidebar: false, hideTabBar: true}
  | TabletSidebar => {showTabletSidebar: true, hideTabBar: false}
  | BottomBar => {showTabletSidebar: false, hideTabBar: false}
  }
