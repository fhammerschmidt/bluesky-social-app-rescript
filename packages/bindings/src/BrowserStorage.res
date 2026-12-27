// Access the host storage only at the call site; accessing it may itself throw.
type t
@val external sessionStorage: t = "sessionStorage"
@send external getItem: (t, string) => Null.t<string> = "getItem"
@send external setItem: (t, string, Nullable.t<string>) => unit = "setItem"

@val external localStorage: t = "localStorage"
@send external removeItem: (t, string) => unit = "removeItem"
