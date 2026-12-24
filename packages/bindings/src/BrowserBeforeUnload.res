type event
type options = {signal: Abort.signal}

@val @scope("window")
external addEventListener: (@as("beforeunload") _, event => unit, options) => unit =
  "addEventListener"

@send external preventDefault: event => unit = "preventDefault"
