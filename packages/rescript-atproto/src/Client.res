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
type defaultDeleteParams = {rkey: string}

@send
external deleteDefault: (t, recordSchema<'a>, defaultDeleteParams) => promise<unknown> = "delete"

type createRecordParams = {repo: string}
type writeRef = {uri: AtUri.uriString, cid: Identifiers.cidString}
@send external create: (t, recordSchema<'a>, 'a, createRecordParams) => promise<writeRef> = "create"
@send external put: (t, recordSchema<'a>, 'a, deleteRecordParams) => promise<writeRef> = "put"

@get external assertDid: t => string = "assertDid"
@send external createDefault: (t, recordSchema<'a>, 'a) => promise<writeRef> = "create"
type readResult<'a> = {value: 'a}
@send external get: (t, recordSchema<'a>, deleteRecordParams) => promise<readResult<'a>> = "get"

@send
external getByRepo: (t, recordSchema<'a>, createRecordParams) => promise<readResult<'a>> = "get"

type fullReadResult<'a> = {value: 'a, uri: AtUri.uriString, cid: Identifiers.cidString}

@send
external getRecord: (t, recordSchema<'a>, deleteRecordParams) => promise<fullReadResult<'a>> = "get"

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

module Factory = {
  // The SDK accepts an Agent, service config, host URL/string, or fetch handler.
  // Typed constructors preserve their native representation without a wrapper.
  type agentInput<'init, 'response>
  type agent<'init, 'response>
  type fetchHandler<'init, 'response> = (string, 'init) => promise<'response>

  type agentRecord<'init, 'response> = {
    did: option<string>,
    fetchHandler: fetchHandler<'init, 'response>,
  }

  type agentConfig<'service, 'headers, 'input, 'init, 'response> = {
    service: 'service,
    did?: string,
    headers?: 'headers,
    fetch?: ('input, option<'init>) => promise<'response>,
  }

  external fromAgentRecord: agentRecord<'init, 'response> => agentInput<'init, 'response> =
    "%identity"

  external fromAgentConfig: agentConfig<'service, 'headers, 'input, 'init, 'response> => agentInput<
    'init,
    'response,
  > = "%identity"

  external fromBuiltAgent: agent<'init, 'response> => agentInput<'init, 'response> = "%identity"

  @module("@atproto/lex")
  external buildAgent: agentInput<'init, 'response> => agent<'init, 'response> = "buildAgent"

  @get external agentDid: agent<'init, 'response> => option<string> = "did"

  @send
  external fetchHandler: (agent<'init, 'response>, string, 'init) => promise<'response> =
    "fetchHandler"

  type options<'headers> = {
    headers?: 'headers,
    service?: Null.t<string>,
    labelers?: Null.t<Iterable.t<string>>,
    appLabelers?: Null.t<Iterable.t<string>>,
    validateRequest?: bool,
    validateResponse?: bool,
    strictResponseProcessing?: bool,
  }

  @module("@atproto/lex") @new
  external make: (agentInput<'init, 'response>, options<'headers>) => t = "Client"
}

type signalHeadersOptions<'signal> = {signal: option<'signal>, headers: dict<string>}

@send
external callWithSignalAndHeaders: (
  t,
  method<'params, 'response>,
  'params,
  signalHeadersOptions<'signal>,
) => promise<'response> = "call"

type responseOptions = {service: string, validateResponse: bool, strictResponseProcessing: bool}

@send
external callWithResponseOptions: (
  t,
  method<'params, 'response>,
  'params,
  responseOptions,
) => promise<'response> = "call"

type uploadEncoding = {encoding: option<string>}
type uploadBody = {blob: BlobRef.t}
type uploadResponse = {body: uploadBody}
@send external uploadBlob: (t, 'input, uploadEncoding) => promise<uploadResponse> = "uploadBlob"
