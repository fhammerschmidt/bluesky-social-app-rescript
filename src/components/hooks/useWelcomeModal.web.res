type control = {isOpen: bool, @as("open") open_: unit => unit, close: unit => unit}

let useWelcomeModal = () => {
  let {hasSession} = SessionContexts.useSession()
  let (isOpen, setIsOpen) = ReactState.useBoolState(false)
  let open_ = () => setIsOpen(true)
  let close = () => setIsOpen(false)
  React.useEffect1(() => {
    if AppEnv.isWeb && !hasSession && typeof(BrowserNavigation.globalWindow) != #undefined {
      let isHomePage = BrowserLocation.pathname === "/"
      let hasModalBeenShown =
        BrowserStorage.getItem(BrowserStorage.localStorage, "welcomeModalShown") ===
          Null.make("true")
      if isHomePage && !hasModalBeenShown {
        // Mark before scheduling, including when a session change cancels the timer.
        BrowserStorage.setItem(
          BrowserStorage.localStorage,
          "welcomeModalShown",
          Nullable.make("true"),
        )
        let timer = Timer.setTimeout(open_, 1000.)
        Some(() => Timer.clearTimeout(timer))
      } else {
        None
      }
    } else {
      None
    }
  }, [hasSession])
  {isOpen, open_, close}
}
