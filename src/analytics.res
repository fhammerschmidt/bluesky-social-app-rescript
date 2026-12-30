type baseContext = {
  metadata: Metadata.metadata,
  logger: AnalyticsLogging.t,
  metric: 'payload 'metadata. (string, 'payload, option<'metadata>) => unit,
}

@send external metricWithoutMetadata: (baseContext, string, 'payload) => unit = "metric"

@send
external metricEventWithoutMetadata: (baseContext, MetricEvent.event<'payload>, 'payload) => unit =
  "metric"

// Typed event keys preserve the original native metric call. Legacy raw
// callers are migrated by event family.
@send
external metricEvent: (
  baseContext,
  MetricEvent.event<'payload>,
  'payload,
  option<'metadata>,
) => unit = "metric"

type featureAccess = {
  enabled: string => bool,
  getValue: 'a. (string, 'a) => 'a,
}

type context = {...baseContext, features?: featureAccess}
@get external topicsEnable: featureAccess => string = "TopicsEnable"
@get external isBskyTeam: featureAccess => string = "IsBskyTeam"

type analyticsContext = {...baseContext, features: featureAccess}

type subscription = {remove: unit => unit}

@module("#/storage") @scope("account")
external getBetaFlag: array<string> => option<bool> = "get"

@module("#/storage") @scope("account")
external subscribeToAccount: (array<string>, unit => unit) => subscription =
  "addOnValueChangedListener"

@get external metricBase: 'metadata => Nullable.t<dict<unknown>> = "base"
@get external metricDeviceId: dict<unknown> => Nullable.t<string> = "deviceId"
let deviceId = AnalyticsLogging.deviceId

// The feature provider establishes this required field; the guard in
// useAnalytics checks its presence before exposing the known context.
external requiredFeatures: context => analyticsContext = "%identity"

let merge = (a, b) => {
  let result = dict{}
  JsObject.copyOwnEnumerableTo(result, a)
  JsObject.copyOwnEnumerableTo(result, b)
  result
}

let defaultMetric = (event, payload, metadata) => {
  let snapshot = dict{}
  metadata->Option.forEach(value => JsObject.copyOwnEnumerableTo(snapshot, value))
  let base = dict{}
  let readBase = () => metadata->Option.flatMap(value => metricBase(value)->Nullable.toOption)
  readBase()->Option.forEach(value => JsObject.copyOwnEnumerableTo(base, value))
  let id = switch readBase() {
  | Some(base) =>
    switch metricDeviceId(base) {
    | Nullable.Value(id) => id
    | _ => deviceId()
    }
  | _ => deviceId()
  }
  Dict.set(base, "deviceId", JsValue.toUnknown(id))
  Dict.set(base, "sessionId", JsValue.toUnknown(Identifiers.getSessionId()))
  Dict.set(snapshot, "base", JsValue.toUnknown(base))
  Dict.set(snapshot, "navigation", JsValue.toUnknown(Metadata.getNavigationMetadata()))
  if JsObject.hasProperty(snapshot, "__meta") {
    JsObject.deleteProperty(snapshot, "__meta")->ignore
  }
  AnalyticsMetrics.metrics.track(event, payload, Some(snapshot))
}

let defaultLogger = AnalyticsLogging.createLogger(#logger, dict{})

let context = {
  logger: defaultLogger,
  metric: defaultMetric,
  metadata: {
    base: {
      deviceId: deviceId(),
      platform: (NativeApi.Platform.os :> string),
      appVersion: AppEnv.appVersion,
      bundleIdentifier: AppEnv.bundleIdentifier,
      bundleDate: AppEnv.bundleDate,
      referrerSrc: RefParams.src,
      referrerUrl: RefParams.url,
    },
    geolocation: GeolocationStorage.get(["geolocationServiceResponse"])
    ->Option.filter(JsValue.isTruthy)
    ->Option.getOr({
      countryCode: Some(""),
      regionCode: Some(""),
      city: "",
    }),
  },
}

let context = React.createContext(context)
ReactState.setContextDisplayName(context, "AnalyticsContext")

let setupDeviceId = Identifiers.getAndMigrateDeviceId()
type featureLifecycle = {init: promise<unit>, refresh: Features.refreshOptions => promise<unit>}
let features: featureLifecycle = {init: Features.init, refresh: Features.refresh}
let \"Features" = Features.\"Features"

type utils = {
  useMeta: option<Metadata.mergeableMetadata> => option<Metadata.mergeableMetadata>,
  accountToSessionMetadata: option<SessionAccount.t> => option<Metadata.sessionMetadata>,
}

let utils = {
  useMeta: AnalyticsUtils.useMeta,
  accountToSessionMetadata: AnalyticsUtils.accountToSessionMetadata,
}

let useAccountIsBetaUser = did => {
  let subscribe = React.useCallback1(onChange =>
    switch did {
    | Some(did) if did !== "" =>
      let sub = subscribeToAccount([did, "isBetaUser"], onChange)
      () => sub.remove()
    | _ => () => ()
    }
  , [did])
  let getSnapshot = React.useCallback1(() =>
    switch did {
    | Some(did) if did !== "" => getBetaFlag([did, "isBetaUser"])
    | _ => None
    }
  , [did])
  React.useSyncExternalStore(~subscribe, ~getSnapshot)
}

module Provider = {
  let make = React.Context.provider(context)
}

module ProviderView = {
  type props = {children: React.element, metadata?: Metadata.mergeableMetadata}

  @react.componentWithProps
  let make = ({children, ?metadata}: props) => {
    switch metadata {
    | Some(metadata) if !JsObject.hasProperty(metadata, "__meta") =>
      JsError.throwWithMessage("Use the useMeta() helper when passing metadata to AnalyticsContext")
    | _ => ()
    }
    let id = deviceId()
    let geolocation = GeolocationService.useGeolocationServiceResponse()
    let parentContext = React.useContext(context)
    let did =
      metadata
      ->Option.flatMap(value => value.session)
      ->Option.map(value => value.did)
      ->Option.orElse(parentContext.metadata.session->Option.map(session => session.did))
    let isBetaUser = useAccountIsBetaUser(did)
    let childContext = React.useMemo5(() => {
      // Merge the own optional fields (including explicit undefined and the
      // useMeta marker) without manufacturing a new field for an absent key.
      let combined = JsObject.copyWithOverrides(parentContext.metadata, metadata)
      let base = {...parentContext.metadata.base, deviceId: id, ?isBetaUser}
      let combinedMetadata = {...combined, base, geolocation}
      let logger = AnalyticsLogging.createLogger(
        #logger,
        Metadata.getMetadataForLogger(combinedMetadata),
      )
      let metric = (event, payload, extraMetadata) =>
        parentContext.metric(event, payload, Some(merge(combinedMetadata, extraMetadata)))
      {...parentContext, logger, metadata: combinedMetadata, metric}
    }, (parentContext, metadata, id, isBetaUser, geolocation))
    <Provider value=childContext>{children}</Provider>
  }
}

let \"AnalyticsContext" = ProviderView.make

let sessionMetadataForResult = (
  parentContext: context,
  result: GrowthBook.evaluationResult,
): option<Metadata.mergeableMetadata> => {
  if result.hashAttribute !== "did" {
    None
  } else {
    parentContext.metadata.session->Option.map(session => {
      Metadata.session: {...session, did: result.hashValue},
    })
  }
}

module FeaturesView = {
  type props = {children: React.element}

  @react.componentWithProps
  let make = ({children}: props) => {
    let parentContext = React.useContext(context)
    let feats = Features.features
    // Register before setAttributes, which can synchronously evaluate gates.
    GrowthBook.setTrackingCallback(feats, (experiment, result) => {
      metricEvent(
        parentContext :> baseContext,
        MetricEvent.experimentViewed,
        {experimentId: experiment.key, variationId: result.key},
        sessionMetadataForResult(parentContext, result),
      )
    })
    GrowthBook.setFeatureUsageCallback(feats, (feature, result) => {
      metricEvent(
        parentContext :> baseContext,
        MetricEvent.featureViewed,
        {
          featureId: feature,
          featureResultValue: result.value,
          experimentId: ?(result.experiment->Option.map(experiment => experiment.key)),
          variationId: ?(result.experimentResult->Option.map(experiment => experiment.key)),
        },
        result.experimentResult->Option.flatMap(sessionMetadataForResult(parentContext, _)),
      )
      FeatureFlags.recordFeatureFlagEvaluation(feature, result.value)
    })
    Features.setAttributes(parentContext.metadata)
    let childContext = React.useMemo1(() => {
      let access: featureAccess = {
        enabled: feature => GrowthBook.isOn(feats, feature),
        getValue: (feature, defaultValue) =>
          GrowthBook.getFeatureValue(feats, feature, defaultValue),
      }
      let values = JsObject.copyWithOverrides(access, Features.\"Features")
      {...parentContext, features: values}
    }, [parentContext])
    <Provider value=childContext>{children}</Provider>
  }
}

let \"AnalyticsFeaturesContext" = FeaturesView.make

let useAnalyticsBase = () => (React.useContext(context) :> baseContext)

let useAnalytics = () => {
  let ctx = React.useContext(context)
  if !JsObject.hasProperty(ctx, "features") {
    JsError.throwWithMessage("useAnalytics must be used within an AnalyticsFeaturesContext")
  }
  requiredFeatures(ctx)
}
