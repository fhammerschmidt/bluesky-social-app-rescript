@tag("granted")
type requestResult =
  | @as(true) Granted({location: option<GeolocationTypes.t>})
  | @as(false) Denied({})

let getDeviceGeolocation: unit => promise<GeolocationTypes.t>
let useRequestDeviceGeolocation: unit => unit => promise<requestResult>
let useSyncDeviceGeolocationOnStartup: (option<GeolocationTypes.t> => unit) => unit
let useIsDeviceGeolocationGranted: unit => bool
