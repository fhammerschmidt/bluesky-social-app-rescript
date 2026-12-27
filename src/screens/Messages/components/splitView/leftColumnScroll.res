// The left-column offset survives remounts, but not a full page reload.
type scroll = {mutable current: float}
let splitViewLeftScroll: scroll = {current: 0.0}
