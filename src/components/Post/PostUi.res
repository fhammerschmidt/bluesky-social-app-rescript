// App-specific profile and analytics interop shared by post metadata.
module Profile = ProfileModeration
module Style = NativeStyle

@get external handle: Profile.view => string = "handle"
@get external displayName: Profile.view => Nullable.t<string> = "displayName"
@get external filtered: Profile.ui => bool = "filter"
@get external blurred: Profile.ui => bool = "blur"
@send external displayNameUi: (Profile.decision, [#displayName]) => DisplayNames.moderation = "ui"

@module("#/lib/routes/links") @variadic
external makeProfileLink: (Profile.view, array<string>) => string = "makeProfileLink"

@module("#/state/preferences/ModerationOptions")
external useModerationOpts: unit => Nullable.t<Profile.options> = "useModerationOpts"

type analytics = MetricEvent.sink
type features
@module("#/analytics") external useAnalytics: unit => analytics = "useAnalytics"
@get external features: analytics => features = "features"
@send external enabled: (features, string) => bool = "enabled"
@send external metric: (analytics, string, dict<unknown>) => unit = "metric"

module Link = {
  type props = {
    to: string,
    label: string,
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

type associated = {labeler?: bool}
@get external associated: Profile.view => Nullable.t<associated> = "associated"

let avatarKind = profile =>
  switch associated(profile) {
  | Nullable.Value(data) if data.labeler->Option.getOr(false) => #labeler
  | _ => #user
  }

type profileQueryOptions = {did: string}
type profileQuery = {data: Nullable.t<Profile.view>}

@module("#/state/queries/profile")
external useProfileQuery: profileQueryOptions => profileQuery = "useProfileQuery"

@get external followSortEnable: features => string = "FollowSortEnable"
@get external importContactsSettingsDisable: features => string = "ImportContactsSettingsDisable"

@get external postGalleryEmbedEnable: features => string = "PostGalleryEmbedEnable"

@get external debugFeedContext: features => string = "DebugFeedContext"
@get external atmosphereFlag: features => string = "AtmosphereScreenEnable"

@get external profileQueryData: profileQuery => Nullable.t<Profile.view> = "data"
@get external profileQueryIsLoading: profileQuery => bool = "isLoading"

@send external metricRaw: (analytics, string, dict<unknown>) => unknown = "metric"
type logger
@get external logger: analytics => logger = "logger"
@send external loggerErrorRaw: (logger, string, dict<unknown>) => unknown = "error"

@send external metricPayload: (analytics, string, 'payload) => unit = "metric"

@send external metricEvent: (analytics, MetricEvent.event<'payload>, 'payload) => unit = "metric"

@send
external metricEventWithMetadata: (
  analytics,
  MetricEvent.event<'payload>,
  'payload,
  'metadata,
) => unit = "metric"
