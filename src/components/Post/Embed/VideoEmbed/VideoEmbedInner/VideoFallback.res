module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type contentProps = {children: React.element}

let \"Container" = React.component(({children}: contentProps) => {
  let t = RescriptUi.useTheme()
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.flex1,
      Style.Object(t.atoms.bg_contrast_25),
      RescriptUi.justifyCenter,
      RescriptUi.alignCenter,
      RescriptUi.pxLg,
      RescriptUi.roundedMd,
      RescriptUi.overflowHidden,
      RescriptUi.gapLg,
    ])}
  >
    {children}
    <MediaInsetBorder />
  </Bindings.NativeView>
})

let \"Text" = React.component(({children}: contentProps) => {
  let t = RescriptUi.useTheme()
  <RescriptUi.Text
    style={Style.Array([
      RescriptUi.textCenter,
      Style.Object(t.atoms.text_contrast_high),
      RescriptUi.textMd,
      RescriptUi.leadingSnug,
      Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(300)}),
    ])}
  >
    {children}
  </RescriptUi.Text>
})

type retryProps = {onPress: unit => unit}

let \"RetryButton" = React.component(({onPress}: retryProps) => {
  let l = Lingui.useLingui().translate
  <VideoEmbedUi.RetryButton
    onPress size=#small color=#secondary_inverted label={l(Lingui.msg({message: "Retry"}))}
  >
    <VideoEmbedUi.ButtonIcon
      icon=SvgIconArrowRotate.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded"
    />
    <VideoEmbedUi.ButtonText>
      {Lingui.trans(Lingui.msg({message: "Retry"}))}
    </VideoEmbedUi.ButtonText>
  </VideoEmbedUi.RetryButton>
})
