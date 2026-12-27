module Geo = GeolocationTypes
module Logger = GeolocationLogger
let events = EventEmitter3.make()
let event = "geolocation-service-response-updated"
let emitUpdate = (data: Geo.t) => EventEmitter3.emit(events, event, data)->ignore

let listen = listener => {
  EventEmitter3.addListener(events, event, listener)->ignore
  () => EventEmitter3.removeListener(events, event, listener)->ignore
}

// The original service trusts this endpoint's JSON shape and adopts the
// returned JSON Promise without introducing an additional await.
@send external json: Fetch.response => promise<option<Geo.t>> = "json"

let fetchGeolocationServiceData = JsPromise.assimilatedAsync(async url => {
  if GeolocationDebug.enabled {
    GeolocationDebug.resolve(Some(GeolocationDebug.geolocation))
  } else {
    let response = await Fetch.fetchUrl(url)
    if !Fetch.ok(response) {
      JsError.throwWithMessage(
        `fetchGeolocationServiceData failed ${JsValue.toString(Fetch.status(response))}`,
      )
    }
    json(response)
  }
})

type resolution = {success: bool}
let geolocationServicePromise: ref<option<promise<resolution>>> = ref(None)
let fetch = () => fetchGeolocationServiceData(GeolocationConstants.serviceUrl)

let cacheResponseOrThrow = response =>
  switch response {
  | Some(response) if JsValue.isTruthy(response) =>
    GeolocationStorage.set(["geolocationServiceResponse"], Some(response))
    emitUpdate(response)
  | _ => JsError.throwWithMessage("fetchGeolocationServiceData returned no data")
  }

let logFailure = (message, reason) =>
  Logger.debugWith(Logger.logger, message, {"safeMessage": JsPromise.rawMessage(reason)})->ignore

// Start immediately before app boot; only later callers without a cache await
// the shared initial resolution. Retries run independently of startup.
let resolve = async () => {
  switch geolocationServicePromise.contents {
  | Some(pending) =>
    switch GeolocationStorage.get(["geolocationServiceResponse"]) {
    | Some(data) if JsValue.isTruthy(data) =>
      Logger.debug(Logger.logger, "resolve(): using cache")->ignore
    | _ =>
      Logger.debug(Logger.logger, "resolve(): no cache")->ignore
      let {success} = await pending
      if success {
        Logger.debug(Logger.logger, "resolve(): resolved")->ignore
      } else {
        Logger.info(Logger.logger, "resolve(): failed")->ignore
      }
    }
  | None =>
    Logger.debug(Logger.logger, "resolve(): initiating")->ignore
    geolocationServicePromise.contents = Some(
      Promise.make((resolve, _) => {
        let success = ref(false)
        let start = NativeControl.createAwaitFinallyGuardWithSuccess(
          () => (),
          fetch,
          reason => {
            logFailure("resolve(): fetchGeolocationServiceData failed initial request", reason)
            RetryInterop.networkRetry(3.0, fetch)
            ->JsPromise.thenDo(cacheResponseOrThrow)
            ->JsPromise.catchRaw(reason =>
              logFailure("resolve(): fetchGeolocationServiceData failed retries", reason)
            )
            ->ignore
          },
          () => resolve({success: success.contents}),
          response => {
            cacheResponseOrThrow(response)
            success.contents = true
          },
        )
        start()->ignore
      }),
    )
  }
}

let useGeolocationServiceResponse = () => {
  let (config, setConfig) = React.useState(() => {
    switch GeolocationStorage.get(["geolocationServiceResponse"]) {
    | Some(config) if JsValue.isTruthy(config) => config
    | _ => GeolocationConstants.fallback
    }
  })
  React.useEffect0(() => Some(listen(config => setConfig(_ => config))))
  config
}
