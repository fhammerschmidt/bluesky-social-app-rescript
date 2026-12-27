// Android may return the full US region name rather than the ISO short code.
let usRegionNameToRegionCode = dict{
  "Alabama": "AL",
  "Alaska": "AK",
  "Arizona": "AZ",
  "Arkansas": "AR",
  "California": "CA",
  "Colorado": "CO",
  "Connecticut": "CT",
  "Delaware": "DE",
  "Florida": "FL",
  "Georgia": "GA",
  "Hawaii": "HI",
  "Idaho": "ID",
  "Illinois": "IL",
  "Indiana": "IN",
  "Iowa": "IA",
  "Kansas": "KS",
  "Kentucky": "KY",
  "Louisiana": "LA",
  "Maine": "ME",
  "Maryland": "MD",
  "Massachusetts": "MA",
  "Michigan": "MI",
  "Minnesota": "MN",
  "Mississippi": "MS",
  "Missouri": "MO",
  "Montana": "MT",
  "Nebraska": "NE",
  "Nevada": "NV",
  "New Hampshire": "NH",
  "New Jersey": "NJ",
  "New Mexico": "NM",
  "New York": "NY",
  "North Carolina": "NC",
  "North Dakota": "ND",
  "Ohio": "OH",
  "Oklahoma": "OK",
  "Oregon": "OR",
  "Pennsylvania": "PA",
  "Rhode Island": "RI",
  "South Carolina": "SC",
  "South Dakota": "SD",
  "Tennessee": "TN",
  "Texas": "TX",
  "Utah": "UT",
  "Vermont": "VT",
  "Virginia": "VA",
  "Washington": "WA",
  "West Virginia": "WV",
  "Wisconsin": "WI",
  "Wyoming": "WY",
}

let \"USRegionNameToRegionCode" = usRegionNameToRegionCode

let normalizeDeviceLocation = (
  {isoCountryCode, region}: ExpoLocation.address,
): GeolocationTypes.t => {
  let countryCode = Nullable.toOption(isoCountryCode)
  let region = Nullable.toOption(region)
  let regionCode = if AppEnv.isAndroid {
    switch (countryCode, region) {
    | (Some("US"), Some(region)) if region !== "" => Dict.get(usRegionNameToRegionCode, region)
    | _ => None
    }
  } else {
    region
  }
  {countryCode, regionCode}
}

// Prefer precise device data when its country is present, preserving the
// original object identity; otherwise return only the service's country/region.
type mergeLog = {
  device: option<GeolocationTypes.t>,
  service: option<GeolocationTypes.t>,
  merged: GeolocationTypes.t,
}

let mergeGeolocations = (
  device: option<GeolocationTypes.t>,
  service: option<GeolocationTypes.t>,
) => {
  let merged: GeolocationTypes.t = switch device {
  | Some(location)
    if JsValue.isTruthy(location) &&
    JsValue.isTruthy(GeolocationTypes.countryCode(location)) => location
  | _ => {
      countryCode: service->Option.flatMap(location =>
        JsValue.isTruthy(location)
          ? GeolocationTypes.countryCode(location)->Nullable.toOption
          : None
      ),
      regionCode: service->Option.flatMap(location =>
        JsValue.isTruthy(location) ? GeolocationTypes.regionCode(location)->Nullable.toOption : None
      ),
    }
  }
  GeolocationLogger.debugWith(
    GeolocationLogger.logger,
    "merged geolocation data",
    ({device, service, merged}: mergeLog),
  )->ignore
  merged
}

// Only the IP-based service response may be shared with a backend, never GPS.
let getIPGeolocationString = () => {
  let? Some(geo) =
    GeolocationStorage.get(["geolocationServiceResponse"])->Option.filter(JsValue.isTruthy)
  let? Some(countryCode) = GeolocationTypes.countryCode(geo)->Nullable.toOption
  if countryCode === "" {
    None
  } else {
    switch GeolocationTypes.regionCode(geo)->Nullable.toOption {
    | Some(regionCode) if regionCode !== "" => Some(`${countryCode}-${regionCode}`)
    | _ => Some(countryCode)
    }
  }
}
