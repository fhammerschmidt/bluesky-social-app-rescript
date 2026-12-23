module Ui = RescriptUi
module Style = Bindings.NativeStyle

type childrenProps = {children?: React.element}
type emptyProps = {key?: string}

type portalGroup = {
  @as("Provider") provider: React.component<childrenProps>,
  @as("Portal") portal: React.component<childrenProps>,
  @as("Outlet") outlet: React.component<emptyProps>,
}

@module("#/components/Portal") external createPortalGroup: unit => portalGroup = "createPortalGroup"
type breakpoints = {gtPhone: bool, gtMobile: bool}
@module("#/alf") external useBreakpoints: unit => breakpoints = "useBreakpoints"
@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/env") external isInternal: bool = "IS_INTERNAL"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/components/Layout") external headerSlotSize: float = "HEADER_SLOT_SIZE"
@module("#/alf") @scope(("tokens", "space")) external spaceLg: float = "lg"
@module("#/alf") @scope(("tokens", "space")) external spaceMd: float = "md"
@module("#/alf") @return(nullable) external webNumber: float => option<float> = "web"
@tag("type") type shellAction = | @as("skip") Skip({})

@module("#/state/shell")
external useOnboardingDispatch: unit => shellAction => unit = "useOnboardingDispatch"

@module("#/alf") @scope("atoms") external fixed: Style.t = "fixed"
@module("#/alf") @scope("atoms") external inset0: Style.t = "inset_0"
@module("#/alf") @scope("atoms") external top0: Style.t = "top_0"
@module("#/alf") @scope("atoms") external left0: Style.t = "left_0"
@module("#/alf") @scope("atoms") external right0: Style.t = "right_0"
@module("#/alf") @scope("atoms") external pxXl: Style.t = "px_xl"
@module("#/alf") @scope("atoms") external px5xl: Style.t = "px_5xl"
@module("#/alf") @scope("atoms") external py2xl: Style.t = "py_2xl"
@module("#/alf") @scope("atoms") external pyMd: Style.t = "py_md"
@module("#/alf") @scope("atoms") external justifyBetween: Style.t = "justify_between"
@module("#/alf") @scope("atoms") external borderT: Style.t = "border_t"
@module("#/alf") @scope("atoms") external hFull: Style.t = "h_full"
@module("#/alf") @scope("atoms") external pointerEventsBoxNone: Style.t = "pointer_events_box_none"
@module("#/alf") @scope("atoms") external text3xl: Style.t = "text_3xl"
@module("#/alf") @scope("atoms") external fontBold: Style.t = "font_bold"

module BackButton = {
  type props = {
    color: [#secondary],
    variant: [#ghost],
    shape: [#round | #square],
    size: [#small],
    label: string,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module DevButton = {
  type props = {
    variant: [#ghost],
    color: [#negative],
    size: [#tiny],
    onPress: unit => unit,
    label: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Icon = {
  type props = {icon: TEMPLATE.icon, size: [#lg]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module P = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "P"
}
