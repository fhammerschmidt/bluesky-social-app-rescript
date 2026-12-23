module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue

type props = {onPress: Ui.gestureEvent => unit, style: Style.t}
type animationConfig

@module("react-native") @scope(("LayoutAnimation", "Presets"))
external easeInEaseOut: animationConfig = "easeInEaseOut"

@module("react-native") @scope("LayoutAnimation")
external configureNext: animationConfig => unit = "configureNext"

type flattened = dict<unknown>
@module("#/alf") external flatten: Style.t => flattened = "flatten"
@get external fontSize: flattened => float = "fontSize"

let \"ShowMoreTextButton" = React.component((props: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let onPressProp = props.onPress
  let style = props.style
  let onPress = React.useCallback1(event => {
    configureNext(easeInEaseOut)
    onPressProp(event)
  }, [onPressProp])
  let textStyle = React.useMemo1(
    () => flatten(Style.Array([Ui.leadingSnug, Ui.textSm, style])),
    [style],
  )
  <Ui.RenderButton
    label={l(Lingui.msg({message: "Expand post text"}))}
    onPress
    style={Style.Array([
      Ui.selfStart,
      Style.Object(dict{"paddingBottom": JsValue.toUnknown(fontSize(textStyle) /. 3.0)}),
    ])}
    hitSlop=Ui.hitSlop10
  >
    {state =>
      <Ui.Text
        style={Style.Array([
          Style.Object(textStyle),
          Style.Object(t.atoms.text_link),
          Style.Object(
            dict{
              "opacity": JsValue.toUnknown(state.pressed ? 0.6 : 1.0),
              "textDecorationLine": JsValue.toUnknown(state.hovered ? Some("underline") : None),
            },
          ),
        ])}
      >
        {Lingui.trans(Lingui.msg({message: "Show more"}))}
      </Ui.Text>}
  </Ui.RenderButton>
})

let make = \"ShowMoreTextButton"
