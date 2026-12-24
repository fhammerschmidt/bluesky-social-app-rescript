type t
type options<'attributes> = {name: string, op: string, attributes?: 'attributes}

@module("#/logger/sentry/lib") @scope("Sentry")
external inactive: options<'attributes> => t = "startInactiveSpan"

@module("#/logger/sentry/lib") @scope("Sentry") @return(nullable)
external withActive: (t, unit => 'a) => option<'a> = "withActiveSpan"

@send external end: t => unit = "end"
@send external setAttribute: (t, string, 'value) => unit = "setAttribute"

@module("#/logger/sentry/lib") @scope("Sentry") @return(nullable)
external inactiveOptional: options<'attributes> => option<t> = "startInactiveSpan"
