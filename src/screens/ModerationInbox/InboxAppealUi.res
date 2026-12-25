module Style = Bindings.NativeStyle

module Button = {
  type props = {
    testID?: string,
    label: string,
    size: [#tiny | #small],
    variant?: [#outline | #ghost],
    color: [#primary | #secondary],
    disabled?: bool,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module DialogOuter = {
  type nativeOptions = {preventDismiss: bool}
  type webOptions = {onBackgroundPress: unit => unit}

  type props = {
    control: BadgeUi.dialogControl,
    onClose: unit => unit,
    nativeOptions: nativeOptions,
    webOptions: webOptions,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module DialogHeader = {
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

module ScrollableInner = {
  type props = {
    label: string,
    contentContainerStyle: Style.t,
    header: React.element,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module DialogInput = {
  type props = {
    testID: string,
    label: string,
    value: string,
    onChangeText: string => unit,
    editable: bool,
    autoFocus: bool,
    multiline: bool,
    numberOfLines: int,
    isInvalid: bool,
    maxLength: int,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

module Admonition = {
  type props = {@as("type") kind: [#error], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}
