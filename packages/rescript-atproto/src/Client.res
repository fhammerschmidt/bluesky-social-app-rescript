// The SDK Client's typed method namespace ties its input and result types.
// This package has no dependency on the application's generated lexicons.
type t
type method<'params, 'response>
@send external call: (t, method<'params, 'response>, 'params) => promise<'response> = "call"

@send external callWithoutParams: (t, method<unit, 'response>) => promise<'response> = "call"

type serviceOptions = {service: string}

@send
external callWithService: (
  t,
  method<'params, 'response>,
  'params,
  serviceOptions,
) => promise<'response> = "call"
