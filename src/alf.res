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

let themeForName = (themes: AlfThemes.themes, name) =>
  switch name {
  | #light => themes.light
  | #dark => themes.dark
  | #dim => themes.dim
  }

// Preserve the original separate startup reads and their order.
let initialScale = Fonts.getFontScale()
let initialMultiplier = Fonts.computeFontScaleMultiplier(Fonts.getFontScale())
let initialFamily = Fonts.getFontFamily()

let context: React.Context.t<t> = React.createContext({
  themeName: #light,
  theme: AlfThemes.themes.light,
  themes: AlfThemes.themes,
  fonts: {
    scale: initialScale,
    scaleMultiplier: initialMultiplier,
    family: initialFamily,
    setFontScale: _ => (),
    setFontFamily: _ => (),
  },
  flags: {},
})

ReactState.setContextDisplayName(context, "AlfContext")

module Provider = {
  let make = React.Context.provider(context)
}

module ThemeProviderView = {
  @react.componentWithProps
  let make = ({theme: themeName, ?themesOverride, ?children}: providerProps) => {
    let (fontScale, scaleDispatch) = ReactState.useLazyDataDispatchState(Fonts.getFontScale)
    let setFontScale = ReactState.dispatchValue(scaleDispatch)
    let (fontScaleMultiplier, setFontScaleMultiplier) = ReactState.useLazyFloatState(() =>
      Fonts.computeFontScaleMultiplier(fontScale)
    )
    let setFontScaleAndPersist = React.useCallback1(scale => {
      setFontScale(scale)
      Fonts.setFontScale(scale)
      setFontScaleMultiplier(Fonts.computeFontScaleMultiplier(scale))
    }, [setFontScale])
    let (fontFamily, familyDispatch) = ReactState.useLazyDataDispatchState(Fonts.getFontFamily)
    let setFontFamily = ReactState.dispatchValue(familyDispatch)
    let setFontFamilyAndPersist = React.useCallback1(family => {
      setFontFamily(family)
      Fonts.setFontFamily(family)
    }, [setFontFamily])
    let value = React.useMemo7(() => {
      // The public partial theme override is an existing JS spread boundary.
      // Keep explicitly present undefined fields and any own extension keys.
      let themes = ObjectSpread.copyUpdate(AlfThemes.themes, () => themesOverride)
      {
        themes,
        themeName,
        theme: themeForName(themes, themeName),
        fonts: {
          scale: fontScale,
          scaleMultiplier: fontScaleMultiplier,
          family: fontFamily,
          setFontScale: setFontScaleAndPersist,
          setFontFamily: setFontFamilyAndPersist,
        },
        flags: {},
      }
    }, (
      themeName,
      fontScale,
      setFontScaleAndPersist,
      fontFamily,
      setFontFamilyAndPersist,
      fontScaleMultiplier,
      themesOverride,
    ))
    <Provider value>{children->Option.getOr(ReactElements.undefined)}</Provider>
  }
}

let \"Context" = context
let \"ThemeProvider" = ThemeProviderView.make

let useAlf = () => React.useContext(context)

let useTheme = (name: option<AlfSdk.themeName>) => {
  let alf = useAlf()
  React.useMemo2(() =>
    switch name {
    | Some(name) => themeForName(alf.themes, name)
    | None => alf.theme
    }
  , (name, alf))
}

let atoms = Atoms.atoms
let useBreakpoints = Breakpoints.useBreakpoints
let useLayoutBreakpoints = Breakpoints.useLayoutBreakpoints
let computeFontScaleMultiplier = Fonts.computeFontScaleMultiplier
let getFontScale = Fonts.getFontScale
let setFontScale = Fonts.setFontScale
let getFontFamily = Fonts.getFontFamily
let setFontFamily = Fonts.setFontFamily
let applyFonts = Fonts.applyFonts
let flatten = Flatten.flatten
let flattenToCSS = Flatten.flattenToCSS
let extractPadding = Flatten.extractPadding
let android = Platform.android
let ios = Platform.ios
let native = Platform.native
let web = Platform.web
let platform = Platform.platform
let select = ThemeSelector.select
let useGutters = UseGutters.useGutters
let \"BreakpointWidthContext" = Breakpoints.\"BreakpointWidthContext"
let \"DO_NOT_USE" = Fonts.\"DO_NOT_USE"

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

let tokens = {
  tracking: Tokens.\"TRACKING",
  space: Tokens.space,
  fontSize: Tokens.fontSize,
  lineHeight: Tokens.lineHeight,
  borderRadius: Tokens.borderRadius,
  fontWeight: Tokens.fontWeight,
  labelerColor: Tokens.labelerColor,
  color: Tokens.color,
  gradients: Tokens.gradients,
}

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

let utils = {
  alpha: AlfUtils.alpha,
  leading: AlfUtils.leading,
  flatten: AlfUtils.flatten,
  select: AlfUtils.select,
  lighten: ColorGeneration.lighten,
  darken: ColorGeneration.darken,
  contrastRatio: ColorGeneration.contrastRatio,
  rgbToHex: ColorGeneration.rgbToHex,
}
