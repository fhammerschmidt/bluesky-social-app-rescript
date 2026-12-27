module Age = RescriptAtproto.AgeAssurance

let enabled = (AppEnv.isDev && false) || AppEnv.isE2e

let geolocation: option<GeolocationTypes.t> = enabled
  ? Some({countryCode: Some("AA"), regionCode: None})
  : None

let deviceGeolocation: option<GeolocationTypes.t> = enabled
  ? Some({countryCode: Some("AA"), regionCode: None})
  : None

let otherRequiredData: AgeAssuranceDataBoundary.requiredData = {
  birthdate: Some(JsDate.makeWithYMDNumeric(2000.0, 12.0, 1.0)->Date.toISOString),
}

let serverStateEnabled = false || AppEnv.isE2e

let serverState: option<AgeAssuranceServerDataUi.serverData> = serverStateEnabled
  ? Some({
      state: {status: "unknown", access: "unknown"},
      metadata: Nullable.make({
        Age.accountCreatedAt: RescriptAtproto.Syntax.toDatetimeString(
          JsDate.makeWithYMDNumeric(2023.0, 1.0, 1.0),
        ),
      }),
    })
  : None

// Build the actual SDK lexicon rule records, including their discriminator tags.
let declared = (age, access) => AgeAssuranceConstants.buildDeclaredRule({age, access})
let defaultRule = access => AgeAssuranceConstants.buildDefaultRule({access: access})
type assuredRuleInput = {age: float, access: string}
type newerRuleInput = {date: string, access: string}

@module("#/lexicons")
@scope(("app", "bsky", "ageassurance", "defs", "configRegionRuleIfAssuredOverAge"))
external buildAssuredRule: assuredRuleInput => Age.rule = "build"

@module("#/lexicons")
@scope(("app", "bsky", "ageassurance", "defs", "configRegionRuleIfAccountNewerThan"))
external buildNewerRule: newerRuleInput => Age.rule = "build"

let assured = (age, access) => buildAssuredRule({age, access})
let newer = (date, access) => buildNewerRule({date, access})

let region = (
  ~countryCode,
  ~regionCode=?,
  ~minAccessAge,
  ~rules,
  ~platforms=?,
  ~additionalVerificationMethods=?,
  (),
): Age.region => {
  countryCode,
  regionCode,
  minAccessAge,
  rules,
  ?platforms,
  ?additionalVerificationMethods,
}

let config: Age.config = {
  regions: [
    region(~countryCode="AA", ~minAccessAge=13.0, ~rules=[defaultRule("full")], ()),
    // Native device verification with KWS fallback.
    region(
      ~countryCode="US",
      ~regionCode="TX",
      ~minAccessAge=18.0,
      ~platforms=["ios", "android"],
      ~additionalVerificationMethods=["device"],
      ~rules=[assured(18.0, "full"), defaultRule("none")],
      (),
    ),
    region(
      ~countryCode="GB",
      ~minAccessAge=13.0,
      ~rules=[assured(18.0, "full"), declared(13.0, "safe"), defaultRule("none")],
      (),
    ),
    region(
      ~countryCode="AU",
      ~minAccessAge=16.0,
      ~rules=[
        newer("2025-12-10T00:00:00Z", "none"),
        assured(18.0, "full"),
        assured(16.0, "safe"),
        declared(16.0, "safe"),
        defaultRule("none"),
      ],
      (),
    ),
    region(
      ~countryCode="US",
      ~regionCode="SD",
      ~minAccessAge=13.0,
      ~rules=[assured(18.0, "full"), declared(13.0, "safe"), defaultRule("none")],
      (),
    ),
    region(
      ~countryCode="US",
      ~regionCode="WY",
      ~minAccessAge=13.0,
      ~rules=[assured(18.0, "full"), declared(13.0, "safe"), defaultRule("none")],
      (),
    ),
    region(
      ~countryCode="US",
      ~regionCode="OH",
      ~minAccessAge=13.0,
      ~rules=[assured(18.0, "full"), declared(13.0, "safe"), defaultRule("none")],
      (),
    ),
    region(
      ~countryCode="US",
      ~regionCode="MS",
      ~minAccessAge=18.0,
      ~rules=[assured(18.0, "full"), defaultRule("none")],
      (),
    ),
    region(
      ~countryCode="US",
      ~regionCode="VA",
      ~minAccessAge=16.0,
      ~rules=[assured(16.0, "full"), declared(16.0, "full"), defaultRule("none")],
      (),
    ),
    region(
      ~countryCode="US",
      ~regionCode="TN",
      ~minAccessAge=18.0,
      ~rules=[assured(18.0, "full"), declared(18.0, "full"), defaultRule("none")],
      (),
    ),
    region(
      ~countryCode="BR",
      ~minAccessAge=13.0,
      ~rules=[
        assured(18.0, "full"),
        declared(18.0, "full"),
        declared(13.0, "safe"),
        defaultRule("none"),
      ],
      (),
    ),
  ],
}

// Toggle this off to hit the real native age API on an explicitly tested device.
// The default lower bound exercises the KWS fallback where 18+ is required.
let useMockDeviceSignalsAPIResponse = true

let deviceSignals: option<ExpoAgeRange.response> = useMockDeviceSignalsAPIResponse
  ? Some({lowerBound: Null.make(16.0), upperBound: Null.null})
  : None

let resolve = async data => {
  await Promise.make((resolve, _) => Timer.setTimeout(resolve, 500.0)->ignore)
  data
}
