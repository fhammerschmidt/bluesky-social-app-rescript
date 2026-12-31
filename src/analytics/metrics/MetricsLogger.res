type t
@module("#/logger") @scope(("Logger", "Context")) external context: string = "Metric"
@module("#/logger") @scope("Logger") external create: (string, dict<unknown>) => t = "create"
@send external debug: (t, string, 'metadata) => unit = "debug"
@send external error: (t, string, 'metadata) => unit = "error"
