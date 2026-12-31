type t
@module("#/logger") @scope(("Logger", "Context")) external context: string = "Growthbook"
@module("#/logger") @scope("Logger") external create: string => t = "create"
@send external info: (t, string, 'data) => unit = "info"
@send external warn: (t, string, 'data) => unit = "warn"
