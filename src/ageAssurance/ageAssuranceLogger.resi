type t
let logger: t
@send external error: (t, string) => unknown = "error"
@send external warn: (t, string) => unknown = "warn"
@send external debug: (t, string, 'payload) => unknown = "debug"

@send external debugMessage: (t, string) => unknown = "debug"

@send external errorWithDetails: (t, string, {"safeMessage": JsPromise.reason}) => unknown = "error"

@send external warnWithDetails: (t, string, {"safeMessage": unknown}) => unknown = "warn"
@send external errorRawDetails: (t, string, {"safeMessage": unknown}) => unknown = "error"
