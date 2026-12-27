type t
@module("#/logger") @scope(("Logger", "Context")) external context: string = "Geolocation"
@module("#/logger") @scope("Logger") external create: string => t = "create"
let logger = create(context)
@send external debug: (t, string) => unknown = "debug"
@send external debugWith: (t, string, 'payload) => unknown = "debug"
@send external info: (t, string) => unknown = "info"
@send external error: (t, string, 'payload) => unknown = "error"
