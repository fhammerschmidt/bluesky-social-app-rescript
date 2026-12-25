// The ALF context is an open application-owned record. Spread its raw JS
// objects without rebuilding or discarding parent state or unrecognized keys.
type fields = dict<unknown>
@module("#/alf") external useAlf: unit => fields = "useAlf"
@module("#/alf") external context: React.Context.t<fields> = "Context"
@get external themes: fields => fields = "themes"
@get external themeName: fields => string = "themeName"
@get_index external selectedTheme: (fields, string) => unknown = ""
@get external lightPalette: fields => fields = "lightPalette"
@get external darkPalette: fields => fields = "darkPalette"
@get external dimPalette: fields => fields = "dimPalette"
@get external light: fields => fields = "light"
@get external dark: fields => fields = "dark"
@get external dim: fields => fields = "dim"
@get external atoms: fields => fields = "atoms"
@get external palette: fields => fields = "palette"

type props = {view: StandardSiteEmbedView.t, children: React.element}

let themedColors = (view: StandardSiteEmbedView.t) =>
  switch view.source {
  | Nullable.Value(source) =>
    switch source.theme {
    | Nullable.Value({accentRGB: accent, accentForegroundRGB: foreground})
      if JsValue.isTruthy(accent) && JsValue.isTruthy(foreground) =>
      Some((
        ColorGeneration.rgbToHex(accent.r, accent.g, accent.b),
        ColorGeneration.rgbToHex(foreground.r, foreground.g, foreground.b),
      ))
    | _ => None
    }
  | _ => None
  }

let \"StandardSiteThemeProvider" = React.component(({view, children}: props) => {
  let alf = useAlf()
  switch themedColors(view) {
  | None => children
  | Some((accent, accentForeground)) =>
    let atomsOverride = dict{
      "text_inverted": JsValue.toUnknown(dict{"color": JsValue.toUnknown(accentForeground)}),
    }
    let paletteOverride = dict{
      "contrast_975": JsValue.toUnknown(ColorGeneration.darken(accent, 5.0)),
      "contrast_900": JsValue.toUnknown(accent),
      "contrast_600": JsValue.toUnknown(ColorGeneration.lighten(accent, 5.0)),
      "contrast_300": JsValue.toUnknown(accentForeground),
    }
    let oldThemes = themes(alf)
    let themeWithOverrides = theme =>
      dict{
        ...theme,
        "atoms": JsValue.toUnknown(dict{...atoms(theme), ...atomsOverride}),
        "palette": JsValue.toUnknown(dict{...palette(theme), ...paletteOverride}),
      }
    let updatedThemes = dict{
      ...oldThemes,
      "lightPalette": JsValue.toUnknown(dict{...lightPalette(oldThemes), ...paletteOverride}),
      "darkPalette": JsValue.toUnknown(dict{...darkPalette(oldThemes), ...paletteOverride}),
      "dimPalette": JsValue.toUnknown(dict{...dimPalette(oldThemes), ...paletteOverride}),
      "light": JsValue.toUnknown(themeWithOverrides(light(oldThemes))),
      "dark": JsValue.toUnknown(themeWithOverrides(dark(oldThemes))),
      "dim": JsValue.toUnknown(themeWithOverrides(dim(oldThemes))),
    }
    let value = dict{
      ...alf,
      "themes": JsValue.toUnknown(updatedThemes),
      "theme": selectedTheme(updatedThemes, themeName(alf)),
    }
    React.jsx(React.Context.provider(context), {value, children})
  }
})

let make = \"StandardSiteThemeProvider"
