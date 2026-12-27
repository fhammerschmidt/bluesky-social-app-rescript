module DialogOuter = {
  type props = {control: BadgeUi.dialogControl, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module DialogHandle = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Handle"
}

module DialogClose = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Close"
}

module Divider = {
  type props = {}
  @module("#/components/Divider") external make: React.component<props> = "Divider"
}

module Loader = {
  type props = {size: [#xl], fill: string}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module ResendButton = {
  type props = {
    label: string,
    onPress: unit => promise<unit>,
    color: [#secondary_inverted],
    size: [#large],
    disabled: bool,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@module("#/state/session") external usePdsClient: unit => RescriptAtproto.Client.t = "usePdsClient"

@module("#/lexicons") @scope(("com", "atproto", "server"))
external requestEmailConfirmation: RescriptAtproto.Client.method<unit, unit> =
  "requestEmailConfirmation"
