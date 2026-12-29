// Browser geometry and scroll host operations, without an extra JS bridge.
type css
@val external css: css = "CSS"
@val external document: Dom.document = "document"
@send external supports: (css, string, string) => bool = "supports"
@val external computedStyle: Dom.element => BrowserNavigation.cssStyle = "getComputedStyle"
@get external overflowAnchor: BrowserNavigation.cssStyle => string = "overflowAnchor"
type rectList = {length: int}
@send external clientRects: Dom.element => rectList = "getClientRects"
type verticalRect = {top: float, bottom: float}
@send external verticalRect: Dom.element => verticalRect = "getBoundingClientRect"
@get external scrollTop: Dom.element => float = "scrollTop"
@val @scope("window") external innerHeight: float = "innerHeight"
type scrollOptions = {top: float, behavior: [#instant | #auto | #smooth]}
@send external scrollBy: (Dom.element, scrollOptions) => unit = "scrollBy"
@val @scope("window") external windowScrollBy: scrollOptions => unit = "scrollBy"
@get @return(nullable) external textContent: Dom.element => option<string> = "textContent"

@val @scope("window")
external addWindowScroll: (@as("scroll") _, unit => unit, BrowserNavigation.passive) => unit =
  "addEventListener"

@val @scope("window")
external removeWindowScroll: (@as("scroll") _, unit => unit) => unit = "removeEventListener"

@val @scope("window")
external addWindowResize: (@as("resize") _, unit => unit) => unit = "addEventListener"

@val @scope("window")
external removeWindowResize: (@as("resize") _, unit => unit) => unit = "removeEventListener"

@send external setAttribute: (Dom.element, string, string) => unit = "setAttribute"
