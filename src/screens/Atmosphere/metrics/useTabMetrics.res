module Types = AtmosphereMetricTypes
type view = {page: int, isShowing: bool}
type result = {...view, onPageSelected: int => unit}

let useTabMetrics = (tabs: array<Types.tab>): result => {
  let analytics = PostUi.useAnalytics()
  let page = React.useRef(0)
  let isFocused = React.useRef(false)
  let isForeground = React.useRef(
    NativeApi.AppState.currentState->Nullable.toOption !== Some(#background),
  )
  let shownAt = React.useRef(None)
  let (view, setView) = React.useState((): view => {page: 0, isShowing: false})
  let startShowing = () => {
    if isFocused.current && isForeground.current && Option.isNone(shownAt.current) {
      shownAt.current = Some(Date.now())
      setView(prev => {...prev, isShowing: true})
    }
  }
  let stopShowing = endReason =>
    switch shownAt.current {
    | Some(start) =>
      PostUi.metricEvent(
        analytics,
        MetricEvent.atmosphereTabDuration,
        {tab: tabs[page.current]->Option.getOrThrow, durationMs: Date.now() - start, endReason},
      )
      shownAt.current = None
      setView(prev => {...prev, isShowing: false})
    | None => ()
    }
  let logDisplayed = (payload, index) => {
    PostUi.metricEvent(analytics, MetricEvent.atmosphereTabDisplayed, payload)
    setView(prev => {...prev, page: index})
  }
  ReactNavigation.useFocusEffectCleanup(
    FeedRootUi.useNonReactiveCallback(() => {
      isFocused.current = true
      logDisplayed({tab: tabs[page.current]->Option.getOrThrow}, page.current)
      startShowing()
      () => {
        stopShowing(#blurred)
        isFocused.current = false
      }
    }),
  )
  let onAppState = FeedRootUi.useNonReactiveCallback(state => {
    isForeground.current = state !== #background
    if isForeground.current {
      startShowing()
    } else {
      stopShowing(#backgrounded)
    }
  })
  React.useEffect1(() => {
    let sub = AppState.onAppStateChange(onAppState)
    Some(() => NativeApi.AppState.remove(sub))
  }, [onAppState])
  {
    page: view.page,
    isShowing: view.isShowing,
    onPageSelected: index => {
      // Native also reports the initial selection; only changes close a span.
      if index !== page.current {
        stopShowing(#switched)
        let previousTab = tabs[page.current]->Option.getOrThrow
        page.current = index
        logDisplayed({tab: tabs[index]->Option.getOrThrow, previousTab}, index)
        startShowing()
      }
    },
  }
}
