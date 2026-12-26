@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/env") external iosMajorVersion: float = "IOS_MAJOR_VERSION"
@module("#/env") external androidApiLevel: float = "ANDROID_API_LEVEL"

let minAccessAge = 13.0
let \"MIN_ACCESS_AGE" = minAccessAge
let platform = isWeb ? #web : isIos ? #ios : #android
let \"AGE_ASSURANCE_PLATFORM" = platform

let deviceSignalsSupported =
  (isIos && iosMajorVersion >= 26.0) || (isAndroid && androidApiLevel >= 23.0)

let \"DEVICE_SIGNALS_SUPPORTED" = deviceSignalsSupported

type declaredRuleInput = {age: float, access: string}
type defaultRuleInput = {access: string}

@module("#/lexicons")
@scope(("app", "bsky", "ageassurance", "defs", "configRegionRuleIfDeclaredOverAge"))
external buildDeclaredRule: declaredRuleInput => RescriptAtproto.AgeAssurance.rule = "build"

@module("#/lexicons") @scope(("app", "bsky", "ageassurance", "defs", "configRegionRuleDefault"))
external buildDefaultRule: defaultRuleInput => RescriptAtproto.AgeAssurance.rule = "build"

let fallbackRegionConfig: RescriptAtproto.AgeAssurance.region = {
  countryCode: "*",
  regionCode: None,
  minAccessAge,
  rules: [
    buildDeclaredRule({
      age: minAccessAge,
      access: (AgeAssuranceTypes.\"AgeAssuranceAccess".full :> string),
    }),
    buildDefaultRule({access: (AgeAssuranceTypes.\"AgeAssuranceAccess".none :> string)}),
  ],
}

let \"FALLBACK_REGION_CONFIG" = fallbackRegionConfig
