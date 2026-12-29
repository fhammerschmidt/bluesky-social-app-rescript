type colorScheme = [#light | #dark]
type paletteColorName = [#default | #primary | #secondary | #inverted | #error]

type paletteColor = {
  background: string,
  backgroundLight: string,
  text: string,
  textLight: string,
  textInverted: string,
  link: string,
  border: string,
}

type palette = {
  @as("default") default_: paletteColor,
  primary: paletteColor,
  secondary: paletteColor,
  inverted: paletteColor,
  error: paletteColor,
}

type shapes = {button: NativeStyle.t, bigButton: NativeStyle.t, smallButton: NativeStyle.t}

type typographyVariant = [
  | #"2xl-thin"
  | #"2xl"
  | #"2xl-medium"
  | #"2xl-bold"
  | #"2xl-heavy"
  | #"xl-thin"
  | #xl
  | #"xl-medium"
  | #"xl-bold"
  | #"xl-heavy"
  | #"lg-thin"
  | #lg
  | #"lg-medium"
  | #"lg-bold"
  | #"lg-heavy"
  | #"md-thin"
  | #md
  | #"md-medium"
  | #"md-bold"
  | #"md-heavy"
  | #"sm-thin"
  | #sm
  | #"sm-medium"
  | #"sm-bold"
  | #"sm-heavy"
  | #"xs-thin"
  | #xs
  | #"xs-medium"
  | #"xs-bold"
  | #"xs-heavy"
  | #"title-2xl"
  | #"title-xl"
  | #"title-lg"
  | #title
  | #"title-sm"
  | #"post-text-lg"
  | #"post-text"
  | #button
  | #"button-lg"
  | #mono
]

type typographyStyle = {
  fontSize?: float,
  letterSpacing?: float,
  fontWeight?: string,
  fontFamily?: string,
}

type theme = {
  colorScheme: colorScheme,
  palette: palette,
  shapes: shapes,
  typography: dict<typographyStyle>,
}

let paletteColor = (palette: palette, name: paletteColorName) =>
  switch name {
  | #default => palette.default_
  | #primary => palette.primary
  | #secondary => palette.secondary
  | #inverted => palette.inverted
  | #error => palette.error
  }

// Legacy palettes historically expose additional string-valued color entries.
@get external isLowContrast: paletteColor => option<string> = "isLowContrast"
