export function getNativeTabBarVisibility(props: {
  gtMobile: boolean
  hasSession: boolean
  signupQueued: boolean
  showLoggedOut: boolean
  onboardingActive: boolean
  isVideoFeed: boolean
  isFullScreen?: boolean
}): {showTabletSidebar: boolean; hideTabBar: boolean}
