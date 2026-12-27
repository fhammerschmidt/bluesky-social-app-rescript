module Style = NativeStyle

type props = CaptchaWebViewTypes.props

let allowedHosts = [
  "bsky.social",
  "bsky.app",
  "staging.bsky.app",
  "staging.bsky.dev",
  "app.staging.bsky.dev",
  "js.hcaptcha.com",
  "newassets.hcaptcha.com",
  "api2.hcaptcha.com",
]

let safeHost = url =>
  try {Url.make(url)->Url.host} catch {
  | _ => "unparseable"
  }

@react.componentWithProps
let make = ({url, stateParam, ?state, onSuccess, onError, ?onBlockedLoad}: props) => {
  let serviceUrl = state->Option.map(state => state.serviceUrl)
  let redirectHost = React.useMemo1(() =>
    switch serviceUrl {
    | Some(serviceUrl) if serviceUrl !== "" =>
      Url.host(Url.make(serviceUrl)) === "staging.bsky.dev" ? "app.staging.bsky.dev" : "bsky.app"
    | _ => "bsky.app"
    }
  , [serviceUrl])
  let wasSuccessful = React.useRef(false)
  let onShouldStartLoadWithRequest = (event: NativeWebView.startLoadRequest) => {
    let host = safeHost(event.url)
    let allowed = Array.includes(allowedHosts, host)

    // Preserve the existing host-only policy and diagnostic for rejected subframes.
    if !allowed {
      onBlockedLoad->Option.forEach(onBlockedLoad => onBlockedLoad(host, event.isTopFrame))
    }
    allowed
  }
  let onNavigationStateChange = (event: NativeWebView.navigation) => {
    if !wasSuccessful.current {
      let url = Url.make(event.url)
      let host = Url.host(url)
      if host === redirectHost && Url.pathname(url) !== "/gate/signup" {
        let params = Url.searchParams(url)
        let code = Url.get(params, "code")
        switch code {
        | Null.Value(code) if Url.get(params, "state") === Null.make(stateParam) && code !== "" =>
          // The parent immediately replaces this WebView on success.
          wasSuccessful.current = true
          onSuccess(code)
        | _ => onError(StateMismatch({host: host}))
        }
      }
    }
  }
  <NativeWebView.NavigationView
    source={{uri: url}}
    javaScriptEnabled=true
    style={Style.Object(
      dict{
        "flex": JsValue.toUnknown(1),
        "backgroundColor": JsValue.toUnknown("transparent"),
        "borderRadius": JsValue.toUnknown(10),
      },
    )}
    onShouldStartLoadWithRequest
    onNavigationStateChange
    scrollEnabled=false
    onError={event => {
      let nativeEvent = event.nativeEvent
      onError(
        WebviewError({host: safeHost(nativeEvent.url), cause: JsValue.toUnknown(nativeEvent)}),
      )
    }}
    onHttpError={event => {
      let nativeEvent = event.nativeEvent
      onError(
        HttpError({
          host: safeHost(nativeEvent.url),
          statusCode: nativeEvent.statusCode,
          cause: JsValue.toUnknown(nativeEvent),
        }),
      )
    }}
  />
}

let \"CaptchaWebView" = make
