// The pager forwards its open render-prop object, including native shared values.
type rawProps = dict<unknown>
@get external feeds: rawProps => array<FeedNames.feedNameSource> = "feeds"
@get external onSelect: rawProps => Nullable.t<int => unknown> = "onSelect"
@get external onPressSelected: rawProps => unit => unit = "onPressSelected"
@get external selectedPage: rawProps => int = "selectedPage"
@get external testID: rawProps => Nullable.t<string> = "testID"
@get external tabBarAnchor: rawProps => Nullable.t<React.element> = "tabBarAnchor"

@get
external dragProgress: rawProps => Nullable.t<Bindings.Reanimated.sharedValue<float>> =
  "dragProgress"

@get
external dragState: rawProps => Nullable.t<
  Bindings.Reanimated.sharedValue<HomePagerUi.scrollState>,
> = "dragState"

type layoutProps = {children: React.element, tabBarAnchor: Nullable.t<React.element>}
@get external children: rawProps => React.element = "children"

@module("#/view/com/home/HomeHeaderLayoutMobile")
external mobileRaw: React.component<rawProps> = "HomeHeaderLayoutMobile"

module TabBar = {
  type props = {
    key?: string,
    onPressSelected: unit => unit,
    selectedPage: int,
    onSelect: int => unit,
    testID: Nullable.t<string>,
    items: array<string>,
    dragProgress: Nullable.t<Bindings.Reanimated.sharedValue<float>>,
    dragState: Nullable.t<Bindings.Reanimated.sharedValue<HomePagerUi.scrollState>>,
    transparent: bool,
  }

  @module("#/view/com/pager/TabBar") external make: React.component<props> = "TabBar"
}

type headerLayout = {onLayout: Bindings.NativeEvents.layoutEvent => unit}

@module("#/state/shell/shell-layout")
external useShellHeaderLayout: unit => headerLayout = "useShellHeaderLayout"

@module("#/view/icons/useLogoVariant") external useLogoVariant: unit => string = "useLogoVariant"
type gutters = (float, [#base])
@module("#/alf") external useGutters: gutters => Bindings.NativeStyle.t = "useGutters"
@module("#/lib/constants") external hitSlop10: Bindings.NativeEvents.hitSlop = "HITSLOP_10"

@send
external navClick: (
  PostUi.analytics,
  @as("nav:click") _,
  {"item": [#feeds], "surface": [#topBar]},
) => unit = "metric"

module Logo = {
  type props = {width: float}
  @module("#/view/icons/Logo") external make: React.component<props> = "Logo"
}

@unboxed
type feedTarget = Path(string) | Screen({screen: [#Feeds]})

module FeedLink = {
  type props = {
    testID?: string,
    to: feedTarget,
    hitSlop: Bindings.NativeEvents.hitSlop,
    label: string,
    size: [#small],
    variant: [#ghost],
    color: [#secondary],
    shape: [#square],
    onPress: unit => unit,
    style: Bindings.NativeStyle.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

@module("#/view/com/util/MainScrollProvider")
external useHomeHeaderTransform: unit => Bindings.NativeStyle.t = "useHomeHeaderTransform"

@module("#/components/Layout") external centerColumnWidth: float = "CENTER_COLUMN_WIDTH"

@module("#/components/Layout")
external buttonVisualAlignmentOffset: float = "BUTTON_VISUAL_ALIGNMENT_OFFSET"

type haptics
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"
@send external tap: haptics => unknown = "tap"

module PressableScale = {
  type props = {targetScale: float, onPress: unit => unit, children: React.element}

  @module("#/lib/custom-animations/PressableScale")
  external make: React.component<props> = "PressableScale"
}
