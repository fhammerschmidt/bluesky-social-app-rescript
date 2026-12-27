type t
@module("#/logger") @scope(("Logger", "Context")) external context: string = "AgeAssurance"
@module("#/logger") @scope("Logger") external create: string => t = "create"
let logger = create(context)
@send external error: (t, string) => unknown = "error"
@send external warn: (t, string) => unknown = "warn"

@send external debug: (t, string, 'payload) => unknown = "debug"

@send external debugMessage: (t, string) => unknown = "debug"

@send external errorWithDetails: (t, string, {"safeMessage": JsPromise.reason}) => unknown = "error"
