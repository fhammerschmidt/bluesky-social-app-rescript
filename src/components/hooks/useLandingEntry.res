let useLandingEntry = () => {
  let (ready, setReady) = ReactState.useBoolState(false)
  let setActiveStarterPack = Landing.useSetActiveStarterPack()
  React.useEffect1(() => {
    let href = BrowserLocation.href(BrowserLocation.location)
    let url = Url.make(href)
    switch StarterPack.httpStarterPackUriToAtUri(Nullable.make(href)) {
    | Null.Value(uri) if uri !== "" =>
      let isClip = Url.get(Url.searchParams(url), "clip") === Null.make("true")
      setActiveStarterPack(Some({uri, isClip}))
    | _ => ()
    }
    setReady(true)
    None
  }, [setActiveStarterPack])
  ready
}
