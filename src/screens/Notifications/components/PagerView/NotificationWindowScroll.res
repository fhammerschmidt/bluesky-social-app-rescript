let useWindowScrollPerPage = selectedPage => {
  let isFocused = ReactNavigation.useIsFocused()
  let scrollYs = React.useRef(Map.make())
  let shownPage = React.useRef(selectedPage)
  React.useEffect1(() =>
    if isFocused {
      let onScroll = () =>
        scrollYs.current->Map.set(shownPage.current, BrowserNavigation.scrollY)->ignore
      BrowserNavigation.addPassiveWindowScroll(onScroll)
      Some(() => BrowserNavigation.removeWindowScroll(onScroll))
    } else {
      None
    }
  , [isFocused])
  React.useLayoutEffect1(() => {
    if selectedPage !== shownPage.current {
      shownPage.current = selectedPage
      BrowserNavigation.scrollWindowTo({
        top: scrollYs.current->Map.get(selectedPage)->Option.getOr(0.0),
        behavior: #instant,
      })
    }
    None
  }, [selectedPage])
}
