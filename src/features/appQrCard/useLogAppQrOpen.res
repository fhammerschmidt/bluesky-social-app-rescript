@module("#/env") external isNative: bool = "IS_NATIVE"

/** Logs app opens via universal/app links from the web QR card. */
let useLogAppQrOpen = (linkingUrl: Null.t<string>) => {
  let ax = PostUi.useAnalytics()
  let log = Bindings.ReactState.useStringEffectEvent(url =>
    switch AppQrUrls.getAppQrOpenType(url) {
    | Value(context) =>
      PostUi.metric(ax, "appQrCard:open", dict{"context": Bindings.JsValue.toUnknown(context)})
    | Null => ()
    }
  )
  React.useEffect1(() => {
    if isNative {
      switch linkingUrl {
      | Value(url) if url != "" => log(url)
      | _ => ()
      }
    }
    None
  }, [linkingUrl])
}
