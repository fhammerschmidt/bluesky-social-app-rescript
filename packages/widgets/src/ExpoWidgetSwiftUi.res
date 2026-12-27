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

@val external background: string => modifier = "background"
@val external clipShape: [#capsule] => modifier = "clipShape"

@val
external containerBackground: (string, [#widget]) => modifier = "containerBackground"

@val external font: fontOptions => modifier = "font"

@val
external foregroundStyle: string => modifier = "foregroundStyle"

@val external frame: frameOptions => modifier = "frame"
@val external layoutPriority: float => modifier = "layoutPriority"
@val external lineLimit: float => modifier = "lineLimit"

@val
external minimumScaleFactor: float => modifier = "minimumScaleFactor"

@val external padding: paddingOptions => modifier = "padding"
@val external resizable: unit => modifier = "resizable"
@val external widgetURL: string => modifier = "widgetURL"

module Divider = {
  type props = {modifiers: array<modifier>}
  @val external make: WidgetRuntime.component<props> = "Divider"
}

module HStack = {
  type props = {
    alignment?: [#top],
    spacing: float,
    modifiers?: array<modifier>,
    children: WidgetRuntime.element,
  }

  @val external make: WidgetRuntime.component<props> = "HStack"
}

module Image = {
  type props = {assetName: string, color: string, modifiers: array<modifier>}
  @val external make: WidgetRuntime.component<props> = "Image"
}

module Link = {
  type props = {destination: string, children: WidgetRuntime.element}
  @val external make: WidgetRuntime.component<props> = "Link"
}

module Spacer = {
  type props = {minLength: float, modifiers?: array<modifier>}
  @val external make: WidgetRuntime.component<props> = "Spacer"
}

module Text = {
  type props = {modifiers: array<modifier>, children: WidgetRuntime.element}
  @val external make: WidgetRuntime.component<props> = "Text"
}

module VStack = {
  type props = {
    alignment: [#leading],
    spacing: float,
    modifiers?: array<modifier>,
    children: WidgetRuntime.element,
  }

  @val external make: WidgetRuntime.component<props> = "VStack"
}
