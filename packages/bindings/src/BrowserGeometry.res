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

@get external documentElement: Dom.document => Dom.element = "documentElement"
@get external scrollWidth: Dom.element => float = "scrollWidth"
@get external scrollHeight: Dom.element => float = "scrollHeight"
@get external clientWidth: Dom.element => float = "clientWidth"
@get external clientHeight: Dom.element => float = "clientHeight"
@get external scrollLeft: Dom.element => float = "scrollLeft"
@val @scope("window") external innerWidth: float = "innerWidth"
@val @scope("window") external windowScrollX: float = "scrollX"
@val @scope("window") external windowScrollY: float = "scrollY"
type absoluteScrollOptions = {left?: float, top: float, behavior?: [#instant | #auto | #smooth]}
@send external scrollTo: (Dom.element, absoluteScrollOptions) => unit = "scrollTo"
@val @scope("window") external windowScrollTo: absoluteScrollOptions => unit = "scrollTo"
type scrollIntoViewOptions = {block: [#center], behavior: [#smooth | #instant]}
@send external scrollIntoView: (Dom.element, scrollIntoViewOptions) => unit = "scrollIntoView"

@val @scope("window")
external addWindowScrollListener: (@as("scroll") _, unit => unit) => unit = "addEventListener"

@send
external addScrollListener: (Dom.element, @as("scroll") _, unit => unit) => unit =
  "addEventListener"

@send
external removeScrollListener: (Dom.element, @as("scroll") _, unit => unit) => unit =
  "removeEventListener"

type horizontalRect = {left: float, right: float, width: float}
@send external horizontalRect: Dom.element => horizontalRect = "getBoundingClientRect"
@get external offsetLeft: Dom.element => float = "offsetLeft"
@set external setScrollLeft: (Dom.element, float) => unit = "scrollLeft"

@send
external scrollHorizontal: (Dom.element, {left: float, behavior: [#smooth]}) => unit = "scroll"

@set external setLang: (Dom.element, string) => unit = "lang"

@val @scope("document") @return(nullable)
external getElementById: string => option<Dom.element> = "getElementById"

@send external remove: Dom.element => unit = "remove"
type mediaQuery = {matches: bool}
@val @scope("window") external matchMedia: string => mediaQuery = "matchMedia"

@val @scope("globalThis")
external windowIfPresent: option<BrowserNavigation.windowObject> = "window"

@get external windowDocument: BrowserNavigation.windowObject => Dom.document = "document"

@get
external windowLocalStorage: BrowserNavigation.windowObject => BrowserStorage.t = "localStorage"

@send @return(nullable)
external querySelector: (Dom.document, string) => option<Dom.element> = "querySelector"

@get external className: Dom.element => string = "className"
@set external setClassName: (Dom.element, string) => unit = "className"

@val @scope("globalThis") external documentIfPresent: option<Dom.document> = "document"
