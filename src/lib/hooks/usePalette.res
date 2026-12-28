module Style = NativeStyle

type value = {
  colors: LegacyThemeTypes.paletteColor,
  view: Style.t,
  viewLight: Style.t,
  btn: Style.t,
  border: Style.t,
  text: Style.t,
  textLight: Style.t,
  textInverted: Style.t,
  link: Style.t,
}

/** Deprecated: use ALF's theme atoms. */
let usePalette = color => {
  let theme = ThemeContext.useTheme()
  React.useMemo2(() => {
    let palette = LegacyThemeTypes.paletteColor(theme.palette, color)
    {
      colors: palette,
      view: Style.Object(dict{"backgroundColor": JsValue.toUnknown(palette.background)}),
      viewLight: Style.Object(dict{"backgroundColor": JsValue.toUnknown(palette.backgroundLight)}),
      btn: Style.Object(dict{"backgroundColor": JsValue.toUnknown(palette.backgroundLight)}),
      border: Style.Object(dict{"borderColor": JsValue.toUnknown(palette.border)}),
      text: Style.Object(dict{"color": JsValue.toUnknown(palette.text)}),
      textLight: Style.Object(dict{"color": JsValue.toUnknown(palette.textLight)}),
      textInverted: Style.Object(dict{"color": JsValue.toUnknown(palette.textInverted)}),
      link: Style.Object(dict{"color": JsValue.toUnknown(palette.link)}),
    }
  }, (theme, color))
}
