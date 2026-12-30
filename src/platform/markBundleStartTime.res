// Web entry imports this before polyfills and app initialization. Metro sets
// the same marker itself on native.
@set
external setBundleStartTime: (BrowserNavigation.windowObject, float) => unit =
  "__BUNDLE_START_TIME__"

setBundleStartTime(BrowserNavigation.globalWindow, Timer.performanceNow())
