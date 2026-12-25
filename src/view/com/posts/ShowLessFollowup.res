module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {}

let \"ShowLessFollowup" = React.component((_: props) => {
  let t = RescriptUi.useTheme()
  <Bindings.NativeView
    style={Style.Array([
      Style.Object(t.atoms.border_contrast_low),
      RescriptUi.borderT,
      Style.Object(t.atoms.bg_contrast_25),
      RescriptUi.pSm,
    ])}
  >
    <Bindings.NativeView
      style={Style.Array([
        Style.Object(t.atoms.bg),
        Style.Object(t.atoms.border_contrast_low),
        RescriptUi.border,
        RescriptUi.roundedSm,
        RescriptUi.pMd,
        RescriptUi.flexRow,
        RescriptUi.gapSm,
      ])}
    >
      {React.jsx(
        SvgIconCircleCheck.\"CircleCheck_Stroke2_Corner0_Rounded",
        dict{
          "style": Bindings.JsValue.toUnknown(
            Style.Array([Style.Object(RescriptUi.textContrastLow(t.atoms))]),
          ),
          "size": Bindings.JsValue.toUnknown("sm"),
        },
      )}
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.textSm,
          Style.Object(t.atoms.text_contrast_medium),
          RescriptUi.leadingSnug,
        ])}
      >
        {Lingui.trans(
          Lingui.msgTag`Thank you for your feedback! It has been sent to the feed operator.`,
        )}
      </RescriptUi.Text>
    </Bindings.NativeView>
  </Bindings.NativeView>
})

let make = \"ShowLessFollowup"
