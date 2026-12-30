type response
type options = {signal: Abort.signal}
@val external fetch: (string, options) => promise<response> = "fetch"
@get external ok: response => bool = "ok"
@send external json: response => promise<JSON.t> = "json"
@val external fetchUrl: string => promise<response> = "fetch"
@send external blob: response => promise<BrowserMedia.blob> = "blob"

@send external arrayBuffer: response => promise<ArrayBuffer.t> = "arrayBuffer"

type postJsonOptions = {method: [#POST], body: string, headers: dict<string>}
@val external postJson: (string, postJsonOptions) => promise<response> = "fetch"
@get external status: response => float = "status"

type getOptions = {method: [#GET], headers: dict<string>, signal: Abort.signal}
@val external fetchGet: (string, getOptions) => promise<response> = "fetch"

type jsonRequestOptions = {
  method: [#GET | #POST],
  headers: dict<string>,
  body: option<string>,
  signal: Nullable.t<Abort.signal>,
}

@val external fetchJsonRequest: (string, jsonRequestOptions) => promise<response> = "fetch"
@send external text: response => promise<string> = "text"

// Standard fetch boundary: forward the actual Request/URL/string and init.
@instanceOf("Request")
type request

type init
@unboxed type input = String(string) | Url(Url.t) | Request(request)
type requestFn = (input, option<init>) => promise<response>
@get external requestUrl: request => string = "url"
@val external globalFetch: requestFn = "fetch"

// Header inputs may be native Headers, a sequence of pairs, or a record.
@instanceOf("Headers")
type headers

@get external responseHeaders: response => headers = "headers"
@send external getHeader: (headers, string) => Null.t<string> = "get"

type noStoreOptions = {signal: Abort.signal, cache: [#"no-store"]}
@val external fetchNoStore: (string, noStoreOptions) => promise<response> = "fetch"

@unboxed
type headersInput =
  NativeHeaders(headers) | HeaderPairs(array<(string, string)>) | HeaderRecord(dict<string>)

@get external initHeaders: init => option<headersInput> = "headers"
@new external headers: option<headersInput> => headers = "Headers"
@send external setHeader: (headers, string, string) => unit = "set"
type headersOverride = {headers: headers}

type keepalivePostOptions = {method: [#POST], headers: dict<string>, body: string, keepalive: bool}
@val external postKeepalive: (string, keepalivePostOptions) => promise<response> = "fetch"
