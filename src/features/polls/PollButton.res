module Lingui = Bindings.Lingui

type props = {onPress: unit => unit, disabled?: bool}

let \"PollButton" = React.component(({onPress, ?disabled}: props) => {
  let disabled = disabled->Option.getOr(false)
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  <PollControlsUi.ToolbarButton
    testID="addPollBtn"
    onPress
    label={l(
      Lingui.msg({
        message: "Add poll",
        comment: "Button in the post composer toolbar that adds a poll",
      }),
    )}
    accessibilityHint={l(Lingui.msgTag`Adds a poll below your post text`)}
    style=RescriptUi.pSm
    variant=#ghost
    shape=#round
    color=#primary
    disabled
  >
    {React.jsx(
      SvgIconPoll.\"Poll_Stroke2_Corner2_Rounded",
      dict{
        "size": Bindings.JsValue.toUnknown("lg"),
        "style": Bindings.JsValue.toUnknown(
          disabled
            ? Bindings.NativeStyle.Object(RescriptUi.textContrastLow(t.atoms))
            : Bindings.NativeStyle.False,
        ),
      },
    )}
  </PollControlsUi.ToolbarButton>
})
