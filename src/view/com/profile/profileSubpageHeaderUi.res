module Style = Bindings.NativeStyle

type paletteColors = {text: string}
type palette = {text: Style.t, textLight: Style.t, colors: paletteColors}
@module("#/lib/hooks/usePalette") external usePalette: string => palette = "usePalette"

type mobile = {isMobile: bool}

@module("#/lib/hooks/useWebMediaQueries")
external useWebMediaQueries: unit => mobile = "useWebMediaQueries"

type softReset = unit => unknown
@module("#/state/events") external emitSoftReset: softReset = "emitSoftReset"

module TextLink = {
  type props = {
    testID?: string,
    @as("type") kind?: [#"title-xl"],
    href: string,
    style: Style.t,
    text: string,
    onPress?: unit => unknown,
    numberOfLines?: float,
  }

  @module("#/view/com/util/Link") external make: React.component<props> = "TextLink"
}

module Text = {
  type props = {
    @as("type") kind: [#lg],
    style: Style.t,
    numberOfLines: float,
    children: React.element,
  }

  @module("#/view/com/util/text/Text") external make: React.component<props> = "Text"
}

module UserAvatar = {
  type props = {@as("type") kind: AvatarReadOnly.kind, size: float, avatar: Nullable.t<string>}
  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

@get external border: palette => Style.t = "border"

@get external viewLight: palette => Style.t = "viewLight"
@get external link: palette => Style.t = "link"
