type t
@module("#/logger") @scope(("Logger", "Context")) external context: string = "PolicyUpdate"
@module("#/logger") @scope("Logger") external create: string => t = "create"
let logger = create(context)
@send external debug: (t, string) => unit = "debug"
@send external debugWith: (t, string, 'payload) => unit = "debug"
