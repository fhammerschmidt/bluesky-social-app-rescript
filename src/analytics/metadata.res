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
// Navigation state is maintained outside React and merged at log/metric time.
let navigationMetadata: ref<option<navigationMetadata>> = ref(None)
let getNavigationMetadata = () => navigationMetadata.contents
let setNavigationMetadata = value => navigationMetadata.contents = value
@unboxed type pds = IsBskyPds(bool) | @as("anonymous") Anonymous

type loggerMetadata = {
  deviceId: string,
  platform: string,
  appVersion: string,
  countryCode: option<string>,
  regionCode: option<string>,
  isBskyPds: pds,
}

let getMetadataForLogger = ({base, geolocation, ?session}: metadata) => {
  deviceId: base.deviceId,
  platform: base.platform,
  appVersion: base.appVersion,
  countryCode: geolocation.countryCode,
  regionCode: geolocation.regionCode,
  isBskyPds: switch session {
  | Some({isBskyPds: true}) => IsBskyPds(true)
  | _ => Anonymous
  },
}
