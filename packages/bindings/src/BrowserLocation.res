@val @scope(("window", "location")) external host: string = "host"
@val @scope(("window", "location")) external hostname: string = "hostname"

type location
@val @scope("window") external location: location = "location"
@set external setHref: (location, string) => unit = "href"
@val @scope(("window", "location")) external pathname: string = "pathname"
@val @scope(("window", "location")) external search: string = "search"

@get external href: location => string = "href"

@val @scope("history")
external replaceState: (Null.t<unknown>, string, string) => unit = "replaceState"

@val @scope(("window", "location")) external origin: string = "origin"
