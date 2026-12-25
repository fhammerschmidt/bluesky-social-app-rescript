module Style = Bindings.NativeStyle

module Outer = {
  type nativeOptions = {fullHeight: bool}

  type props = {
    control: BadgeUi.dialogControl,
    nativeOptions: nativeOptions,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module ScrollableInner = {
  type props = {label: string, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module Input = {
  type props = {
    label: string,
    placeholder: string,
    value: string,
    onChangeText: string => unit,
    returnKeyType: [#done],
    onSubmitEditing: unit => unit,
    blurOnSubmit: bool,
    autoCorrect: bool,
    autoComplete: [#off],
    autoCapitalize: [#none],
    autoFocus: bool,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

module ErrorAdmonition = {
  type props = {@as("type") kind: [#error], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module Button = {
  type props = {
    label: string,
    size: [#large],
    variant: [#solid | #outline],
    color: [#primary],
    style: Style.t,
    onPress: unit => unit,
    disabled?: bool,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module CopyButton = {
  type props = {
    value: string,
    label: string,
    size: [#large],
    color: [#secondary],
    children: React.element,
  }

  @module("#/screens/Settings/components/CopyButton")
  external make: React.component<props> = "CopyButton"
}
