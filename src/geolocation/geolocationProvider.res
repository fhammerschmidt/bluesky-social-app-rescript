module Geo = GeolocationTypes
let resolve = GeolocationService.resolve
let useIsDeviceGeolocationGranted = GeolocationDevice.useIsDeviceGeolocationGranted
let useRequestDeviceGeolocation = GeolocationDevice.useRequestDeviceGeolocation

let context = React.createContext(({countryCode: None, regionCode: None}: Geo.t))
type deviceApi = {setDeviceGeolocation: option<Geo.t> => unit}
let deviceApiContext = React.createContext({setDeviceGeolocation: _ => ()})
let useGeolocation = () => React.useContext(context)
let useDeviceGeolocationApi = () => React.useContext(deviceApiContext)

module ContextProvider = {
  let make = React.Context.provider(context)
}

module DeviceApiProvider = {
  let make = React.Context.provider(deviceApiContext)
}

@react.component
let make = (~children) => {
  let service = GeolocationService.useGeolocationServiceResponse()
  let (deviceGeo, setDeviceGeolocation) = GeolocationStorage.useStorage(
    GeolocationStorage.device,
    ["deviceGeolocation"],
  )
  let geolocation = React.useMemo2(() => {
    let geo = GeolocationUtil.mergeGeolocations(deviceGeo, Some(service))
    // New nested records avoid cyclic references; the chosen GPS object keeps
    // its original identity, as in the existing storage/provider contract.
    Geo.setServiceGeolocation(
      geo,
      {
        countryCode: GeolocationTypes.countryCode(service)->Nullable.toOption,
        regionCode: GeolocationTypes.regionCode(service)->Nullable.toOption,
      },
    )
    Geo.setDeviceGeolocation(
      geo,
      {
        countryCode: deviceGeo->Option.flatMap(device =>
          JsValue.isTruthy(device) ? GeolocationTypes.countryCode(device)->Nullable.toOption : None
        ),
        regionCode: deviceGeo->Option.flatMap(device =>
          JsValue.isTruthy(device) ? GeolocationTypes.regionCode(device)->Nullable.toOption : None
        ),
      },
    )
    geo
  }, (deviceGeo, service))
  React.useEffect1(() => {
    // Persist for the next cold start's out-of-band age-assurance prefetch.
    GeolocationStorage.set(["mergedGeolocation"], Some(geolocation))
    None
  }, [geolocation])
  GeolocationDevice.useSyncDeviceGeolocationOnStartup(setDeviceGeolocation)
  let value = React.useMemo1(
    () => {setDeviceGeolocation: setDeviceGeolocation},
    [setDeviceGeolocation],
  )
  <ContextProvider value=geolocation>
    <DeviceApiProvider value>{children}</DeviceApiProvider>
  </ContextProvider>
}

let \"Provider" = make
