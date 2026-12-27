@unboxed type expiration = At(float) | @as("never") Never

type permission = {
  status: [#denied | #granted | #undetermined],
  granted: bool,
  canAskAgain: bool,
  expires: expiration,
}

type coordinates = {latitude: float, longitude: float}
type position = {coords: coordinates}
type address = {isoCountryCode: Nullable.t<string>, region: Nullable.t<string>}

@module("expo-location")
external getForegroundPermissions: unit => promise<permission> = "getForegroundPermissionsAsync"

@module("expo-location")
external requestForegroundPermissions: unit => promise<permission> =
  "requestForegroundPermissionsAsync"

@module("expo-location")
external getCurrentPosition: unit => promise<position> = "getCurrentPositionAsync"

@module("expo-location")
external reverseGeocode: coordinates => promise<array<address>> = "reverseGeocodeAsync"

@get external grantedRaw: permission => Nullable.t<bool> = "granted"
