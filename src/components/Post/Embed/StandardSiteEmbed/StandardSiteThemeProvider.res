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

type themeUpdate = {atoms: AlfSdk.themeAtoms, palette: AlfSdk.palette}
type contextUpdate = {themes: AlfThemes.themes, theme: AlfSdk.theme}

@react.componentWithProps
let make = ({view, children}: props) => {
  let alf = Alf.useAlf()
  switch themedColors(view) {
  | None => children
  | Some((accent, accentForeground)) =>
    let textInverted = dict{"color": JsValue.toUnknown(accentForeground)}
    let darkAccent = ColorGeneration.darken(accent, 5.0)
    let lightAccent = ColorGeneration.lighten(accent, 5.0)
    let paletteWithOverrides = (palette: AlfSdk.palette) => {
      ...palette,
      contrast_975: darkAccent,
      contrast_900: accent,
      contrast_600: lightAccent,
      contrast_300: accentForeground,
    }
    let themeWithOverrides = (theme: AlfSdk.theme) =>
      ObjectSpread.copyUpdate(theme, (): themeUpdate => {
        atoms: {...theme.atoms, text_inverted: textInverted},
        palette: paletteWithOverrides(theme.palette),
      })
    let oldThemes = alf.themes
    // The pinned compiler reconstructs small records on update, dropping
    // extension fields. Preserve the actual open context contract.
    let themes = ObjectSpread.copyUpdate(oldThemes, (): AlfThemes.themes => {
      lightPalette: paletteWithOverrides(oldThemes.lightPalette),
      darkPalette: paletteWithOverrides(oldThemes.darkPalette),
      dimPalette: paletteWithOverrides(oldThemes.dimPalette),
      light: themeWithOverrides(oldThemes.light),
      dark: themeWithOverrides(oldThemes.dark),
      dim: themeWithOverrides(oldThemes.dim),
    })
    let value = ObjectSpread.copyUpdate(alf, (): contextUpdate => {
      themes,
      theme: Alf.themeForName(themes, alf.themeName),
    })
    module Provider = {
      let make = React.Context.provider(Alf.\"Context")
    }
    <Provider value>{children}</Provider>
  }
}

let \"StandardSiteThemeProvider" = make
