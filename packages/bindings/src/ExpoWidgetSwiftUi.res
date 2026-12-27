type modifier

type frameOptions = {
  width?: float,
  height?: float,
  maxWidth?: float,
  maxHeight?: float,
  alignment?: [#leading | #topLeading],
}

type fontOptions = {size: float, weight?: [#medium | #semibold | #bold]}

type paddingOptions = {
  all?: float,
  vertical?: float,
  horizontal?: float,
  bottom?: float,
  top?: float,
}

@module("@expo/ui/swift-ui/modifiers") external background: string => modifier = "background"
@module("@expo/ui/swift-ui/modifiers") external clipShape: [#capsule] => modifier = "clipShape"

@module("@expo/ui/swift-ui/modifiers")
external containerBackground: (string, [#widget]) => modifier = "containerBackground"

@module("@expo/ui/swift-ui/modifiers") external font: fontOptions => modifier = "font"

@module("@expo/ui/swift-ui/modifiers")
external foregroundStyle: string => modifier = "foregroundStyle"

@module("@expo/ui/swift-ui/modifiers") external frame: frameOptions => modifier = "frame"
@module("@expo/ui/swift-ui/modifiers") external layoutPriority: float => modifier = "layoutPriority"
@module("@expo/ui/swift-ui/modifiers") external lineLimit: float => modifier = "lineLimit"

@module("@expo/ui/swift-ui/modifiers")
external minimumScaleFactor: float => modifier = "minimumScaleFactor"

@module("@expo/ui/swift-ui/modifiers") external padding: paddingOptions => modifier = "padding"
@module("@expo/ui/swift-ui/modifiers") external resizable: unit => modifier = "resizable"
@module("@expo/ui/swift-ui/modifiers") external widgetURL: string => modifier = "widgetURL"

module Divider = {
  type props = {modifiers: array<modifier>}
  @module("@expo/ui/swift-ui") external make: React.component<props> = "Divider"
}

module HStack = {
  type props = {
    alignment?: [#top],
    spacing: float,
    modifiers?: array<modifier>,
    children: React.element,
  }

  @module("@expo/ui/swift-ui") external make: React.component<props> = "HStack"
}

module Image = {
  type props = {assetName: string, color: string, modifiers: array<modifier>}
  @module("@expo/ui/swift-ui") external make: React.component<props> = "Image"
}

module Link = {
  type props = {destination: string, children: React.element}
  @module("@expo/ui/swift-ui") external make: React.component<props> = "Link"
}

module Spacer = {
  type props = {minLength: float, modifiers?: array<modifier>}
  @module("@expo/ui/swift-ui") external make: React.component<props> = "Spacer"
}

module Text = {
  type props = {modifiers: array<modifier>, children: React.element}
  @module("@expo/ui/swift-ui") external make: React.component<props> = "Text"
}

module VStack = {
  type props = {
    alignment: [#leading],
    spacing: float,
    modifiers?: array<modifier>,
    children: React.element,
  }

  @module("@expo/ui/swift-ui") external make: React.component<props> = "VStack"
}
