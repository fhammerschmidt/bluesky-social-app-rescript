type request = {url: string}
type source = {uri: string}

type props = {
  javaScriptEnabled: bool,
  onShouldStartLoadWithRequest: request => bool,
  mediaPlaybackRequiresUserAction: bool,
  allowsInlineMediaPlayback: bool,
  bounces: bool,
  allowsFullscreenVideo: bool,
  nestedScrollEnabled: bool,
  source: source,
  onLoad: unit => unit,
  style: NativeStyle.t,
  setSupportMultipleWindows: bool,
}

@module("react-native-webview") external make: React.component<props> = "WebView"

// General navigation/error callbacks used by native WebView surfaces.
type navigation = {url: string}
type startLoadRequest = {url: string, isTopFrame: bool}
type errorDetails = {url: string}
type httpErrorDetails = {url: string, statusCode: float}
type errorEvent = {nativeEvent: errorDetails}
type httpErrorEvent = {nativeEvent: httpErrorDetails}

module NavigationView = {
  type props = {
    source: source,
    javaScriptEnabled: bool,
    style: NativeStyle.t,
    onShouldStartLoadWithRequest: startLoadRequest => bool,
    onNavigationStateChange: navigation => unit,
    scrollEnabled: bool,
    onError: errorEvent => unit,
    onHttpError: httpErrorEvent => unit,
  }

  @module("react-native-webview") external make: React.component<props> = "WebView"
}
