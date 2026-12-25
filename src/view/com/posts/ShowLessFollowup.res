module Style = NativeStyle

type props = {}

let \"ShowLessFollowup" = React.component((_: props) => {
  let theme = RescriptUi.useTheme()
  <NativeView
    style={Style.Array([
      Style.Object(theme.atoms.border_contrast_low),
      RescriptUi.borderT,
      Style.Object(theme.atoms.bg_contrast_25),
      RescriptUi.pSm,
    ])}
  >
    <NativeView
      style={Style.Array([
        Style.Object(theme.atoms.bg),
        Style.Object(theme.atoms.border_contrast_low),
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
          "style": JsValue.toUnknown(
            Style.Array([Style.Object(RescriptUi.textContrastLow(theme.atoms))]),
          ),
          "size": JsValue.toUnknown("sm"),
        },
      )}
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.textSm,
          Style.Object(theme.atoms.text_contrast_medium),
          RescriptUi.leadingSnug,
        ])}
      >
        {Lingui.trans(
          Lingui.msgTag`Thank you for your feedback! It has been sent to the feed operator.`,
        )}
      </RescriptUi.Text>
    </NativeView>
  </NativeView>
})

let make = \"ShowLessFollowup"
