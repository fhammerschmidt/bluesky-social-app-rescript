module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module V = Bindings.JsValue
@module("#/lib/constants") external maxAltText: float = "MAX_ALT_TEXT"
@module("#/alf") @scope("atoms") external flexColReverse: Style.t = "flex_col_reverse"
@module("#/alf") @scope("atoms") external mrXs: Style.t = "mr_xs"
type props = {altText?: string, children: React.element}

let \"AltTextCounterWrapper" = ({?altText, children}: props) => {
  let t = Ui.useTheme()
  <View style={Style.Array([Ui.flexRow])}>
    {React.jsx(
      CharProgress.\"CharProgress",
      {
        style: Style.Array([
          flexColReverse,
          Ui.alignCenter,
          mrXs,
          Style.Object(dict{"minWidth": V.toUnknown(50.), "gap": V.toUnknown(1.)}),
        ]),
        textStyle: Style.Array([
          Style.Object(dict{"marginRight": V.toUnknown(0.)}),
          Ui.textSm,
          Style.Object(t.atoms.text_contrast_medium),
        ]),
        size: Nullable.make(26.),
        count: altText->Option.map(text => Int.toFloat(text->String.length))->Option.getOr(0.),
        max: Nullable.make(maxAltText),
      },
    )}
    {children}
  </View>
}

let \"AltTextCounterWrapper" = React.component(\"AltTextCounterWrapper")
