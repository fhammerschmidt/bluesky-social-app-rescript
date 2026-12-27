type deviceApi = {setDeviceGeolocation: option<GeolocationTypes.t> => unit}
let resolve: unit => promise<unit>
let useIsDeviceGeolocationGranted: unit => bool
let useRequestDeviceGeolocation: unit => unit => promise<GeolocationDevice.requestResult>
let useGeolocation: unit => GeolocationTypes.t
let useDeviceGeolocationApi: unit => deviceApi
@react.component let make: (~children: React.element) => React.element
let \"Provider": React.component<props<React.element>>
