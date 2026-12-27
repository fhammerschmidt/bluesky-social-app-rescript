type dismissResult = {@as("type") kind: [#dismiss]}

@module("expo-web-browser")
external dismissBrowser: unit => promise<dismissResult> = "dismissBrowser"
