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

type recordSchema<'record>
type deleteRecordParams = {repo: string, rkey: string}
@send external delete: (t, recordSchema<'a>, deleteRecordParams) => promise<unknown> = "delete"

type createRecordParams = {repo: string}
type writeRef = {uri: AtUri.uriString, cid: Identifiers.cidString}
@send external create: (t, recordSchema<'a>, 'a, createRecordParams) => promise<writeRef> = "create"
@send external put: (t, recordSchema<'a>, 'a, deleteRecordParams) => promise<writeRef> = "put"
