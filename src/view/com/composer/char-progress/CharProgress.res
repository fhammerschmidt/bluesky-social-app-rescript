module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module V = Bindings.JsValue
@module("#/lib/constants") external maxGraphemeLength: float = "MAX_GRAPHEME_LENGTH"
@module("#/alf") @scope("atoms") external textRight: Style.t = "text_right"
@get external borderColor: Ui.colorAtom => string = "borderColor"
@val @scope("Math") external min: (float, float) => float = "min"

module ProgressCircle = {
  type props = {
    size: float,
    borderWidth: float,
    borderColor: string,
    color: string,
    progress: float,
  }

  @module("react-native-progress") external make: React.component<props> = "Circle"
}

module ProgressPie = {
  @module("react-native-progress") external make: React.component<ProgressCircle.props> = "Pie"
}

module CounterText = {
  type props = {style: Style.t, maxFontSizeMultiplier: float, children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "Text"
}

type props = {
  count: float,
  max?: Nullable.t<float>,
  style?: Style.t,
  textStyle?: Style.t,
  size?: Nullable.t<float>,
}

let \"CharProgress" = ({count, ?max, ?style, ?textStyle, ?size}: props) => {
  let maxLength = switch max->Option.getOr(Nullable.undefined) {
  | Nullable.Value(max) if V.isTruthy(max) => max
  | _ => maxGraphemeLength
  }
  let size = size->Option.getOr(Nullable.undefined)->Nullable.toOption->Option.getOr(30.)
  let t = Ui.useTheme()
  let textColor = count > maxLength ? "#e60000" : t.atoms.text->Ui.color
  let circleColor = count > maxLength ? "#e60000" : t.palette.primary_500
  <View
    style={Style.Array([
      Ui.flexRow,
      Ui.alignCenter,
      InviteTextButtonUi.justifyBetween,
      Ui.gapSm,
      style->Option.getOr(Style.Undefined),
    ])}
  >
    <CounterText
      style={Style.Array([
        Style.Object(
          dict{"color": V.toUnknown(textColor), "fontVariant": V.toUnknown(["tabular-nums"])},
        ),
        DmProfilePickerUi.flexGrow,
        textRight,
        textStyle->Option.getOr(Style.Undefined),
      ])}
      maxFontSizeMultiplier=1.
    >
      {React.float(maxLength -. count)}
    </CounterText>
    {count > maxLength
      ? <ProgressPie
          size
          borderWidth=4.
          borderColor=circleColor
          color=circleColor
          progress={min((count -. maxLength) /. maxLength, 1.)}
        />
      : <ProgressCircle
          size
          borderWidth=1.
          borderColor={t.atoms.border_contrast_low->borderColor}
          color=circleColor
          progress={count /. maxLength}
        />}
  </View>
}

let \"CharProgress" = React.component(\"CharProgress")
