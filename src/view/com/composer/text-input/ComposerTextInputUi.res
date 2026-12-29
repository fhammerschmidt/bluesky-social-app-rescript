module Style = NativeStyle
module RichText = Bindings.SdkRichText
module Ui = RescriptUi
type cursorPosition = TiptapEditor.coords

type api = {
  focus: unit => unit,
  blur: unit => unit,
  getCursorPosition: unit => option<cursorPosition>,
  maybeClosePopup: unit => bool,
}

type props = {
  ref: ComposerAutocompleteUi.reactRef<api>,
  header?: React.element,
  richtext: RichText.t,
  placeholder?: string,
  webForceMinHeight: bool,
  hasRightPadding: bool,
  isActive: bool,
  setRichText: RichText.t => unit,
  onPhotoPasted: string => unit,
  onPressPublish: RichText.t => unit,
  onNewLink: string => unit,
  onError: string => unit,
  onFocus: unit => unit,
  autoFocus?: bool,
  style?: Style.t,
  accessible?: bool,
  accessibilityLabel?: string,
  accessibilityHint?: string,
}

type family
type fonts = {scaleMultiplier: float, family: family}
type alf = {theme: Ui.theme, fonts: fonts}
@module("#/alf") external useAlf: unit => alf = "useAlf"

type atoms = {
  flex_1: Style.t,
  flex_shrink: Style.t,
  pl_md: Style.t,
  pr_4xl: Style.t,
  text_lg: Style.t,
  leading_snug: Style.t,
  w_full: Style.t,
  h_full: Style.t,
  font_semi_bold: Style.t,
}

@module("#/alf") external atoms: atoms = "atoms"
@get external textContrastLow: Ui.themeAtoms => Ui.colorAtom = "text_contrast_low"
@get external borderContrastHigh: Ui.themeAtoms => Ui.colorAtom = "border_contrast_high"
type theme = {colorScheme: [#light | #dark]}
@module("#/lib/ThemeContext") external useTheme: unit => theme = "useTheme"
type normalizeOptions = {fontScale: float, fontFamily: family, flags: dict<unknown>}

@module("#/alf/typographyStyles")
external normalizeTextStyles: (Style.t, normalizeOptions) => dict<unknown> = "normalizeTextStyles"

@unboxed
type fontVariant = Text(string) | List(array<string>)

@get @return(nullable) external fontVariant: dict<unknown> => option<fontVariant> = "fontVariant"
@set external setFontVariant: (dict<unknown>, option<string>) => unit = "fontVariant"
@get @return(nullable) external lineHeight: dict<unknown> => option<float> = "lineHeight"
@set external setLineHeight: (dict<unknown>, option<string>) => unit = "lineHeight"
@set external setMinHeight: (dict<unknown>, option<float>) => unit = "minHeight"
@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/lib/constants") external imageSizeConfigPosts: dict<unknown> = "IMAGE_SIZE_CONFIG_POSTS"
type resized = {path: string}

@module("#/lib/media/manip")
external downloadAndResize: dict<unknown> => promise<option<resized>> = "downloadAndResize"

let styles = values => Style.Array(values)

let normalizeInputStyle = (theme: Ui.theme, fonts) =>
  normalizeTextStyles(
    styles([atoms.text_lg, atoms.leading_snug, Style.Object(theme.atoms.text)]),
    {fontScale: fonts.scaleMultiplier, fontFamily: fonts.family, flags: dict{}},
  )

let facetUri = feature =>
  switch LexiconBindings.asType(LexiconBindings.link, feature) {
  | Nullable.Value(link) => Some(RescriptAtproto.Identifiers.uriToString(link.uri))
  | _ => None
  }

@module("react") external useValueState: 'a => ('a, 'a => unit) = "useState"
@get external restStyle: dict<unknown> => option<Style.t> = "style"

// An existing no-argument submit callback can accept the editor's ignored richtext argument at the native JS boundary, retaining its exact function reference.
external noArgPublish: (unit => unit) => RichText.t => unit = "%identity"
