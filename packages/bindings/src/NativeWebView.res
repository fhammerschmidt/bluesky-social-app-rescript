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
