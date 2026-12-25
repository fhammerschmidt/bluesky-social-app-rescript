module Style = Bindings.NativeStyle
module Ui = RescriptUi
module View = Bindings.NativeView
module Events = Bindings.NativeEvents

type offset = {x: float, width: float}
// Native indexed assignment intentionally creates sparse slots as measurements arrive.
@set_index external setOffset: (array<option<offset>>, int, offset) => unit = ""

type tabProps = {
  onSelectTab: int => unit,
  interest: string,
  active: bool,
  index: int,
  interestsDisplayName: string,
  onLayout: (int, float, float) => unit,
}

type tab = React.component<tabProps>

type props = {
  onSelectTab: string => unit,
  interests: array<string>,
  selectedInterest: string,
  interestsDisplayNames: dict<string>,
  disabled?: bool,
  @as("TabComponent") tabComponent?: tab,
  contentContainerStyle?: Style.t,
  gutterWidth?: float,
}

module Scroll = {
  type props = {
    ref: React.ref<Nullable.t<View.scrollView>>,
    contentContainerStyle: Style.t,
    showsHorizontalScrollIndicator: bool,
    decelerationRate: [#fast],
    snapToOffsets: option<array<float>>,
    onLayout: Events.sizeEvent => unit,
    onContentSizeChange: float => unit,
    onScroll: Events.scrollEvent => unit,
    scrollEventThrottle: float,
    children: React.element,
  }

  @module("#/view/com/pager/DraggableScrollView")
  external make: React.component<props> = "DraggableScrollView"
}

module Drawer = {
  type props = {children: React.element}

  @module("#/view/shell/BlockDrawerGesture")
  external make: React.component<props> = "BlockDrawerGesture"
}

module ScrollerButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    onPressIn: unit => unit,
    onPressOut: unit => unit,
    color: [#secondary],
    size: [#small],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module TabButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    style: Style.t,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size?: [#lg]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: (unit => unit) => unit => unit = "useNonReactiveCallback"

@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/alf") @scope(("tokens", "space")) external spaceLg: float = "lg"
@module("#/alf") @scope("atoms") external top0: Style.t = "top_0"
@module("#/alf") @scope("atoms") external left0: Style.t = "left_0"
@module("#/alf") @scope("atoms") external right0: Style.t = "right_0"
@module("#/alf") @scope("atoms") external bottom0: Style.t = "bottom_0"
@module("#/alf") @scope("atoms") external prMd: Style.t = "pr_md"
@module("#/alf") @scope("atoms") external plMd: Style.t = "pl_md"
@module("#/alf") @scope("atoms") external hFull: Style.t = "h_full"
@module("#/alf") @scope("atoms") external aspectSquare: Style.t = "aspect_square"
@module("#/alf") @scope("atoms") external pxLg: Style.t = "px_lg"
@get external borderContrastMedium: Ui.themeAtoms => Style.t = "border_contrast_medium"
@get external primary25: Ui.palette => string = "primary_25"
@get_index external displayName: (dict<string>, string) => string = ""
