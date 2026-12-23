module Style = Bindings.NativeStyle
module Native = Bindings.NativeView
module Ui = RescriptUi
module Outer = BadgeUi.DialogOuter
module ButtonText = LanguagePickerUi.ButtonText
module ButtonIcon = LanguagePickerUi.ButtonIcon
module Text = Ui.Text

module Button = {
  type props = {
    disabled?: bool,
    label: string,
    size: [#small],
    color: [#primary | #primary_subtle | #secondary],
    variant?: [#ghost],
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Handle = {
  @module("#/components/Dialog") external make: React.component<dict<unknown>> = "Handle"
}

module ScrollableInner = {
  type props = {
    ref: React.ref<Null.t<Native.scrollView>>,
    label: string,
    contentContainerStyle: Style.t,
    header: React.element,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module Header = {
  type props = {
    renderLeft: unit => React.element,
    renderRight: unit => React.element,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Header"
}

module HeaderText = {
  type props = {children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "HeaderText"
}

module LabelText = {
  type props = {children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "LabelText"
}

module Admonition = {
  type props = {@as("type") kind: [#info], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

@module("#/alf") @scope("atoms") external pt0: Style.t = "pt_0"
@module("#/alf") @scope("atoms") external mtXl: Style.t = "mt_xl"
@module("#/alf") @scope("atoms") external pxXl: Style.t = "px_xl"
@module("#/alf") @scope("atoms") external gapXl: Style.t = "gap_xl"
@module("#/alf") @scope("atoms") external mtSm: Style.t = "mt_sm"
@module("#/env") external isWeb: bool = "IS_WEB"
