type props = CaptchaWebViewTypes.props
let redirectHost = BrowserLocation.href(BrowserLocation.location)->Url.make->Url.host
let slowThreshold = 30000.0

// This read must stay inside the caller's try: cross-origin frames may throw.
@inline(never)
let getFrameHref = frame =>
  frame
  ->Nullable.toOption
  ->Option.flatMap(frame =>
    frame
    ->BrowserFrame.contentWindow
    ->Nullable.toOption
    ->Option.map(window => window->BrowserFrame.location->BrowserLocation.href)
  )

let styles = NativeApi.StyleSheet.create({
  "iframe": ReactDOM.Style.unsafeAddStyle(
    {},
    {"flex": 1, "borderWidth": 0, "borderRadius": 10, "backgroundColor": "transparent"},
  ),
})

@react.componentWithProps
let make = ({url, stateParam, onSuccess, onError, ?onSlow}: props) => {
  React.useEffect1(() => {
    let timeout = Timer.setTimeout(() => onSlow->Option.forEach(onSlow => onSlow()), slowThreshold)
    Some(() => Timer.clearTimeout(timeout))
  }, [onSlow])
  let onLoad = React.useCallback3(_ => {
    let frame = BrowserFrame.getById("captcha-iframe")
    try {
      switch getFrameHref(frame) {
      | Some(href) if href !== "" =>
        let url = Url.make(href)
        let host = Url.host(url)
        if host === redirectHost {
          let params = Url.searchParams(url)
          let code = Url.get(params, "code")
          if Url.get(params, "state") !== Null.make(stateParam) {
            onError(StateMismatch({host: host}))
          } else {
            switch code {
            | Null.Value(code) if code !== "" => onSuccess(code)
            | _ => onError(StateMismatch({host: host}))
            }
          }
        }
      | _ => ()
      }
    } catch {
    | _ => ()
    }
  }, (stateParam, onSuccess, onError))
  <iframe src=url style={styles["iframe"]} id="captcha-iframe" onLoad />
}

let \"CaptchaWebView" = make
