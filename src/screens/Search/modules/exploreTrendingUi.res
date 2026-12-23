module Style = Bindings.NativeStyle
module Trend = Bindings.TrendView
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
@module("#/state/queries/trending/useGetTrendsQuery") external defaultLimit: float = "DEFAULT_LIMIT"

@module("#/state/queries/trending/useGetTrendsQuery")
external defaultFetchLimit: float = "DEFAULT_FETCH_LIMIT"

type queryProps = {fetchLimit: float, limit: float}
type trends = {trends: Nullable.t<array<Trend.t>>, recId: Nullable.t<string>}

type query = {
  data: Nullable.t<trends>,
  error: Nullable.t<unknown>,
  isLoading: bool,
  isRefetching: bool,
}

@module("#/state/queries/trending/useGetTrendsQuery")
external useGetTrendsQuery: queryProps => query = "useGetTrendsQuery"

type gutters = (float, [#base])
@module("#/alf") external useGutters: gutters => Style.t = "useGutters"
@get external textContrastLow: Ui.themeAtoms => Style.t = "text_contrast_low"

@module("#/components/TrendingTopics")
external getTrendingTopicFeedUri: Trend.t => option<string> = "getTrendingTopicFeedUri"

@module("#/components/TrendingTopics")
external useTrendingTopicSeen: ([#explore], option<string>, float, Nullable.t<string>) => unit =
  "useTrendingTopicSeen"

module Prompt = {
  type props = {control: BadgeUi.dialogControl, onConfirm: unit => unit}

  @module("#/components/TrendingTopics")
  external make: React.component<props> = "TrendingTopicsPrompt"
}

module Link = {
  type props = {
    testID: string,
    label: string,
    to: string,
    onPress: Nullable.t<unit => unit>,
    style: Style.t,
    @as("PressableComponent") pressableComponent: Bindings.NativeControls.pressableComponent,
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
    value: Bindings.RichText.t,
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
