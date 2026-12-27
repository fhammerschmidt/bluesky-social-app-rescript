module Geo = GeolocationTypes
module Logger = GeolocationLogger

let denied = (): ExpoLocation.permission => {
  status: #denied,
  granted: false,
  canAskAgain: false,
  expires: At(0.0),
}

// Older browser permissions APIs may reject instead of reporting denial.
let useForegroundPermissions = ExpoPermissionHook.createLocationPermissionHook({
  getMethod: () =>
    ExpoLocation.getForegroundPermissions()->JsPromise.catchValue(error => {
      Logger.debugWith(
        Logger.logger,
        "useForegroundPermission: error getting location permissions",
        {"safeMessage": error},
      )->ignore
      denied()
    }),
  requestMethod: () =>
    ExpoLocation.requestForegroundPermissions()->JsPromise.catchValue(error => {
      Logger.debugWith(
        Logger.logger,
        "useForegroundPermission: error requesting location permissions",
        {"safeMessage": error},
      )->ignore
      denied()
    }),
})

let empty = (): Geo.t => {countryCode: None, regionCode: None}

let locate = async () => {
  let position = await ExpoLocation.getCurrentPosition()
  let locations = await ExpoLocation.reverseGeocode({
    latitude: position.coords.latitude,
    longitude: position.coords.longitude,
  })
  let normalized =
    locations
    ->Array.get(0)
    ->Option.flatMap(location =>
      JsValue.isTruthy(location) ? Some(GeolocationUtil.normalizeDeviceLocation(location)) : None
    )
  switch normalized->Option.flatMap(location => location.regionCode) {
  | Some(regionCode) if String.length(regionCode) > 5 =>
    Logger.error(
      Logger.logger,
      "getDeviceGeolocation: invalid regionCode",
      {"os": NativeApi.Platform.os, "version": NativeApi.platformVersion, "regionCode": regionCode},
    )->ignore
  | _ => ()
  }

  (
    {
      countryCode: normalized->Option.flatMap(location => location.countryCode),
      regionCode: normalized->Option.flatMap(location => location.regionCode),
    }: Geo.t
  )
}

// Raw native rejections must reach the logger unchanged. The existing native
// single-await recovery helper covers errors from either awaited platform call.
let locateSafely = NativeControl.createPreparedAwaitRecovery(
  () => (),
  _ => None,
  (_, _) => (),
  () => locate(),
  (_, location) => location,
  (_, reason) => {
    Logger.error(Logger.logger, "getDeviceGeolocation: failed", {"safeMessage": reason})->ignore
    empty()
  },
)

let resolveFixture = JsPromise.assimilatedAsync(async location =>
  GeolocationDebug.resolve(location)
)

let getDeviceGeolocation = () =>
  switch (GeolocationDebug.enabled, GeolocationDebug.deviceGeolocation) {
  | (true, Some(location)) => resolveFixture(location)
  | _ => locateSafely()
  }

@tag("granted")
type requestResult =
  | @as(true) Granted({location: option<Geo.t>})
  | @as(false) Denied({})

let useRequestDeviceGeolocation = () =>
  React.useCallback0(async () => {
    let status = await ExpoLocation.requestForegroundPermissions()
    if status.granted {
      let location = await getDeviceGeolocation()
      Granted({location: Some(location)})
    } else {
      Denied({})
    }
  })

let useSyncDeviceGeolocationOnStartup = sync => {
  let synced = React.useRef(false)
  let (status, _, _) = useForegroundPermissions()
  React.useEffect2(() => {
    if AppEnv.isNative {
      let get = async () => {
        if !synced.current {
          Logger.debug(Logger.logger, "useSyncDeviceGeolocationOnStartup: checking perms")->ignore
          switch Nullable.toOption(status) {
          | Some({granted: true}) =>
            let location = await getDeviceGeolocation()
            if JsValue.isTruthy(location) {
              Logger.debug(Logger.logger, "useSyncDeviceGeolocationOnStartup: got location")->ignore
              sync(Some(location))
              synced.current = true
            }
          | _ =>
            if Option.isSome(GeolocationStorage.get(["deviceGeolocation"])) {
              Logger.debug(
                Logger.logger,
                "useSyncDeviceGeolocationOnStartup: clearing cached location, perms revoked",
              )->ignore
              GeolocationStorage.set(["deviceGeolocation"], None)
            }
          }
        }
      }
      get()
      ->JsPromise.catchRaw(reason =>
        Logger.error(
          Logger.logger,
          "useSyncDeviceGeolocationOnStartup: failed to get location",
          {"safeMessage": reason},
        )->ignore
      )
      ->ignore
    }
    None
  }, (status, sync))
}

let useIsDeviceGeolocationGranted = () => {
  let (status, _, _) = useForegroundPermissions()
  switch Nullable.toOption(status) {
  | Some(status) => ExpoLocation.grantedRaw(status) === Nullable.make(true)
  | _ => false
  }
}
