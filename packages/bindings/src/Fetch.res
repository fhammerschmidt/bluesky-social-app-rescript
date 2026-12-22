type response
type options = {signal: Abort.signal}
@val external fetch: (string, options) => promise<response> = "fetch"
@get external ok: response => bool = "ok"
@send external json: response => promise<JSON.t> = "json"
