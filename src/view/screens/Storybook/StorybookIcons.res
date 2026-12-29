module Style = NativeStyle
module Ui = RescriptUi

type size = [#xs | #sm | #md | #lg | #xl]
type appearance = {size: size, fill?: string, gradient?: [#sky]}
// Generated SVG icons accept an open native props object. These closed sample
// props are a valid subset, projected without rebuilding or casting values.
external appearanceProps: appearance => TEMPLATE.iconProps = "%identity"
let sizes: array<size> = [#xs, #sm, #md, #lg, #xl]

let icons = [
  SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded",
  SvgIconArrow.\"ArrowTopRight_Stroke2_Corner0_Rounded",
  SvgIconCalendar.\"CalendarDays_Stroke2_Corner0_Rounded",
  Loader.make,
]

@react.component
let make = () => {
  let theme = Ui.useTheme()
  let rowStyle = Style.Array([Ui.flexRow, Ui.gapXl])
  let fill = Ui.color(theme.atoms.text)
  <NativeView style={Style.Array([Ui.gapMd])}>
    <Typography.H1View>{React.string("Icons")}</Typography.H1View>
    {icons
    ->Array.mapWithIndex((icon, index) =>
      <NativeView key={Int.toString(index)} style=rowStyle>
        {sizes
        ->Array.map(size =>
          React.jsxKeyed(icon, appearanceProps({size, fill}), ~key=size :> string, ())
        )
        ->React.array}
      </NativeView>
    )
    ->React.array}
    <NativeView style=rowStyle>
      {sizes
      ->Array.map(size =>
        React.jsxKeyed(
          SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded",
          appearanceProps({size, gradient: #sky}),
          ~key=size :> string,
          (),
        )
      )
      ->React.array}
    </NativeView>
  </NativeView>
}

let \"Icons" = make
