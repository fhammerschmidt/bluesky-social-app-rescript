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
