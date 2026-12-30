type baseMetadata = {
  deviceId: string,
  platform: string,
  appVersion: string,
  bundleIdentifier: string,
  bundleDate: float,
  referrerSrc: string,
  referrerUrl: string,
  isBetaUser?: bool,
}

type sessionMetadata = {did: string, isBskyPds: bool}
type preferencesMetadata = {appLanguage: string, contentLanguages: array<string>}
type postQuotesMetadata = {uri: string, quoteSort: [#top | #latest]}
type navigationMetadata = {previousScreen?: string, currentScreen?: string}

type mergeableMetadata = {
  session?: sessionMetadata,
  preferences?: preferencesMetadata,
  postQuotes?: postQuotesMetadata,
  navigation?: navigationMetadata,
}

type metadata = {...mergeableMetadata, base: baseMetadata, geolocation: GeolocationTypes.t}
@unboxed type pds = IsBskyPds(bool) | @as("anonymous") Anonymous

type loggerMetadata = {
  deviceId: string,
  platform: string,
  appVersion: string,
  countryCode: option<string>,
  regionCode: option<string>,
  isBskyPds: pds,
}

let getNavigationMetadata: unit => option<navigationMetadata>
let setNavigationMetadata: option<navigationMetadata> => unit
let getMetadataForLogger: metadata => loggerMetadata
