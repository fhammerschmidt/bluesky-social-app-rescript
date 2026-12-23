module Ui = RescriptUi
module Style = Bindings.NativeStyle
@module("react-native") @scope("Keyboard") external keyboardIsVisible: unit => bool = "isVisible"
@module("react-native") @scope("Keyboard") external keyboardDismiss: unit => unit = "dismiss"

@module("#/components/Dialog")
external useDialogContext: unit => BadgeUi.dialogControl = "useDialogContext"

@module("#/alf") @scope("atoms") external gapLg: Style.t = "gap_lg"
@module("#/alf") @scope("atoms") external textMd: Style.t = "text_md"
@module("#/alf") @scope("atoms") external text2xl: Style.t = "text_2xl"
@module("#/alf") @scope("atoms") external fontBold: Style.t = "font_bold"
@module("#/alf") @scope("atoms") external wFull: Style.t = "w_full"

module Button = {
  type props = {
    color: [#primary | #primary_subtle | #secondary],
    size: [#small | #large],
    testID: string,
    onPress: unit => unit,
    label: string,
    accessibilityHint?: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size?: [#"2xs"]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module ButtonText = {
  type props = {numberOfLines?: float, maxFontSizeMultiplier?: float, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

let descriptionStyle = t => Style.Array([
  textMd,
  Ui.leadingSnug,
  Style.Object(t.RescriptUi.atoms.text_contrast_medium),
])
