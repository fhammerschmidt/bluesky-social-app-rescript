module Outer = {
  type props = {
    control: BadgeUi.dialogControl,
    onClose?: unit => unit,
    nativeOptions: BadgeUi.DialogOuter.nativeOptions,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module ScrollableInner = {
  type props = {
    accessibilityDescribedBy: string,
    accessibilityLabelledBy: string,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module Input = {
  type props = {
    testID: string,
    value: string,
    onChangeText: string => unit,
    label: string,
    accessibilityLabelledBy: string,
    autoCapitalize: [#none],
    keyboardType: [#url],
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

module HistoryButton = {
  type props = {
    variant: [#ghost],
    color: [#primary],
    label: string,
    style: NativeStyle.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module DoneButton = {
  type props = {
    testID: string,
    variant: [#solid],
    color: [#primary],
    size: [#small | #large],
    onPress: unit => unit,
    label: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Admonition = {
  type props = {@as("type") kind: [#tip], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module Link = {
  type props = {label: string, to: string, children: React.element}
  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module Close = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Close"
}
