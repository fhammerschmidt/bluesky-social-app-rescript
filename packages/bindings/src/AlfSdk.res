// Pinned @bsky.app/alf theme, atom and token shapes. The values remain
// the actual SDK objects, not reconstructed copies.
type colorAtom = dict<unknown>
type themeName = [#light | #dim | #dark]

type themeAtoms = {
  text: colorAtom,
  text_link: colorAtom,
  text_contrast_low: colorAtom,
  text_contrast_medium: colorAtom,
  text_contrast_high: colorAtom,
  text_inverted: colorAtom,
  bg: colorAtom,
  bg_contrast_25: colorAtom,
  bg_contrast_50: colorAtom,
  bg_contrast_100: colorAtom,
  bg_contrast_200: colorAtom,
  bg_contrast_300: colorAtom,
  bg_contrast_400: colorAtom,
  bg_contrast_500: colorAtom,
  bg_contrast_600: colorAtom,
  bg_contrast_700: colorAtom,
  bg_contrast_800: colorAtom,
  bg_contrast_900: colorAtom,
  bg_contrast_950: colorAtom,
  bg_contrast_975: colorAtom,
  border_contrast_low: colorAtom,
  border_contrast_medium: colorAtom,
  border_contrast_high: colorAtom,
  shadow_xs: colorAtom,
  shadow_sm: colorAtom,
  shadow_md: colorAtom,
  shadow_lg: colorAtom,
  shadow_xl: colorAtom,
}

type palette = {
  white: string,
  black: string,
  pink: string,
  yellow: string,
  like: string,
  contrast_0: string,
  contrast_25: string,
  contrast_50: string,
  contrast_100: string,
  contrast_200: string,
  contrast_300: string,
  contrast_400: string,
  contrast_500: string,
  contrast_600: string,
  contrast_700: string,
  contrast_800: string,
  contrast_900: string,
  contrast_950: string,
  contrast_975: string,
  contrast_1000: string,
  primary_25: string,
  primary_50: string,
  primary_100: string,
  primary_200: string,
  primary_300: string,
  primary_400: string,
  primary_500: string,
  primary_600: string,
  primary_700: string,
  primary_800: string,
  primary_900: string,
  primary_950: string,
  primary_975: string,
  positive_25: string,
  positive_50: string,
  positive_100: string,
  positive_200: string,
  positive_300: string,
  positive_400: string,
  positive_500: string,
  positive_600: string,
  positive_700: string,
  positive_800: string,
  positive_900: string,
  positive_950: string,
  positive_975: string,
  negative_25: string,
  negative_50: string,
  negative_100: string,
  negative_200: string,
  negative_300: string,
  negative_400: string,
  negative_500: string,
  negative_600: string,
  negative_700: string,
  negative_800: string,
  negative_900: string,
  negative_950: string,
  negative_975: string,
}

type theme = {scheme: [#light | #dark], name: themeName, palette: palette, atoms: themeAtoms}
type themeSet = {light: theme, dark: theme, dim: theme}
type themeOptions = {defaultPalette: palette, subduedPalette: palette}
@module("@bsky.app/alf") external defaultPalette: palette = "DEFAULT_PALETTE"
@module("@bsky.app/alf") external subduedPalette: palette = "DEFAULT_SUBDUED_PALETTE"
@module("@bsky.app/alf") external createThemes: themeOptions => themeSet = "createThemes"
@module("@bsky.app/alf") external atoms: dict<NativeStyle.t> = "atoms"

type steps = {
  _2xs: float,
  xs: float,
  sm: float,
  md: float,
  lg: float,
  xl: float,
  _2xl: float,
  _3xl: float,
  _4xl: float,
  _5xl: float,
}

type lineHeights = {tight: float, snug: float, relaxed: float}

type radii = {
  _2xs: float,
  xs: float,
  sm: float,
  md: float,
  lg: float,
  xl: float,
  full: float,
}

type weights = {normal: string, medium: string, semiBold: string, bold: string}
type labelerColors = {purple: string, purple_dark: string}
@module("@bsky.app/alf/dist/tokens") external tracking: float = "TRACKING"
@module("@bsky.app/alf/dist/tokens") external space: steps = "space"
@module("@bsky.app/alf/dist/tokens") external fontSize: steps = "fontSize"
@module("@bsky.app/alf/dist/tokens") external lineHeight: lineHeights = "lineHeight"
@module("@bsky.app/alf/dist/tokens") external borderRadius: radii = "borderRadius"
@module("@bsky.app/alf/dist/tokens") external fontWeight: weights = "fontWeight"
@module("@bsky.app/alf/dist/tokens") external labelerColor: labelerColors = "labelerColor"

type platformSelection<'a> = {
  android?: 'a,
  ios?: 'a,
  native?: 'a,
  web?: 'a,
  @as("default") fallback?: 'a,
}

type conditional<'a> = 'a => option<'a>
@module("@bsky.app/alf") external android: conditional<'a> = "android"
@module("@bsky.app/alf") external ios: conditional<'a> = "ios"
@module("@bsky.app/alf") external native: conditional<'a> = "native"
@module("@bsky.app/alf") external web: conditional<'a> = "web"
type platformSelector<'a> = platformSelection<'a> => option<'a>
@module("@bsky.app/alf") external platform: platformSelector<'a> = "platform"
type themeSelection<'a> = {light: 'a, dark: 'a, dim: 'a, @as("default") fallback?: 'a}
type themeSelector<'a> = (themeName, themeSelection<'a>) => 'a
@module("@bsky.app/alf") @scope("utils") external select: themeSelector<'a> = "select"

// NativeStyle.t already includes raw undefined, so the platform-specific
// style selectors can return the exact style without boxing an option.
type styleSelector = NativeStyle.t => NativeStyle.t
@module("@bsky.app/alf") external webStyle: styleSelector = "web"
@module("@bsky.app/alf") external nativeStyle: styleSelector = "native"
type platformStyleSelector = platformSelection<NativeStyle.t> => NativeStyle.t
@module("@bsky.app/alf") external platformStyle: platformStyleSelector = "platform"

type alphaFunction = (string, float) => string
@unboxed type leadingValue = Pixels(float) | Unitless(string)
type leadingInput = {fontSize?: float, lineHeight?: float}
type leadingResult = {lineHeight: leadingValue}
type leadingFunction = leadingInput => leadingResult
type flattenFunction = NativeStyle.t => option<dict<unknown>>
@module("@bsky.app/alf") @scope("utils") external alpha: alphaFunction = "alpha"
@module("@bsky.app/alf") @scope("utils") external leading: leadingFunction = "leading"
@module("@bsky.app/alf") @scope("utils") external flatten: flattenFunction = "flatten"
