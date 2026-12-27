module Style = NativeStyle

type config = {enabled: bool}
type settings = {trendingDisabled: bool}
type settingsApi = {setTrendingDisabled: bool => unit}
@module("#/state/service-config") external useTrendingConfig: unit => config = "useTrendingConfig"

@module("#/state/preferences/trending")
external useTrendingSettings: unit => settings = "useTrendingSettings"

@module("#/state/preferences/trending")
external useTrendingSettingsApi: unit => settingsApi = "useTrendingSettingsApi"

@get external topicsFeature: PostUi.features => unknown = "TrendingExploreTopicsCountValue"
@send external getValue: (PostUi.features, unknown, float) => float = "getValue"

module Prompt = {
  let make = TrendingTopics.\"TrendingTopicsPrompt"
}

module TopicLink = {
  let make = TrendingTopics.\"TrendingTopicLink"
}

module OptionsButton = {
  type props = {
    variant: [#ghost],
    size: [#medium | #tiny],
    color: [#secondary],
    shape: [#round],
    label: string,
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size: [#md | #xs]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module BrowseLink = {
  type props = {label: string, to: string, children: RescriptUi.interaction => React.element}
  @module("#/components/Link") external make: React.component<props> = "Link"
}

module TrendLink = {
  type props = {
    testID: string,
    label: string,
    to: string,
    onPress?: unit => unit,
    style: Style.t,
    @as("PressableComponent") pressableComponent: NativeControls.pressableComponent,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

let renderSeeMore = (theme: RescriptUi.theme, {hovered, pressed}: RescriptUi.interaction) =>
  <RescriptUi.Text
    style={Style.Array([
      RescriptUi.textSm,
      RescriptUi.fontMedium,
      Style.Object(
        dict{
          "color": JsValue.toUnknown(
            hovered || pressed
              ? RescriptUi.contrast800(theme.palette)
              : RescriptUi.contrast500(theme.palette),
          ),
        },
      ),
    ])}
    numberOfLines=1.0
  >
    {Lingui.trans(Lingui.msgTag`See more`)}
  </RescriptUi.Text>

type phase = Hidden | Loading | Topics(UseGetTrendsQuery.data)

let phase = (~error, ~isLoading, ~isRefetching=false, data) =>
  if JsValue.isTruthy(error) {
    Hidden
  } else if isLoading {
    Loading
  } else {
    switch data {
    | Some(data) if Array.length(data.UseGetTrendsQuery.trends) > 0 =>
      isRefetching ? Loading : Topics(data)
    | _ => Hidden
    }
  }

let useModerateTrendingActors = actors => {
  let moderationOpts = PostUi.useModerationOpts()
  React.useMemo2(() =>
    switch moderationOpts {
    | Nullable.Value(opts) =>
      actors
      ->Array.filter(actor => {
        let decision = ProfileModeration.moderate(actor, opts)
        !PostUi.filtered(ProfileModeration.ui(decision, "avatar")) &&
        !PostUi.blurred(ProfileModeration.ui(decision, "avatar"))
      })
      ->Array.slice(~start=0, ~end=3)
    | _ => []
    }
  , (actors, moderationOpts))
}
