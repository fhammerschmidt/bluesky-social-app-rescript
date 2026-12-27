type t
let logger: t
@send external error: (t, string) => unknown = "error"
@send external warn: (t, string) => unknown = "warn"
@send external debug: (t, string, 'payload) => unknown = "debug"

@send external debugMessage: (t, string) => unknown = "debug"
