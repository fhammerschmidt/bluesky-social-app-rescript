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

@get external topicsEnable: featureAccess => string = "TopicsEnable"
@get external isBskyTeam: featureAccess => string = "IsBskyTeam"

type analyticsContext = {...baseContext, features: featureAccess}

module ProviderView: {
  type props = {children: React.element, metadata?: Metadata.mergeableMetadata}
  let make: React.component<props>
}

module FeaturesView: {
  type props = {children: React.element}
  let make: React.component<props>
}

let \"AnalyticsContext": React.component<ProviderView.props>
let \"AnalyticsFeaturesContext": React.component<FeaturesView.props>
let useAnalyticsBase: unit => baseContext
let useAnalytics: unit => analyticsContext
let setupDeviceId: promise<string>
type featureLifecycle = {init: promise<unit>, refresh: Features.refreshOptions => promise<unit>}
let features: featureLifecycle
let \"Features": dict<string>

type utils = {
  useMeta: option<Metadata.mergeableMetadata> => option<Metadata.mergeableMetadata>,
  accountToSessionMetadata: option<SessionAccount.t> => option<Metadata.sessionMetadata>,
}

let utils: utils
