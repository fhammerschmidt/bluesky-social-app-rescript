module Request = RequestUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui
let \"JOIN_REQUESTS_THRESHOLD" = Request.joinThreshold
type props = {top: float, count: float, onDismiss: unit => unit, onPress: unit => unit}

let \"RequestStatus" = (props: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let count = props.count
  <Request.AnimatedView
    entering={Bindings.Reanimated.fadeIn
    ->Bindings.Reanimated.duration(200.0)
    ->Bindings.Reanimated.delay(200.0)}
    exiting={Bindings.Reanimated.fadeOut->Bindings.Reanimated.duration(200.0)}
    style={Style.Array([
      Ui.absolute,
      Request.z50,
      Style.Object(
        dict{
          "top": JsValue.toUnknown(
            props.top +. (ConvoHeaderUi.glass ? Request.spaceSm : Request.spaceXl),
          ),
          "left": JsValue.toUnknown(Request.spaceXl),
          "right": JsValue.toUnknown(Request.spaceXl),
        },
      ),
    ])}
  >
    <Request.GlassView
      style={Style.Array([Ui.flex1, Ui.roundedFull, Ui.flexRow, Ui.alignCenter])}
      isInteractive=true
      glassEffectStyle=#regular
      tintColor=t.palette.primary_50
      fallbackStyle={Style.Object(
        dict{
          "backgroundColor": JsValue.toUnknown(t.palette.primary_50),
          "borderWidth": JsValue.toUnknown(1.0),
          "borderColor": JsValue.toUnknown(t.palette.primary_100),
        },
      )}
    >
      <Request.Pressable
        accessibilityRole=#button
        accessibilityLabel={l(Lingui.msg({message: "View incoming requests"}))}
        accessibilityHint={l(
          Lingui.msg({message: "View incoming requests to join this group chat"}),
        )}
        hitSlop=Ui.hitSlop10
        style={Style.Array([Ui.flex1, Ui.flexRow, Ui.alignCenter, DmStatusUi.pLg])}
        onPress=props.onPress
      >
        {React.jsx(
          SvgIconEnvelope.\"Envelope_Stroke2_Corner2_Rounded",
          dict{"size": JsValue.toUnknown("md"), "fill": JsValue.toUnknown(t.palette.primary_500)},
        )}
        <Ui.Text
          style={Style.Array([
            Ui.flex1,
            Ui.mlSm,
            Ui.textSm,
            Ui.fontSemiBold,
            Style.Object(dict{"color": JsValue.toUnknown(t.palette.primary_500)}),
          ])}
        >
          {React.string(
            count > \"JOIN_REQUESTS_THRESHOLD"
              ? l(
                  Lingui.msg({
                    message: Lingui.macroTemplate`${Lingui.Number(
                      \"JOIN_REQUESTS_THRESHOLD",
                    )}+ new join requests`,
                    comment: "Displayed when the number of requests is greater than 20",
                  }),
                )
              : Lingui.pluralText(count, {one: "# new join request", other: "# new join requests"}),
          )}
        </Ui.Text>
      </Request.Pressable>
      <Request.Pressable
        accessibilityRole=#button
        accessibilityLabel={l(Lingui.msg({message: "Close banner"}))}
        accessibilityHint={l(Lingui.msg({message: "Close the incoming requests banner"}))}
        hitSlop=Ui.hitSlop10
        onPress=props.onDismiss
        style={Style.Array([DmStatusUi.pLg])}
      >
        {React.jsx(
          SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded",
          dict{"size": JsValue.toUnknown("md"), "fill": JsValue.toUnknown(t.palette.primary_500)},
        )}
      </Request.Pressable>
    </Request.GlassView>
  </Request.AnimatedView>
}

let \"RequestStatus" = React.component(\"RequestStatus")
