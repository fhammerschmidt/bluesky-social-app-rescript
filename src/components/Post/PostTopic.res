module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module JsObject = Bindings.JsObject

type props = {value: string, trending?: bool}
type route = {name: string, params?: dict<unknown>}
@module("@react-navigation/native") external useRoute: unit => route = "useRoute"
@val @scope("Reflect") external has: (dict<unknown>, string) => bool = "has"
@val external asString: unknown => string = "String"
@module("#/lib/routes/links") external makeTopicLink: string => string = "makeTopicLink"

let \"PostTopic" = React.component((props: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let route = useRoute()
  let value = props.value
  let trending = props.trending->Option.getOr(false)
  let key = Topics.topicKey(value)
  let isCurrentTopic = switch route.params {
  | Some(params) if route.name == "TopicFeed" && JsValue.isTruthy(params) && has(params, "value") =>
    let currentTopic = JsObject.get(JsValue.toUnknown(params), "value")
    typeof(currentTopic) == #string && Topics.topicKey(asString(currentTopic)) == key
  | _ => false
  }
  let style = Style.Array([
    Ui.flexShrink,
    Ui.textSm,
    Ui.leadingTight,
    trending
      ? Style.Array([Ui.fontSemiBold, Style.Object(t.atoms.text)])
      : Style.Array([Ui.fontMedium, Style.Object(t.atoms.text_contrast_high)]),
  ])
  <Bindings.NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gap2xs])}>
    {trending
      ? React.jsx(
          SvgIconTrending.\"Trending3_Stroke2_Corner1_Rounded",
          dict{
            "aria-hidden": JsValue.toUnknown(true),
            "width": JsValue.toUnknown(15.0),
            "fill": JsValue.toUnknown(t.palette.primary_500),
            "style": JsValue.toUnknown(Ui.flexShrink0),
          },
        )
      : React.jsx(
          SvgIconArrow.\"ArrowCornerDownRight_Stroke2_Corner3_Rounded",
          dict{
            "aria-hidden": JsValue.toUnknown(true),
            "width": JsValue.toUnknown(14.0),
            "fill": JsValue.toUnknown(t.atoms.text_contrast_medium->Ui.color),
            "style": JsValue.toUnknown(
              Style.Array([
                Ui.flexShrink0,
                Style.Object(dict{"transform": JsValue.toUnknown([{"translateY": -2.0}])}),
              ]),
            ),
          },
        )}
    {isCurrentTopic
      ? <Ui.Text testID="postTopic" numberOfLines=1.0 style>{React.string(value)}</Ui.Text>
      : <Ui.InlineLinkText
          testID="postTopic"
          numberOfLines=1.0
          style
          to={makeTopicLink(value)}
          label={trending
            ? l(Lingui.msgTag`View trending topic ${Lingui.Text(value)}`)
            : l(Lingui.msgTag`View topic ${Lingui.Text(value)}`)}
          disableMismatchWarning=true
          onPress={Ui.stopPropagation}
        >
          {React.string(value)}
        </Ui.InlineLinkText>}
  </Bindings.NativeView>
})

let make = \"PostTopic"
