type modifier
@module("@expo/ui/jetpack-compose/modifiers") external background: string => modifier = "background"

@module("@expo/ui/jetpack-compose/modifiers")
external cornerRadius: float => modifier = "cornerRadius"

@module("@expo/ui/jetpack-compose/modifiers") external fillMaxSize: unit => modifier = "fillMaxSize"

@module("@expo/ui/jetpack-compose/modifiers")
external fillMaxWidth: unit => modifier = "fillMaxWidth"

@module("@expo/ui/jetpack-compose/modifiers") external height: float => modifier = "height"

@module("@expo/ui/jetpack-compose/modifiers")
external padding: (float, float, float, float) => modifier = "padding"

@module("@expo/ui/jetpack-compose/modifiers") external paddingAll: float => modifier = "paddingAll"
@module("@expo/ui/jetpack-compose/modifiers") external size: (float, float) => modifier = "size"
@module("@expo/ui/jetpack-compose/modifiers") external width: float => modifier = "width"

module Box = {
  type props = {modifiers: array<modifier>}
  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "Box"
}

module Button = {
  type props = {url: string, modifiers: array<modifier>, children: React.element}
  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "Button"
}

module Column = {
  type props = {modifiers?: array<modifier>, children: React.element}
  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "Column"
}

module Image = {
  type source = {uri: string}
  type props = {source: source, tint: string, modifiers: array<modifier>}
  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "Image"
}

module LazyColumn = {
  type props = {modifiers: array<modifier>, children: React.element}
  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "LazyColumn"
}

module Row = {
  type props = {verticalAlignment?: [#center], modifiers: array<modifier>, children: React.element}
  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "Row"
}

module Spacer = {
  type props = {modifiers: array<modifier>}
  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "Spacer"
}

module Text = {
  type fontWeight = | @as("bold") Bold | @as("500") Medium
  type style = {fontSize: float, fontWeight?: fontWeight}

  type props = {
    color: string,
    maxLines?: float,
    style: style,
    modifiers?: array<modifier>,
    children: React.element,
  }

  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "Text"
}
