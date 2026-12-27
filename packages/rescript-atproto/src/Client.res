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

@get external assertDid: t => string = "assertDid"
@send external createDefault: (t, recordSchema<'a>, 'a) => promise<writeRef> = "create"
type readResult<'a> = {value: 'a}
@send external get: (t, recordSchema<'a>, deleteRecordParams) => promise<readResult<'a>> = "get"
type listParams = {repo: string, cursor: option<string>, limit: int}
type listedRecord<'a> = {uri: AtUri.uriString, value: 'a}
type listResult<'a> = {cursor: option<string>, records: array<listedRecord<'a>>}
@send external list: (t, recordSchema<'a>, listParams) => promise<listResult<'a>> = "list"

@get external did: t => Nullable.t<string> = "did"

type serviceAuthParams = {aud: string, lxm: string, exp?: float}
type serviceAuthResult = {token: string}

// A caller supplies its platform's AbortSignal representation.
type signalOptions<'signal> = {signal: 'signal}

@send
external callWithSignal: (
  t,
  method<'params, 'response>,
  'params,
  signalOptions<'signal>,
) => promise<'response> = "call"

type headersOptions = {headers: dict<string>}

@send
external callWithHeaders: (
  t,
  method<'params, 'response>,
  'params,
  headersOptions,
) => promise<'response> = "call"

@module("@atproto/lex") @scope("Client")
external appLabelers: array<string> = "appLabelers"

type labelerOptions = {appLabelers: array<string>}
@module("@atproto/lex") @scope("Client") external configure: labelerOptions => unit = "configure"
@send external setLabelers: (t, array<string>) => unit = "setLabelers"
