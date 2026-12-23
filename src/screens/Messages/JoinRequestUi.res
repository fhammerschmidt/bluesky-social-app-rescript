module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Invite = ChatInviteUi

type imageSource

@module("../../../assets/images/chat-desktop-bg-dark.webp")
external desktopDarkBg: imageSource = "default"

@module("../../../assets/images/chat-desktop-bg-dim.webp")
external desktopDimBg: imageSource = "default"

@module("../../../assets/images/chat-desktop-bg-light.webp")
external desktopLightBg: imageSource = "default"

@module("../../../assets/images/chat-mobile-bg-dark.webp")
external mobileDarkBg: imageSource = "default"

@module("../../../assets/images/chat-mobile-bg-dim.webp")
external mobileDimBg: imageSource = "default"

@module("../../../assets/images/chat-mobile-bg-light.webp")
external mobileLightBg: imageSource = "default"

@get external themeName: Ui.theme => string = "name"
@get external shadowXl: Ui.themeAtoms => Ui.colorAtom = "shadow_xl"
type breakpoints = {gtMobile: bool, gtTablet: bool}
@module("#/alf") external useBreakpoints: unit => breakpoints = "useBreakpoints"
type landing = {code: option<string>}

@module("#/state/shell/landing")
external useActiveGroupChatJoinRequest: unit => Nullable.t<landing> =
  "useActiveGroupChatJoinRequest"

type queryProps = {codes: option<array<string>>, hasSession: bool}
type query = {data: Nullable.t<Invite.previewData>, error: Nullable.t<unknown>}

@module("#/state/queries/join-links")
external useJoinLinkPreviewsQuery: queryProps => query = "useJoinLinkPreviewsQuery"

type screenState

@module("#/view/com/auth/LoggedOut") @scope("LoggedOutScreenState")
external login: screenState = "S_Login"

@module("#/view/com/auth/LoggedOut") @scope("LoggedOutScreenState")
external createAccount: screenState = "S_CreateAccount"

@module("#/alf") @scope("atoms") external utilScreenOuter: Style.t = "util_screen_outer"
@module("#/alf") @scope("atoms") external mbSm: Style.t = "mb_sm"
@module("#/alf") @scope("atoms") external mbXs: Style.t = "mb_xs"
@module("#/alf") @scope("atoms") external mr2xs: Style.t = "mr_2xs"
@module("#/alf") @scope("atoms") external text4xl: Style.t = "text_4xl"
@module("#/alf") @scope("atoms") external zoomFadeIn: Style.t = "zoom_fade_in"
@module("#/alf") @scope("atoms") external gapLg: Style.t = "gap_lg"
@module("#/alf") @scope("atoms") external pt4xl: Style.t = "pt_4xl"

module ImageBackground = {
  type props = {
    source: imageSource,
    style: Style.t,
    contentFit: [#contain | #cover],
    children: React.element,
  }

  @module("expo-image") external make: React.component<props> = "ImageBackground"
}

module Logo = {
  type props = {width: float, fill: string, style: Style.t}

  @module("#/view/icons/LogomarkWithType")
  external make: React.component<props> = "LogomarkWithType"
}

module Button = {
  type props = {
    testID: string,
    label: string,
    accessibilityHint: string,
    onPress: unit => unit,
    size: [#large],
    color: [#primary | #secondary | #secondary_inverted],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
