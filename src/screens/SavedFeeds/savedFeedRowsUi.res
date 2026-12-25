module Style = Bindings.NativeStyle

module Button = {
  type props = {
    testID: string,
    label: string,
    onPress: option<unit => unit>,
    disabled?: bool,
    size: [#small],
    color: [#secondary | #primary_subtle],
    variant?: [#ghost],
    shape: [#square],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Admonition = {
  type props = {@as("type") kind: [#warning | #info], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}
