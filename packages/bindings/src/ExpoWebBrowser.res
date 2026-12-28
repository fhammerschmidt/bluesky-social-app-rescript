type dismissResult = {@as("type") kind: [#dismiss]}

@module("expo-web-browser")
external dismissBrowser: unit => promise<dismissResult> = "dismissBrowser"

type presentationStyle = [#fullScreen]

@module("expo-web-browser") @scope("WebBrowserPresentationStyle")
external fullScreen: presentationStyle = "FULL_SCREEN"

type openOptions = {
  presentationStyle: presentationStyle,
  toolbarColor: string,
  controlsColor: string,
  createTask: bool,
}

type openResult

@module("expo-web-browser")
external openBrowserAsync: (string, openOptions) => promise<openResult> = "openBrowserAsync"
