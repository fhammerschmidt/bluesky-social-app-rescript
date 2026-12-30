type t
type uploadTarget
type progress = {loaded: float}
@new external make: unit => t = "XMLHttpRequest"
@set external setTimeout: (t, float) => unit = "timeout"
@get external upload: t => uploadTarget = "upload"

@send
external addProgressListener: (uploadTarget, [#progress], progress => unit) => unit =
  "addEventListener"

@set external onError: (t, unit => unit) => unit = "onerror"
@set external onTimeout: (t, unit => unit) => unit = "ontimeout"
@set external onAbort: (t, unit => unit) => unit = "onabort"
@set external onLoad: (t, unit => unit) => unit = "onload"
@set external onReadyStateChange: (t, Nullable.t<unit => unit>) => unit = "onreadystatechange"
@get external readyState: t => int = "readyState"
@val @scope("XMLHttpRequest") external headersReceived: int = "HEADERS_RECEIVED"
@get external status: t => float = "status"
@get external responseText: t => string = "responseText"
@send external abort: t => unit = "abort"
@send external openRequest: (t, [#POST], string) => unit = "open"
@send external setRequestHeader: (t, string, string) => unit = "setRequestHeader"
@send external sendBytes: (t, Uint8Array.t) => unit = "send"

@set external setResponseType: (t, [#blob]) => unit = "responseType"
@get external responseBlob: t => BrowserMedia.blob = "response"
@send external openAsyncGet: (t, [#GET], string, bool) => unit = "open"
@send external sendNull: (t, Null.t<unit>) => unit = "send"
