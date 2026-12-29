type modifier
type position = {index: int, count: int}
type textStyle = {fontSize: option<float>, fontFamily: option<string>, fontWeight: option<string>}

@module("@expo/ui/jetpack-compose/modifiers")
external padding: (float, float, float, float) => modifier = "padding"

@module("@expo/ui/jetpack-compose/modifiers") external size: (float, float) => modifier = "size"
@module("@expo/ui/jetpack-compose/modifiers") external testID: string => modifier = "testID"
type minSize = {minWidth: float}

@module("@expo/ui/jetpack-compose/modifiers")
external defaultMinSize: minSize => modifier = "defaultMinSize"

module Host = {
  type props = {
    matchContents: bool,
    colorScheme: [#light | #dark],
    colorOverrides: dict<string>,
    children: React.element,
  }

  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "Host"
}

type childProps = {children?: React.element}
type modifierProps = {modifiers: array<modifier>}

module Box = {
  @module("@expo/ui/jetpack-compose") external make: React.component<childProps> = "Box"
}

module RNHostView = {
  type props = {matchContents: bool, children: React.element}
  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "RNHostView"
}

module DropdownMenuPopup = {
  type properties = {clippingEnabled: bool}

  type props = {
    expanded: bool,
    onDismissRequest: unit => unit,
    properties: properties,
    modifiers: array<modifier>,
    children: React.element,
  }

  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "DropdownMenuPopup"
}

module DropdownMenuGroup = {
  @module("@expo/ui/jetpack-compose")
  external make: React.component<childProps> = "DropdownMenuGroup"
}

module HorizontalDivider = {
  @module("@expo/ui/jetpack-compose")
  external make: React.component<modifierProps> = "HorizontalDivider"
}

module Spacer = {
  @module("@expo/ui/jetpack-compose") external make: React.component<modifierProps> = "Spacer"
}

module Icon = {
  type props = {
    source: NanoSymbols.imageSource,
    size?: float,
    tint?: string,
    modifiers?: array<modifier>,
  }

  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "Icon"
}

module Text = {
  type props = {
    style: textStyle,
    color?: string,
    modifiers?: array<modifier>,
    children: React.element,
  }

  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "Text"
}

module DropdownMenuItem = {
  type elementColors = {textColor: option<string>, leadingIconColor: string}

  type props = {
    shape: position,
    enabled: bool,
    elementColors: elementColors,
    modifiers: array<modifier>,
    onClick: unit => unit,
    children: React.element,
  }

  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "DropdownMenuItem"

  module Text = {
    @module("@expo/ui/jetpack-compose") @scope("DropdownMenuItem")
    external make: React.component<childProps> = "Text"
  }

  module LeadingIcon = {
    @module("@expo/ui/jetpack-compose") @scope("DropdownMenuItem")
    external make: React.component<childProps> = "LeadingIcon"
  }
}

module SelectableDropdownMenuItem = {
  type colors = {
    textColor: option<string>,
    trailingContentColor: string,
    selectedContainerColor: string,
    selectedTextColor: string,
    selectedTrailingContentColor: string,
  }

  type props = {
    selected: bool,
    shapes: position,
    enabled: bool,
    colors: colors,
    modifiers: array<modifier>,
    onClick: unit => unit,
    children: React.element,
  }

  @module("@expo/ui/jetpack-compose")
  external make: React.component<props> = "SelectableDropdownMenuItem"

  module Text = {
    @module("@expo/ui/jetpack-compose") @scope("SelectableDropdownMenuItem")
    external make: React.component<childProps> = "Text"
  }

  module LeadingIcon = {
    @module("@expo/ui/jetpack-compose") @scope("SelectableDropdownMenuItem")
    external make: React.component<childProps> = "LeadingIcon"
  }

  module SelectedLeadingIcon = {
    @module("@expo/ui/jetpack-compose") @scope("SelectableDropdownMenuItem")
    external make: React.component<childProps> = "SelectedLeadingIcon"
  }

  module TrailingContent = {
    @module("@expo/ui/jetpack-compose") @scope("SelectableDropdownMenuItem")
    external make: React.component<childProps> = "TrailingContent"
  }
}
