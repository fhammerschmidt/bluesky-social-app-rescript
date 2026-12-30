/** Logs app opens via universal/app links from the web QR card. */
let useLogAppQrOpen = (linkingUrl: Null.t<string>) => {
  let ax = PostUi.useAnalytics()
  let log = ReactState.useStringEffectEvent(url =>
    switch AppQrUrls.getAppQrOpenType(url) {
    | Value(context) => PostUi.metricEvent(ax, MetricEvent.appQrCardOpen, {context: context})
    | Null => ()
    }
  )
  React.useEffect1(() => {
    if AppEnv.isNative {
      switch linkingUrl {
      | Value(url) if url != "" => log(url)
      | _ => ()
      }
    }
    None
  }, [linkingUrl])
}
