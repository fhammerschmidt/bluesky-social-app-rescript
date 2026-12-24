module Style = Bindings.NativeStyle

module MenuOuter = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Outer"
}

module Button = {
  type props = {
    variant: [#solid],
    color: [#primary | #negative],
    size: [#small | #large],
    label: string,
    disabled?: bool,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@module("#/logger") @scope("logger") external logMessage: string => unit = "error"
