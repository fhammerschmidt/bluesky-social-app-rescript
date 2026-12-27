module Style = NativeStyle
module Trend = TrendView
module Ui = RescriptUi

@get external textContrastLow: Ui.themeAtoms => Style.t = "text_contrast_low"

// The existing Explore call supplies four JS arguments (no feed slice).
@module("#/components/TrendingTopics")
external useTrendingTopicSeen: ([#explore], option<string>, float, option<string>) => unit =
  "useTrendingTopicSeen"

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
