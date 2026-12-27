type geolocation = GeolocationTypes.t
type region = RescriptAtproto.AgeAssurance.region
type config = RescriptAtproto.AgeAssurance.config
type deviceSignals = ExpoAgeRange.response
type assured = {assuredAge?: float}

type updateInput = {
  region: region,
  metadata?: AgeAssuranceTypes.metadata,
  deviceSignals?: deviceSignals,
}

type flagsInput = {
  state: AgeAssuranceTypes.state,
  regionConfig: region,
  metadata?: AgeAssuranceTypes.metadata,
  deviceSignals?: deviceSignals,
}

let accountCreatedAt: Nullable.t<AgeAssuranceTypes.metadata> => Nullable.t<string>
let declaredAge: Nullable.t<AgeAssuranceTypes.metadata> => Nullable.t<float>
let getAgeAssuranceRegionConfigForGeolocation: (config, geolocation) => Nullable.t<region>
let getAgeAssuranceRegionConfigWithFallback: (config, geolocation) => region
let getRegionAdditionalVerificationMethods: region => array<string>
let regionAllowsDeviceVerification: region => bool
let createRegionKey: RescriptAtproto.AgeAssurance.regionKey => string
let getAgeAssuranceDataFromDeviceSignals: (region, Nullable.t<deviceSignals>) => assured
let canBirthdateUpdateIncreaseAccess: updateInput => bool
let useAgeAssuranceRegionConfig: unit => Nullable.t<region>
let useAgeAssuranceRegionConfigWithFallback: unit => region
let isLegacyBirthdateBug: string => bool
let isUnderAge: (string, float) => bool
let getBirthdateStringFromAge: float => string
let makeAgeRestrictedModerationPrefs: SdkModeration.fullPrefs => SdkModeration.fullPrefs
let computeAgeAssuranceFlags: flagsInput => AgeAssuranceTypes.flags
let createGeolocationString: (geolocation, string) => option<string>

@module("#/geolocation") external useGeolocation: unit => geolocation = "useGeolocation"
