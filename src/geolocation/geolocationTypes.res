type rec t = {
  countryCode: option<string>,
  regionCode: option<string>,
  city?: string,
  ip?: string,
  serviceGeolocation?: t,
  deviceGeolocation?: t,
}

@get external countryCode: t => Nullable.t<string> = "countryCode"
@get external regionCode: t => Nullable.t<string> = "regionCode"
