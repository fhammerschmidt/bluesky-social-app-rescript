module Types = AgeAssuranceTypes
module Region = RescriptAtproto.AgeAssurance
type geolocation = GeolocationTypes.t
type region = Region.region
type config = Region.config
type deviceSignals = ExpoAgeRange.response

@get external keyRegionCode: Region.regionKey => Nullable.t<string> = "regionCode"

@get
external additionalVerificationMethods: region => Nullable.t<array<string>> =
  "additionalVerificationMethods"

@get external declaredAgeRaw: Types.metadata => Nullable.t<float> = "declaredAge"
@get external accountCreatedAtRaw: Types.metadata => Nullable.t<string> = "accountCreatedAt"
@get external stateAccess: Types.state => Types.access = "access"
@get external ruleAge: Region.rule => float = "age"

@module("#/lexicons") @scope(("app", "bsky", "ageassurance", "defs"))
external declaredOverAge: LexiconBindings.schema<Region.rule> = "configRegionRuleIfDeclaredOverAge"

@module("#/lexicons") @scope(("app", "bsky", "ageassurance", "defs"))
external declaredUnderAge: LexiconBindings.schema<Region.rule> =
  "configRegionRuleIfDeclaredUnderAge"

@module("#/geolocation") external useGeolocation: unit => geolocation = "useGeolocation"
@module("#/env") external isWeb: bool = "IS_WEB"

let accountCreatedAt = metadata =>
  switch metadata {
  | Nullable.Value(metadata) => accountCreatedAtRaw(metadata)
  | _ => Nullable.undefined
  }

let declaredAge = metadata =>
  switch metadata {
  | Nullable.Value(metadata) => declaredAgeRaw(metadata)
  | _ => Nullable.undefined
  }

let lowerBound = deviceSignals =>
  switch deviceSignals {
  | Nullable.Value(signals) => ExpoAgeRange.lowerBound(signals)
  | _ => Nullable.undefined
  }

/**
 * Resolves a geolocation to its matched age assurance region config, or
 * undefined when the geolocation matches no AA region.
 *
 * Regions scoped to other platforms via `platforms` are passed over entirely,
 * as if they weren't in the config - a later region matching the same
 * geolocation can still apply.
 *
 * This is the single source of truth for geolocation -> region resolution.
 * Device signals are written and read back under a key derived from the
 * matched region (see `createRegionKey`), so every site that resolves a region
 * for that purpose MUST go through this helper - independent re-implementations
 * risk desyncing the write and read keys and silently losing grants.
 */
let getAgeAssuranceRegionConfigForGeolocation = (config, geolocation) =>
  BskyAgeAssurance.getRegionConfig(
    config,
    {
      countryCode: GeolocationTypes.countryCode(geolocation)->Nullable.getOr(""),
      regionCode: GeolocationTypes.regionCode(geolocation),
      platform: (AgeAssuranceConstants.platform :> string),
    },
  )

/**
 * Get age assurance region config based on geolocation, with fallback to
 * app defaults if no region config is found.
 *
 * See {@link getAgeAssuranceRegionConfigForGeolocation} for the generic option,
 * which can return undefined if the geolocation does not match any AA region.
 */
let getAgeAssuranceRegionConfigWithFallback = (config, geolocation) => {
  let region = getAgeAssuranceRegionConfigForGeolocation(config, geolocation)
  JsValue.isTruthy(region) ? Nullable.getUnsafe(region) : AgeAssuranceConstants.fallbackRegionConfig
}

/**
 * Returns the verification methods permitted for a region *in addition to* the
 * always-supported KWS flow. Empty when the region doesn't specify any (the
 * historical KWS-only behavior).
 */
let getRegionAdditionalVerificationMethods = region =>
  additionalVerificationMethods(region)->Nullable.getOr([])

/**
 * Whether a region permits satisfying age assurance via the native on-device
 * age APIs (Apple Declared Age Range / Google Play Age Signals).
 */
let regionAllowsDeviceVerification = region =>
  getRegionAdditionalVerificationMethods(region)->Array.includes("device")

/**
 * Builds the cache key for a region's device signals — a `country[-region]`
 * string (e.g. `US-TX` or `GB`). This is the key under which on-device
 * assurance is stored and read back, which is what binds a grant to its capture
 * region.
 */
let createRegionKey = (region: Region.regionKey) =>
  if JsValue.isTruthy(keyRegionCode(region)) {
    `${region.countryCode}-${Nullable.getUnsafe(keyRegionCode(region))}`
  } else {
    region.countryCode
  }

type assured = {assuredAge?: float}

/**
 * Derives age assurance data from native device signals for the given region,
 * but only when the region permits device verification. The signals are
 * expected to already be resolved to the user's current region (see
 * `getDeviceSignalsFromCacheForRegion`), so a grant captured in another region
 * won't reach here.
 *
 * The OS-provided `lowerBound` is the minimum age the platform will attest to,
 * which maps onto the `assuredAge` input of the rule engine (i.e.
 * `IfAssuredOverAge`/`IfAssuredUnderAge` rules).
 *
 * Always returns an object (so callers can spread it unconditionally); fields
 * are populated only when device verification applies and the OS provided
 * usable data.
 */
let getAgeAssuranceDataFromDeviceSignals = (region, deviceSignals) =>
  if !regionAllowsDeviceVerification(region) {
    {assuredAge: ?None}
  } else {
    let lowerBound = lowerBound(deviceSignals)
    {assuredAge: ?{typeof(lowerBound) == #number ? Some(Nullable.getUnsafe(lowerBound)) : None}}
  }

let accessRank = JsObject.fromEntries([
  (Types.\"AgeAssuranceAccess".none :> string, 0.0),
  (Types.\"AgeAssuranceAccess".safe :> string, 1.0),
  (Types.\"AgeAssuranceAccess".full :> string, 2.0),
  (Types.\"AgeAssuranceAccess".unknown :> string, -1.0),
])

let rawAccess = result =>
  switch result {
  | Nullable.Value(result) => BskyAgeAssurance.access(result)
  | _ => Nullable.undefined
  }

let rank = result => {
  let access = switch rawAccess(result) {
  | Nullable.Value(access) => access
  | _ => (Types.\"AgeAssuranceAccess".unknown :> string)
  }
  accessRank->Dict.getUnsafe(access)
}

type updateInput = {region: region, metadata?: Types.metadata, deviceSignals?: deviceSignals}
@get external updateMetadata: updateInput => Nullable.t<Types.metadata> = "metadata"
@get external updateDevice: updateInput => Nullable.t<deviceSignals> = "deviceSignals"

/**
 * Whether correcting the user's declared age (i.e. updating their birthdate)
 * could meaningfully improve their standing in the current region.
 *
 * There are two ways a birthdate update can help:
 *
 * 1. Raising the rule-engine access level. Some regions grant `safe`/`full` off
 *    a sufficient *declared* age, so a user whose birthdate is wrong (too young)
 *    can unlock more by correcting it. Other regions gate higher access purely
 *    on an *assured* age (or account date), where a declared age changes
 *    nothing.
 * 2. Crossing the region's `minAccessAge`. Below it the user is hard-blocked
 *    with no verify path (see `isOverRegionMinAccessAge` gating in the
 *    NoAccessScreen); crossing it unlocks the verify flow, which is itself a
 *    path to more access even when the rule-engine level would still be `none`.
 *
 * We answer by simulating the real rule engine: hold `accountCreatedAt` and
 * the device-derived `assuredAge` fixed and re-run access for a set of
 * candidate declared ages drawn from the region's declared-age rule thresholds
 * and its `minAccessAge`. If any candidate yields strictly more access, or
 * crosses `minAccessAge` when the current declared age doesn't, a birthdate
 * update could help. Simulating rather than statically inspecting rules means
 * first-match precedence (e.g. an assured/account rule pre-empting a declared
 * rule) is handled correctly for free.
 *
 * `deviceSignals` must be passed so the baseline matches the user's *real*
 * computed access (see `computeAgeAssuranceState`, which derives `assuredAge`
 * the same way). Without it, a device-assured user's baseline would compute
 * lower than their actual access and we'd claim a birthdate update helps when
 * it can't - and account-date rules would flip on when they're really skipped
 * (the engine bypasses them whenever `assuredAge` is set).
 */
let canBirthdateUpdateIncreaseAccess = input => {
  let region = input.region
  let metadata = updateMetadata(input)
  let deviceSignals = updateDevice(input)
  let assured = getAgeAssuranceDataFromDeviceSignals(region, deviceSignals)
  let assuredAge = assured.assuredAge
  let baseline = BskyAgeAssurance.computeRegionAccess(
    region,
    {
      accountCreatedAt: accountCreatedAt(metadata),
      declaredAge: declaredAge(metadata),
      ?assuredAge,
    },
  )
  let baselineRank = rank(baseline)
  let baselineOverMin =
    declaredAge(metadata) !== Nullable.undefined &&
      Nullable.getUnsafe(declaredAge(metadata)) >= region.minAccessAge
  // Probe the same rule thresholds and region minimum, preserving first-match precedence.
  let thresholds = Set.fromArray([region.minAccessAge])
  for rule of Array.asIterable(region.rules) {
    if (
      LexiconBindings.isType(declaredOverAge, rule) ||
      LexiconBindings.isType(declaredUnderAge, rule)
    ) {
      thresholds->Set.add(ruleAge(rule))
    }
  }
  let candidates = Set.fromArray([])
  for threshold of Set.asIterable(thresholds) {
    candidates->Set.add(threshold)
    candidates->Set.add(Math.max(0.0, threshold - 1.0))
  }
  let increased = ref(false)
  for age of Set.asIterable(candidates) {
    let result = BskyAgeAssurance.computeRegionAccess(
      region,
      {
        accountCreatedAt: accountCreatedAt(metadata),
        declaredAge: Nullable.make(age),
        ?assuredAge,
      },
    )
    let score = rank(result)
    let overMin = age >= region.minAccessAge
    if score > baselineRank || (overMin && !baselineOverMin) {
      increased := true
      break
    }
  }
  increased.contents
}

/**
 * Hook to get the age assurance region config based on current geolocation.
 * Does not fall-back to our app defaults. If no config is found, returns
 * undefined, which indicates no regional age assurance rules apply.
 */
let useAgeAssuranceRegionConfig = () => {
  let geolocation = useGeolocation()
  let {config} = AgeAssuranceServerDataUi.useContext()
  React.useMemo2(() =>
    switch config {
    | Some(config) if JsValue.isTruthy(config) =>
      getAgeAssuranceRegionConfigForGeolocation(config, geolocation)
    | _ => Nullable.undefined
    }
  , (config, geolocation))
}

/**
 * Hook to get the age assurance region config based on current geolocation.
 * Falls back to our app defaults if no region config is found.
 */
let useAgeAssuranceRegionConfigWithFallback = () => {
  let region = useAgeAssuranceRegionConfig()
  JsValue.isTruthy(region) ? Nullable.getUnsafe(region) : AgeAssuranceConstants.fallbackRegionConfig
}

/**
 * Some users may have erroneously set their birth date to the current date
 * if one wasn't set on their account. We previously didn't do validation on
 * the bday dialog, and it defaulted to the current date. This bug _has_ been
 * seen in production, so we need to check for it where possible.
 */
let isLegacyBirthdateBug = birthDate =>
  ["2025", "2024", "2023"]->Array.includes(
    (JsValue.isTruthy(birthDate) ? birthDate : "")->String.slice(~start=0, ~end=4),
  )

@module("#/lib/strings/time") external getAge: Date.t => float = "getAge"

/**
 * Returns whether the date (converted to an age as a whole integer) is under
 * the provided minimum age.
 */
let isUnderAge = (birthDate, age) => getAge(Date.fromString(birthDate)) < age

let getBirthdateStringFromAge = age => {
  let today = Date.make()
  JsDate.makeWithYMDNumeric(
    Date.getFullYear(today)->Int.toFloat - age,
    Date.getMonth(today)->Int.toFloat,
    Date.getDate(today)->Int.toFloat - 1.0,
  )->Date.toISOString
}

@module("#/state/queries/preferences/const")
external defaultLabels: dict<SdkModeration.labelPreference> = "DEFAULT_LOGGED_OUT_LABEL_PREFERENCES"

external moderationPrefsFromCopy: dict<unknown> => SdkModeration.fullPrefs = "%identity"

let makeAgeRestrictedModerationPrefs = (prefs: SdkModeration.fullPrefs) =>
  if isWeb {
    let copy = dict{}
    JsObject.copyOwnEnumerableTo(copy, prefs)
    JsObject.defineProperty(
      copy,
      JsObject.String("adultContentEnabled"),
      {value: JsValue.toUnknown(false), enumerable: true, configurable: true, writable: true},
    )->ignore
    JsObject.defineProperty(
      copy,
      JsObject.String("labels"),
      {
        value: JsValue.toUnknown(defaultLabels),
        enumerable: true,
        configurable: true,
        writable: true,
      },
    )->ignore
    moderationPrefsFromCopy(copy)
  } else {
    JsObject.copyWithOverrides(
      prefs,
      dict{
        "adultContentEnabled": JsValue.toUnknown(false),
        "labels": JsValue.toUnknown(defaultLabels),
      },
    )
  }

type flagsInput = {
  state: Types.state,
  regionConfig: region,
  metadata?: Types.metadata,
  deviceSignals?: deviceSignals,
}

@get external flagsMetadata: flagsInput => Nullable.t<Types.metadata> = "metadata"
@get external flagsDevice: flagsInput => Nullable.t<deviceSignals> = "deviceSignals"

let computeAgeAssuranceFlags = (input: flagsInput): Types.flags => {
  let state = input.state
  let regionConfig = input.regionConfig
  let metadata = flagsMetadata(input)
  let deviceSignals = flagsDevice(input)
  let isAgeRestricted = stateAccess(state) !== Types.\"AgeAssuranceAccess".full
  let chatDisabled = isAgeRestricted
  let isDeclaredUnderAdultAge = JsValue.isTruthy(declaredAge(metadata))
    ? Nullable.getUnsafe(declaredAge(metadata)) < 18.0
    : true
  let groupChatDisabled = chatDisabled || isDeclaredUnderAdultAge
  let isOverRegionMinAccessAge = JsValue.isTruthy(declaredAge(metadata))
    ? Nullable.getUnsafe(declaredAge(metadata)) >= regionConfig.minAccessAge
    : false
  let isOverAppMinAccessAge = JsValue.isTruthy(declaredAge(metadata))
    ? Nullable.getUnsafe(declaredAge(metadata)) >= AgeAssuranceConstants.minAccessAge
    : false
  let adultContentDisabled =
    stateAccess(state) !== Types.\"AgeAssuranceAccess".full || isDeclaredUnderAdultAge
  let allowsDeviceVerification =
    AgeAssuranceConstants.deviceSignalsSupported && regionAllowsDeviceVerification(regionConfig)
  let hasSharedDeviceSignals = lowerBound(deviceSignals) !== Nullable.undefined
  {
    isAgeRestricted,
    adultContentDisabled,
    chatDisabled,
    groupChatDisabled,
    hasDeclaredAge: declaredAge(metadata) !== Nullable.undefined,
    isDeclaredUnderAdultAge,
    isOverRegionMinAccessAge,
    isOverAppMinAccessAge,
    allowsDeviceVerification,
    hasSharedDeviceSignals,
  }
}

@module("#/geolocation/util")
external usRegionNameToRegionCode: dict<string> = "USRegionNameToRegionCode"

@module("#/locale/helpers") external regionName: (string, string) => string = "regionName"

let usRegionCodeToRegionName =
  usRegionNameToRegionCode
  ->JsObject.entries
  ->JsArray.map(((name, code)) => (code, name))
  ->JsObject.fromEntries

let createGeolocationString = (geolocation, appLang) => {
  let countryCode = GeolocationTypes.countryCode(geolocation)
  let regionCode = GeolocationTypes.regionCode(geolocation)
  if !JsValue.isTruthy(countryCode) {
    None
  } else {
    let countryCode = Nullable.getUnsafe(countryCode)
    let country = regionName(countryCode, appLang)
    if country === countryCode {
      None
    } else if JsValue.isTruthy(regionCode) && countryCode === "US" {
      let state = usRegionCodeToRegionName->Dict.getUnsafe(Nullable.getUnsafe(regionCode))
      JsValue.isTruthy(state) ? Some(`${state}, ${country}`) : Some(country)
    } else {
      Some(country)
    }
  }
}
