module Style = NativeStyle
module Trend = TrendView
module Ui = RescriptUi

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
type gutters = (float, [#base])
@module("#/alf") external useGutters: gutters => Style.t = "useGutters"
@get external textContrastLow: Ui.themeAtoms => Style.t = "text_contrast_low"

// The existing Explore call supplies four JS arguments (no feed slice).
@module("#/components/TrendingTopics")
external useTrendingTopicSeen: ([#explore], option<string>, float, option<string>) => unit =
  "useTrendingTopicSeen"

module Prompt = {
  let make = TrendingTopics.\"TrendingTopicsPrompt"
}

module Link = {
  type props = {
    testID: string,
    label: string,
    to: string,
    onPress?: unit => unit,
    style: Style.t,
    @as("PressableComponent") pressableComponent: NativeControls.pressableComponent,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module SubtleHover = {
  type props = {hover: bool, native: bool}
  @module("#/components/SubtleHover") external make: React.component<props> = "SubtleHover"
}

module RichText = {
  type props = {
    value: Bindings.SdkRichText.t,
    disableLinks: bool,
    style: Style.t,
    numberOfLines: float,
  }

  @module("#/components/RichText") external make: React.component<props> = "RichText"
}

module Placeholder = {
  type props = {width: float, height: float, style?: Style.t}

  @module("#/view/com/util/LoadingPlaceholder")
  external make: React.component<props> = "LoadingPlaceholder"
}

@module("#/alf") @scope("atoms") external mtXs: Style.t = "mt_xs"

type fonts = {scaleMultiplier: float}
type alf = {fonts: fonts}
@module("#/alf") external useAlf: unit => alf = "useAlf"
@module("#/alf/util/dimensions") external useNativeFontScale: unit => float = "useNativeFontScale"
