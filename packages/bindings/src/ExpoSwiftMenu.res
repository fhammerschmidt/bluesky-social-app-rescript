type modifier

@module("@expo/ui/swift-ui/modifiers")
external accessibilityIdentifier: string => modifier = "accessibilityIdentifier"

@module("@expo/ui/swift-ui/modifiers") external buttonStyle: [#plain] => modifier = "buttonStyle"
@module("@expo/ui/swift-ui/modifiers") external disabled: bool => modifier = "disabled"

@module("@expo/ui/swift-ui/modifiers")
external menuIndicator: [#hidden] => modifier = "menuIndicator"

@module("@expo/ui/swift-ui/modifiers") external menuStyle: [#button] => modifier = "menuStyle"
@module("@expo/ui/swift-ui/modifiers") external onAppear: (unit => unit) => modifier = "onAppear"

module Host = {
  type props = {
    matchContents: bool,
    colorScheme: [#light | #dark],
    ignoreSafeArea: [#all],
    children: React.element,
  }

  @module("@expo/ui/swift-ui") external make: React.component<props> = "Host"
}

module Menu = {
  type props = {label: React.element, modifiers: array<modifier>, children: React.element}
  @module("@expo/ui/swift-ui") external make: React.component<props> = "Menu"
}

module Group = {
  type props = {modifiers: array<modifier>, children?: React.element}
  @module("@expo/ui/swift-ui") external make: React.component<props> = "Group"
}

module RNHostView = {
  type props = {matchContents: bool, children: React.element}
  @module("@expo/ui/swift-ui") external make: React.component<props> = "RNHostView"
}

module Section = {
  type props = {title?: string, children?: React.element}
  @module("@expo/ui/swift-ui") external make: React.component<props> = "Section"
}

module Image = {
  type props = {assetName: string}
  @module("@expo/ui/swift-ui") external make: React.component<props> = "Image"
}

module Label = {
  type props = {title: string, icon: React.element}
  @module("@expo/ui/swift-ui") external make: React.component<props> = "Label"
}

module Toggle = {
  type props = {
    isOn: bool,
    onIsOnChange: bool => unit,
    label?: string,
    modifiers: array<modifier>,
    children?: React.element,
  }

  @module("@expo/ui/swift-ui") external make: React.component<props> = "Toggle"
}

module Button = {
  type props = {
    role?: [#destructive],
    onPress: unit => unit,
    label?: string,
    modifiers: array<modifier>,
    children?: React.element,
  }

  @module("@expo/ui/swift-ui") external make: React.component<props> = "Button"
}
