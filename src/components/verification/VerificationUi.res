module Style = NativeStyle
module Ui = RescriptUi
module Profile = ProfileModeration
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue

type verification = {uri: string, issuer: string, isValid: bool, createdAt: string}
type verificationData = {verifications: array<verification>}
@get external verification: Profile.view => Nullable.t<verificationData> = "verification"

type props = {
  control: BadgeUi.dialogControl,
  profile: Profile.view,
  verificationState: VerificationState.fullState,
}

type breakpoints = {gtMobile: bool}
@module("#/alf") external useBreakpoints: unit => breakpoints = "useBreakpoints"

@module("#/lib/constants") @scope(("urls", "website", "blog"))
external learnMoreUrl: string = "initialVerificationAnnouncement"

module DialogHandle = {
  @module("#/components/Dialog") external make: React.component<dict<unknown>> = "Handle"
}

module DialogClose = {
  @module("#/components/Dialog") external make: React.component<dict<unknown>> = "Close"
}

let scrollStyle = gtMobile => Style.Array([
  Ui.wFull,
  gtMobile
    ? Ui.web(
        Style.Object(
          dict{
            "width": JsValue.toUnknown("auto"),
            "maxWidth": JsValue.toUnknown(400.0),
            "minWidth": JsValue.toUnknown(200.0),
          },
        ),
      )
    : Style.False,
])

let titleStyle = () => Style.Array([Ui.text2xl, Ui.fontSemiBold, Ui.pr4xl, Ui.leadingTight])
let bodyStyle = () => Style.Array([Ui.textMd, Ui.leadingSnug])

module Button = {
  type props = {
    label: string,
    size: [#small],
    variant?: [#solid | #outline],
    color: [#primary | #secondary | #negative],
    shape?: [#round],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Link = {
  type props = {
    overridePresentation: bool,
    to: string,
    label: string,
    size: [#small],
    variant?: [#solid],
    color: [#primary | #secondary],
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module Admonition = {
  type props = {@as("type") kind: [#warning], style: Style.t, children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module CardOuter = {
  type props = {children: React.element}
  @module("#/components/ProfileCardMain") external make: React.component<props> = "Outer"
}

module CardHeader = {
  @module("#/components/ProfileCardMain") external make: React.component<CardOuter.props> = "Header"
}

module CardAvatarPlaceholder = {
  @module("#/components/ProfileCardMain")
  external make: React.component<dict<unknown>> = "AvatarPlaceholder"
}

module CardNameAndHandlePlaceholder = {
  @module("#/components/ProfileCardMain")
  external make: React.component<dict<unknown>> = "NameAndHandlePlaceholder"
}

module CardLink = {
  type props = {
    profile: Profile.view,
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/ProfileCardMain") external make: React.component<props> = "Link"
}

module CardAvatar = {
  type props = {profile: Profile.view, moderationOpts: Profile.options, disabledPreview: bool}
  @module("#/components/ProfileCardMain") external make: React.component<props> = "Avatar"
}

module CardName = {
  type props = {profile: Profile.view, moderationOpts: Profile.options}
  @module("#/components/ProfileCardMain") external make: React.component<props> = "Name"
}

type dateOptions = {dateStyle: [#long]}
@send external dateLong: (Lingui.i18n, Date.t, dateOptions) => string = "date"
