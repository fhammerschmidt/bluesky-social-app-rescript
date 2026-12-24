type activePack = {uri: string, isClip?: bool}

@module("#/state/shell/landing")
external useActiveStarterPack: unit => option<activePack> = "useActiveStarterPack"

@module("#/state/shell/landing")
external useSetActiveStarterPack: unit => option<activePack> => unit = "useSetActiveStarterPack"

@module("#/view/com/auth/LoggedOut") @scope("LoggedOutScreenState")
external loginOrCreateAccount: JoinRequestUi.screenState = "S_LoginOrCreateAccount"

@module("#/components/hooks/useRichText")
external useRichText: string => (Bindings.RichText.t, bool) = "useRichText"

@module("#/lib/constants") external joinedThisWeek: float = "JOINED_THIS_WEEK"
@module("#/env") external isWebMobileAndroid: bool = "IS_WEB_MOBILE_ANDROID"
@module("#/env") external isWeb: bool = "IS_WEB"

module Content = {
  type props = {ignoreTabletLayoutOffset: bool, children: React.element}
  @module("#/components/Layout") external make: React.component<props> = "Content"
}

module Button = {
  type props = {
    label: string,
    variant?: [#solid],
    color: [#primary | #secondary],
    size: [#large],
    style?: Bindings.NativeStyle.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ProfileCard = {
  type props = {
    profile: Bindings.ProfileModeration.view,
    moderationOpts: Bindings.ProfileModeration.options,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "Default"
}
