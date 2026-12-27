@module("#/env") external geolocationUrl: string = "GEOLOCATION_URL"
let serviceUrl = `${geolocationUrl}/geolocation`
let fallback: GeolocationTypes.t = {countryCode: None, regionCode: None}
let \"GEOLOCATION_SERVICE_URL" = serviceUrl
let \"FALLBACK_GEOLOCATION_SERVICE_RESPONSE" = fallback
