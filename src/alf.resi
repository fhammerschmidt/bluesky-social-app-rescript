type fonts = {
  scale: StorageKeys.fontScale,
  scaleMultiplier: float,
  family: StorageKeys.fontFamily,
  setFontScale: StorageKeys.fontScale => unit,
  setFontFamily: StorageKeys.fontFamily => unit,
}

type flags = {}

type t = {
  themeName: AlfSdk.themeName,
  theme: AlfSdk.theme,
  themes: AlfThemes.themes,
  fonts: fonts,
  flags: flags,
}

type themeOverrides = {
  lightPalette?: AlfSdk.palette,
  darkPalette?: AlfSdk.palette,
  dimPalette?: AlfSdk.palette,
  light?: AlfSdk.theme,
  dark?: AlfSdk.theme,
  dim?: AlfSdk.theme,
}

type providerProps = {
  theme: AlfSdk.themeName,
  themesOverride?: themeOverrides,
  children?: React.element,
}

let themeForName: (AlfThemes.themes, AlfSdk.themeName) => AlfSdk.theme

module ThemeProviderView: {
  let make: React.component<providerProps>
}

let \"Context": React.Context.t<t>
let \"ThemeProvider": React.component<providerProps>
let useAlf: unit => t
let useTheme: option<AlfSdk.themeName> => AlfSdk.theme
let atoms: dict<NativeStyle.t>
let \"BreakpointWidthContext": React.Context.t<option<float>>
let useBreakpoints: unit => BreakpointsShared.responsive
let useLayoutBreakpoints: unit => BreakpointsShared.layout
let computeFontScaleMultiplier: StorageKeys.fontScale => float
let getFontScale: unit => StorageKeys.fontScale
let setFontScale: StorageKeys.fontScale => unit
let getFontFamily: unit => StorageKeys.fontFamily
let setFontFamily: StorageKeys.fontFamily => unit
let applyFonts: (dict<unknown>, StorageKeys.fontFamily) => unit
let \"DO_NOT_USE": Fonts.fontManifestHook
let flatten: NativeStyle.t => dict<unknown>
let flattenToCSS: NativeStyle.t => JsxDOMStyle.t
let extractPadding: NativeStyle.t => Flatten.padding
let android: AlfSdk.conditional<'a>
let ios: AlfSdk.conditional<'a>
let native: AlfSdk.conditional<'a>
let web: AlfSdk.conditional<'a>
let platform: AlfSdk.platformSelector<'a>
let select: AlfSdk.themeSelector<'a>
let useGutters: array<UseGutters.gutter> => UseGutters.gutters

type tokenNamespace = {
  @as("TRACKING") tracking: float,
  space: AlfSdk.steps,
  fontSize: AlfSdk.steps,
  lineHeight: AlfSdk.lineHeights,
  borderRadius: AlfSdk.radii,
  fontWeight: AlfSdk.weights,
  labelerColor: AlfSdk.labelerColors,
  color: Tokens.colors,
  gradients: Tokens.gradients,
}

let tokens: tokenNamespace

type utils = {
  alpha: AlfSdk.alphaFunction,
  leading: AlfSdk.leadingFunction,
  flatten: AlfSdk.flattenFunction,
  select: 'a. AlfSdk.themeSelector<'a>,
  lighten: (string, float) => string,
  darken: (string, float) => string,
  contrastRatio: (string, string) => Null.t<float>,
  rgbToHex: (float, float, float) => string,
}

let utils: utils
