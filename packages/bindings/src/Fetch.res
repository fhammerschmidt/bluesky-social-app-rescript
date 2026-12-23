type response
type options = {signal: Abort.signal}
@val external fetch: (string, options) => promise<response> = "fetch"
@get external ok: response => bool = "ok"
@send external json: response => promise<JSON.t> = "json"
@val external fetchUrl: string => promise<response> = "fetch"
@send external blob: response => promise<BrowserMedia.blob> = "blob"

@send external arrayBuffer: response => promise<ArrayBuffer.t> = "arrayBuffer"
