type body = {url: string}
type statusDetails = {status: float}
type errorDetails = {safeMessage: Bindings.JsPromise.reason}
@module("#/logger") @scope("logger") external logStatus: (string, statusDetails) => unit = "error"
@module("#/logger") @scope("logger") external logError: (string, errorDetails) => unit = "error"

let resolveShortLink = LinkRequest.createShort((shortLink, _, _) => {
  let controller = Bindings.Abort.make()
  let timer = Bindings.Timer.setTimeout(() => Bindings.Abort.abort(controller), 2000.)
  LinkRequest.Request({
    fetch: () =>
      Bindings.Fetch.fetchGet(
        shortLink,
        {
          method: #GET,
          headers: dict{"Accept": "application/json"},
          signal: Bindings.Abort.signal(controller),
        },
      ),
    inspect: response =>
      if Bindings.Fetch.status(response) != 200. {
        logStatus("Failed to resolve short link", {status: Bindings.Fetch.status(response)})
        Some({LinkRequest.value: shortLink})
      } else {
        None
      },
    finish: (body: body) => body.url,
    onError: error => {
      logError("Failed to resolve short link", {safeMessage: error})
      shortLink
    },
    cleanup: () => Bindings.Timer.clearTimeout(timer),
  })
})
