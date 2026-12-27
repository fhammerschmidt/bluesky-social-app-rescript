let localEnabled = false
let enabled = AppEnv.isDev && (localEnabled || Option.isSome(Debug.geolocation))

let geolocation: GeolocationTypes.t =
  Debug.geolocation->Option.getOr({countryCode: Some("AA"), regionCode: None})

let deviceLocalEnabled = false

let deviceGeolocation: option<GeolocationTypes.t> = switch Debug.deviceGeolocation {
| Some(location) => Some(location)
| None if deviceLocalEnabled => Some({countryCode: Some("AA"), regionCode: None})
| None => None
}

let resolve = Debug.resolve
