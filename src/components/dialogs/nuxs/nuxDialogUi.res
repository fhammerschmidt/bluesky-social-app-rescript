module Style = Bindings.NativeStyle

type profile = {createdAt: Nullable.t<string>}
type featureGates
@get external liveNowBetaDisable: featureGates => string = "LiveNowBetaDisable"
@send external featureEnabled: (featureGates, string) => bool = "enabled"

type preferences

type enabledProps = {
  features: featureGates,
  currentAccount: BadgeUi.account,
  currentProfile: profile,
  preferences: preferences,
  geolocation: InternationalTelephoneCodes.location,
}

@module("#/env") external isE2e: bool = "IS_E2E"
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"
type context = {activeNux: option<string>, dismissActiveNux: unit => unit}

@module("#/components/dialogs/nuxs/NuxDialogs")
external useNuxDialogContext: unit => context = "useNuxDialogContext"

@module("#/components/Dialog") external useAutoOpen: BadgeUi.dialogControl => unit = "useAutoOpen"

module Outer = {
  type props = {
    control: BadgeUi.dialogControl,
    onClose: unit => unit,
    nativeOptions: BadgeUi.DialogOuter.nativeOptions,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module Handle = {
  type props = {fill?: string}
  @module("#/components/Dialog") external make: React.component<props> = "Handle"
}

module ScrollableInner = {
  type props = {
    label: string,
    style: Style.t,
    contentContainerStyle: Style.t,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module Close = {
  @module("#/components/Dialog")
  external make: React.component<SettingsScreenUi.emptyProps> = "Close"
}

module Button = {
  type props = {
    label: string,
    size: [#large],
    color: [#primary | #secondary],
    onPress: unit => unit,
    style?: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module InviteFriendsDialog = {
  type props = {control: BadgeUi.dialogControl}
  @module("#/features/inviteFriends") external make: React.component<props> = "InviteFriendsDialog"
}

type route = {name: [#FindContactsFlow], params: option<unknown>}
@module("#/Navigation") external navigate: route => unit = "navigate"

@module("#/state/queries/nuxs") @scope("Nux")
external inviteNux: string = "InviteFriendsAnnouncement"

@module("#/alf/themes") @scope(("themes", "lightPalette"))
external lightContrast200: string = "contrast_200"

@module("#/alf/themes") @scope(("themes", "lightPalette"))
external lightPrimary800: string = "primary_800"

@get external borderRadius: Style.t => float = "borderRadius"

let headerMaxWidth = () => Style.Array([
  RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(440.)})),
])

let noPadding = () => Style.Array([
  Style.Object(
    dict{
      "paddingTop": Bindings.JsValue.toUnknown(0.),
      "paddingLeft": Bindings.JsValue.toUnknown(0.),
      "paddingRight": Bindings.JsValue.toUnknown(0.),
    },
  ),
])

let headerRounded = () => {
  let radius = borderRadius(RescriptUi.roundedMd)
  Style.Object(
    dict{
      "borderTopLeftRadius": Bindings.JsValue.toUnknown(radius),
      "borderTopRightRadius": Bindings.JsValue.toUnknown(radius),
    },
  )
}

let titleWidth = () => Style.Object(
  dict{
    "fontSize": Bindings.JsValue.toUnknown(isWeb ? 28. : 32.),
    "maxWidth": Bindings.JsValue.toUnknown(300.),
  },
)

let descriptionWidth = () => Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(340.)})

module FullHeightOuter = {
  type nativeOptions = {fullHeight: bool}

  type props = {
    control: BadgeUi.dialogControl,
    onClose: unit => unit,
    nativeOptions: nativeOptions,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module WithFooter = {
  type props = {
    showsVerticalScrollIndicator: bool,
    label: string,
    style: Style.t,
    contentContainerStyle: Style.t,
    footer: React.element,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module Footer = {
  type props = {
    onLayout: Bindings.NativeEvents.layoutEvent => unit,
    border: bool,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "FlatListFooter"
}

type platformHeight = {native: float, web: float, @as("default") default_: float}
@module("#/alf") external platformHeight: platformHeight => float = "platform"
type groupAction = {pushToNewGroupChat: bool}

@module("#/lib/routes/navigation")
external groupChatAction: groupAction => Bindings.ReactNavigation.action =
  "getMessagesNavigationAction"

let marketingHeader = () => Style.Array([
  RescriptUi.alignCenter,
  RescriptUi.overflowHidden,
  Style.Object(
    dict{
      "gap": Bindings.JsValue.toUnknown(16.),
      "paddingTop": Bindings.JsValue.toUnknown(isWeb ? 24. : 40.),
      "borderTopLeftRadius": Bindings.JsValue.toUnknown(borderRadius(RescriptUi.roundedMd)),
      "borderTopRightRadius": Bindings.JsValue.toUnknown(borderRadius(RescriptUi.roundedMd)),
    },
  ),
])

let previewContainer = () => Style.Array([
  RescriptUi.relative,
  RescriptUi.wFull,
  Style.Object(
    dict{
      "paddingTop": Bindings.JsValue.toUnknown(8.),
      "paddingHorizontal": Bindings.JsValue.toUnknown(32.),
      "paddingBottom": Bindings.JsValue.toUnknown(32.),
    },
  ),
])

let previewFrame = (aspectRatio, shadow) => Style.Array([
  Style.Object(
    dict{
      "borderRadius": Bindings.JsValue.toUnknown(24.),
      "aspectRatio": Bindings.JsValue.toUnknown(aspectRatio),
    },
  ),
  shadow,
])

let previewAssetStyle = aspectRatio => Style.Array([
  RescriptUi.wFull,
  Style.Object(dict{"aspectRatio": Bindings.JsValue.toUnknown(aspectRatio)}),
])

let webShadow = color => Style.Array([
  Style.Object(dict{"boxShadow": Bindings.JsValue.toUnknown(`0px 10px 15px -3px ${color}`)}),
])

let nativeShadow = (t: RescriptUi.theme, color) => Style.Array([
  Style.Object(RescriptUi.shadowMd(t.atoms)),
  switch color {
  | Some(color) =>
    Style.Object(
      dict{
        "shadowColor": Bindings.JsValue.toUnknown(color),
        "shadowOpacity": Bindings.JsValue.toUnknown(0.2),
        "shadowOffset": Bindings.JsValue.toUnknown({"width": 0., "height": 10.}),
      },
    )
  | None =>
    Style.Object(
      dict{
        "shadowOpacity": Bindings.JsValue.toUnknown(0.2),
        "shadowOffset": Bindings.JsValue.toUnknown({"width": 0., "height": 10.}),
      },
    )
  },
])

module PlainOuter = {
  type props = {control: BadgeUi.dialogControl, onClose: unit => unit, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module SolidButton = {
  type props = {
    label: string,
    size: [#small | #large],
    variant: [#solid],
    color: [#primary | #secondary],
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

let featureBadge = color => Style.Array([
  RescriptUi.plSm,
  RescriptUi.prMd,
  RescriptUi.pySm,
  RescriptUi.roundedFull,
  RescriptUi.flexRow,
  RescriptUi.alignCenter,
  RescriptUi.gapXs,
  Style.Object(dict{"backgroundColor": Bindings.JsValue.toUnknown(color)}),
])

type nuxSave = {id: string, completed: bool, data: option<unknown>}
