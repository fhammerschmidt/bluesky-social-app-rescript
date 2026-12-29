// Foreground/background transitions do not measure session duration.
@react.component
let make = () => {
  let analytics = Analytics.useAnalytics()
  React.useEffect1(() => {
    let sub = AppState.onAppStateChange(state => {
      let event = state === #active ? "state:foreground" : "state:background"
      analytics.metric(event, dict{}, None)
    })
    Some(() => NativeApi.AppState.remove(sub))
  }, [analytics])
  React.null
}
