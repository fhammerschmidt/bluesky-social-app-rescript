type navigator
type clipboard
type shareOptions = {url: string}
@val external navigator: navigator = "navigator"
@get external shareValue: navigator => unknown = "share"
@get external clipboard: navigator => clipboard = "clipboard"
@send external share: (navigator, shareOptions) => promise<unit> = "share"
@send external writeText: (clipboard, string) => promise<unit> = "writeText"
let hasShareFunction: unit => bool
let isAbortError: JsPromise.reason => bool
let isNotAllowedError: JsPromise.reason => bool

@val @scope("globalThis") external navigatorIfPresent: option<navigator> = "navigator"
@get external sendBeaconValue: navigator => unknown = "sendBeacon"
@send external sendBeacon: (navigator, string, BrowserMedia.blob) => bool = "sendBeacon"
