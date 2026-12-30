let useBottomBarOffset = modifier => {
  let {isTabletOrDesktop} = UseWebMediaQueries.useWebMediaQueries()
  let {bottom} = NativeSafeArea.useInsets()
  let {hasSession} = SessionContexts.useSession()
  let hasNoBottomBar = isTabletOrDesktop && (AppEnv.isWeb || hasSession)
  (hasNoBottomBar ? 0. : Numbers.clamp(60. + bottom, 60., 75.)) + modifier->Option.getOr(0.)
}
