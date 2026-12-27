type modifier
@val external background: string => modifier = "background"

@val
external cornerRadius: float => modifier = "cornerRadius"

@val external fillMaxSize: unit => modifier = "fillMaxSize"

@val
external fillMaxWidth: unit => modifier = "fillMaxWidth"

@val external height: float => modifier = "height"

@val
external padding: (float, float, float, float) => modifier = "padding"

@val external paddingAll: float => modifier = "paddingAll"
@val external size: (float, float) => modifier = "size"
@val external width: float => modifier = "width"

module Box = {
  type props = {modifiers: array<modifier>}
  @val external make: WidgetRuntime.component<props> = "Box"
}

module Button = {
  type props = {url: string, modifiers: array<modifier>, children: WidgetRuntime.element}
  @val external make: WidgetRuntime.component<props> = "Button"
}

module Column = {
  type props = {modifiers?: array<modifier>, children: WidgetRuntime.element}
  @val external make: WidgetRuntime.component<props> = "Column"
}

module Image = {
  type source = {uri: string}
  type props = {source: source, tint: string, modifiers: array<modifier>}
  @val external make: WidgetRuntime.component<props> = "Image"
}

module LazyColumn = {
  type props = {modifiers: array<modifier>, children: WidgetRuntime.element}
  @val external make: WidgetRuntime.component<props> = "LazyColumn"
}

module Row = {
  type props = {
    verticalAlignment?: [#center],
    modifiers: array<modifier>,
    children: WidgetRuntime.element,
  }

  @val external make: WidgetRuntime.component<props> = "Row"
}

module Spacer = {
  type props = {modifiers: array<modifier>}
  @val external make: WidgetRuntime.component<props> = "Spacer"
}

module Text = {
  type fontWeight = | @as("bold") Bold | @as("500") Medium
  type style = {fontSize: float, fontWeight?: fontWeight}

  type props = {
    color: string,
    maxLines?: float,
    style: style,
    modifiers?: array<modifier>,
    children: WidgetRuntime.element,
  }

  @val external make: WidgetRuntime.component<props> = "Text"
}
