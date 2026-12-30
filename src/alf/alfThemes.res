let defaults = AlfSdk.createThemes({
  defaultPalette: AlfSdk.defaultPalette,
  subduedPalette: AlfSdk.subduedPalette,
})

type themes = {
  lightPalette: AlfSdk.palette,
  darkPalette: AlfSdk.palette,
  dimPalette: AlfSdk.palette,
  light: AlfSdk.theme,
  dark: AlfSdk.theme,
  dim: AlfSdk.theme,
}

let themes = {
  lightPalette: defaults.light.palette,
  darkPalette: defaults.dark.palette,
  dimPalette: defaults.dim.palette,
  light: defaults.light,
  dark: defaults.dark,
  dim: defaults.dim,
}

let lightPalette = themes.lightPalette
let darkPalette = themes.darkPalette
let dimPalette = themes.dimPalette
let light = themes.light
let dark = themes.dark
let dim = themes.dim
