type constructor
@module("./stub") external fallback: constructor = "default"
@get external nativeChannel: BrowserNavigation.windowObject => constructor = "BroadcastChannel"

let default = if JsObject.hasProperty(BrowserNavigation.globalWindow, "BroadcastChannel") {
  nativeChannel(BrowserNavigation.globalWindow)
} else {
  fallback
}
