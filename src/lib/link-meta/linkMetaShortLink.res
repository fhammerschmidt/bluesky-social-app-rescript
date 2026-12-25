type body = {url: string}
type statusDetails = {status: float}
type errorDetails = {safeMessage: JsPromise.reason}
@module("#/logger") @scope("logger") external logStatus: (string, statusDetails) => unit = "error"
@module("#/logger") @scope("logger") external logError: (string, errorDetails) => unit = "error"

let resolveShortLink = LinkRequest.createShort((shortLink, _, _) => {
  let controller = Abort.make()
  let timer = Timer.setTimeout(() => Abort.abort(controller), 2000.)
  LinkRequest.Request({
    fetch: () =>
      Fetch.fetchGet(
        shortLink,
        {
          method: #GET,
          headers: dict{"Accept": "application/json"},
          signal: Abort.signal(controller),
        },
      ),
    inspect: response =>
      if Fetch.status(response) != 200. {
        logStatus("Failed to resolve short link", {status: Fetch.status(response)})
        Some({LinkRequest.value: shortLink})
      } else {
        None
      },
    finish: (body: body) => body.url,
    onError: error => {
      logError("Failed to resolve short link", {safeMessage: error})
      shortLink
    },
    cleanup: () => Timer.clearTimeout(timer),
  })
})
