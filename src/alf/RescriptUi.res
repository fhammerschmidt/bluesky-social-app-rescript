// App-specific ALF and Typography interop, deliberately separate from native
// and third-party bindings in the bindings workspace.
module Style = Bindings.NativeStyle

type colorAtom = dict<unknown>
type themeAtoms = {text_contrast_medium: colorAtom}
type palette = {primary_100: string, primary_600: string}
type theme = {atoms: themeAtoms, palette: palette}
@module("#/alf") external useTheme: unit => theme = "useTheme"
@get external color: colorAtom => string = "color"

@module("#/alf") @scope("atoms") external roundedFull: Style.t = "rounded_full"
@module("#/alf") @scope("atoms") external pxSm: Style.t = "px_sm"
@module("#/alf") @scope("atoms") external textXs: Style.t = "text_xs"
@module("#/alf") @scope("atoms") external fontSemiBold: Style.t = "font_semi_bold"
@module("#/alf") @scope("atoms") external leadingTight: Style.t = "leading_tight"
@module("#/alf") @scope("atoms") external flexShrink: Style.t = "flex_shrink"
@module("#/alf") @scope("atoms") external flexRow: Style.t = "flex_row"
@module("#/alf") @scope("atoms") external alignCenter: Style.t = "align_center"
@module("#/alf") @scope("atoms") external gap2xs: Style.t = "gap_2xs"
@module("#/alf") @scope("atoms") external gapXs: Style.t = "gap_xs"
@module("#/alf") @scope("atoms") external z10: Style.t = "z_10"

module Text = {
  type props = {style: Style.t, children: React.element, numberOfLines?: float}
  @module("#/components/Typography") external make: React.component<props> = "Text"
}
